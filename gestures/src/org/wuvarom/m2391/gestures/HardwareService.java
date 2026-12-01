// SPDX-License-Identifier: Apache-2.0
package org.wuvarom.m2391.gestures;

import android.app.ActivityManager;
import android.app.ActivityTaskManager;
import android.app.KeyguardManager;
import android.app.Service;
import android.app.TaskStackListener;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.pm.PackageManager;
import android.database.ContentObserver;
import android.hardware.biometrics.BiometricStateListener;
import android.hardware.fingerprint.FingerprintManager;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.IBinder;
import android.os.PowerManager;
import android.os.RemoteException;
import android.os.UserHandle;
import android.provider.Settings;
import android.util.Log;
import android.view.Display;
import java.io.IOException;
import java.lang.ref.WeakReference;

public final class HardwareService extends Service {
    private static final String TAG = "WuwaM2391Gestures";
    private static final String AUTH = "doze_pulse_on_auth";
    private final TouchPanel panel = new TouchPanel();
    private final HandlerThread thread = new HandlerThread("wuwa-touch");
    private Handler worker;
    private PickupMonitor pickup;
    private ContentObserver settings;
    private boolean watchingTasks;
    private boolean watchingFingerprint;
    private boolean authenticating;
    private int retries;
    private volatile boolean closed;
    private final Runnable reconcile = this::applyState;
    private final BroadcastReceiver transitions = new BroadcastReceiver() {
        @Override public void onReceive(Context context, Intent intent) {
            if (Intent.ACTION_USER_SWITCHED.equals(intent.getAction())) {
                pickup.listen(false);
                authenticating = false;
            }
            refresh();
        }
    };
    // FingerprintManager has no listener removal API. Do not retain a destroyed service.
    private static final class FingerprintEvents extends BiometricStateListener {
        private final WeakReference<HardwareService> owner;
        FingerprintEvents(HardwareService service) { owner = new WeakReference<>(service); }

        @Override public void onStateChanged(int state) {
            HardwareService service = owner.get();
            if (service != null && !service.closed) service.worker.post(() -> {
                service.authenticating = state == STATE_KEYGUARD_AUTH;
                service.refresh();
            });
        }

        @Override public void onEnrollmentsChanged(int userId, int sensorId, boolean enrolled) {
            HardwareService service = owner.get();
            if (service != null && !service.closed) service.worker.post(service::refresh);
        }
    }
    private final TaskStackListener tasks = new TaskStackListener() {
        @Override public void onTaskStackChanged() { worker.post(HardwareService.this::refresh); }
        @Override public void onTaskFocusChanged(int taskId, boolean focused) { onTaskStackChanged(); }
    };

    @Override public void onCreate() {
        super.onCreate();
        thread.start();
        worker = new Handler(thread.getLooper());
        pickup = new PickupMonitor(this, worker);
        settings = new ContentObserver(worker) {
            @Override public void onChange(boolean selfChange) { refresh(); }
        };
        for (String key : new String[]{Settings.Secure.DOUBLE_TAP_TO_WAKE, AUTH,
                PickupMonitor.SETTING, TouchProfiles.SETTING}) {
            getContentResolver().registerContentObserver(Settings.Secure.getUriFor(key), false,
                    settings, UserHandle.USER_ALL);
        }
        IntentFilter events = new IntentFilter();
        events.addAction(Intent.ACTION_SCREEN_OFF);
        events.addAction(Intent.ACTION_SCREEN_ON);
        events.addAction(Intent.ACTION_USER_SWITCHED);
        events.addAction(Intent.ACTION_USER_PRESENT);
        events.addAction(Intent.ACTION_USER_UNLOCKED);
        registerReceiver(transitions, events, null, worker, Context.RECEIVER_NOT_EXPORTED);
    }

    @Override public int onStartCommand(Intent intent, int flags, int id) {
        worker.post(this::refresh);
        return START_STICKY;
    }

    private void refresh() {
        if (closed) return;
        retries = 0;
        worker.removeCallbacks(reconcile);
        worker.post(reconcile);
    }

    private boolean enabled(String key, int fallback, int user) {
        return Settings.Secure.getIntForUser(getContentResolver(), key, fallback, user) != 0;
    }

    private void applyState() {
        if (closed) return;
        int user = ActivityManager.getCurrentUser();
        boolean awake = getSystemService(PowerManager.class).isInteractive();
        boolean locked = getSystemService(KeyguardManager.class).isKeyguardLocked();
        boolean retry = false;
        try {
            pickup.listen(!awake && enabled(PickupMonitor.SETTING, 0, user));
        } catch (RuntimeException e) {
            Log.w(TAG, "Could not update pickup sensor", e);
            retry = true;
        }
        try {
            FingerprintManager fp = getSystemService(FingerprintManager.class);
            if (fp != null && !watchingFingerprint) {
                fp.registerBiometricStateListener(new FingerprintEvents(this));
                watchingFingerprint = true;
            }
            boolean scan = (!awake || locked || authenticating) && enabled(AUTH, 1, user)
                    && fp != null && fp.hasEnrolledFingerprints(user);
            panel.setWake(enabled(Settings.Secure.DOUBLE_TAP_TO_WAKE, 0, user), scan);
            retry |= fp == null;
        } catch (IOException | RuntimeException e) {
            Log.w(TAG, "Could not update touch wake mask", e);
            retry = true;
        }
        try {
            if (!watchingTasks) {
                ActivityTaskManager.getService().registerTaskStackListener(tasks);
                watchingTasks = true;
            }
            panel.setHighRate(awake && !locked && highRateTask(user));
        } catch (IOException | RemoteException | RuntimeException e) {
            Log.w(TAG, "Could not update touch rate", e);
            retry = true;
        }
        if (retry && retries++ < 30) worker.postDelayed(reconcile, 1000);
    }

    private boolean highRateTask(int user) throws RemoteException {
        ActivityTaskManager.RootTaskInfo task = ActivityTaskManager.getService().getFocusedRootTaskInfo();
        if (task == null || task.displayId != Display.DEFAULT_DISPLAY || task.topActivity == null) {
            return false;
        }
        String pkg = task.topActivity.getPackageName();
        if (TouchProfiles.selected(getContentResolver(), user).contains(pkg)) return true;
        try {
            return TouchProfiles.automatic(getPackageManager().getApplicationInfoAsUser(pkg, 0, task.userId));
        } catch (PackageManager.NameNotFoundException gone) {
            return false;
        }
    }

    @Override public void onDestroy() {
        closed = true;
        unregisterReceiver(transitions);
        getContentResolver().unregisterContentObserver(settings);
        worker.post(() -> {
            pickup.listen(false);
            try {
                if (watchingTasks) ActivityTaskManager.getService().unregisterTaskStackListener(tasks);
                panel.setHighRate(false);
            } catch (RemoteException | IOException e) {
                Log.w(TAG, "Touch service shutdown", e);
            } finally {
                thread.quitSafely();
            }
        });
        super.onDestroy();
    }

    @Override public IBinder onBind(Intent intent) { return null; }
}
