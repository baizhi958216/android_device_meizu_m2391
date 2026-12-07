/*
 * SPDX-FileCopyrightText: 2026 The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */
package org.lineageos.m2391.gestures;

import android.app.ActivityManager;
import android.app.Application;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.database.ContentObserver;
import android.hardware.biometrics.BiometricStateListener;
import android.hardware.fingerprint.FingerprintManager;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.UserHandle;
import android.provider.Settings;
import android.util.Log;

import java.io.IOException;

/** Synchronizes wake gestures and the ultrasonic fingerprint interrupt path. */
public final class GestureApplication extends Application {
    private static final String TAG = "M2391Gestures";
    private static final int MAX_RETRIES = 30;
    private static final String DOZE_PULSE_ON_AUTH = "doze_pulse_on_auth";
    private Handler mHandler;
    private LiftToWakeController mLiftToWake;
    private FingerprintManager mFingerprintManager;
    private boolean mFingerprintListenerRegistered;
    private int mRetries;
    private final Runnable mApply = this::applySetting;
    private final BiometricStateListener mFingerprintListener = new BiometricStateListener() {
        @Override
        public void onEnrollmentsChanged(int userId, int sensorId, boolean hasEnrollments) {
            synchronizeSetting();
        }
    };

    @Override
    public void onCreate() {
        super.onCreate();
        HandlerThread thread = new HandlerThread(TAG);
        thread.start();
        mHandler = new Handler(thread.getLooper());
        mLiftToWake = new LiftToWakeController(this, mHandler);
        GameTouchController gameTouch = new GameTouchController(this, mHandler);
        new BootResolutionController(this, mHandler);
        ContentObserver observer = new ContentObserver(mHandler) {
            @Override
            public void onChange(boolean selfChange) {
                synchronizeSetting();
            }
        };
        getContentResolver().registerContentObserver(
                Settings.Secure.getUriFor(Settings.Secure.DOUBLE_TAP_TO_WAKE), false,
                observer, UserHandle.USER_ALL);
        getContentResolver().registerContentObserver(
                Settings.Secure.getUriFor(DOZE_PULSE_ON_AUTH), false,
                observer, UserHandle.USER_ALL);
        getContentResolver().registerContentObserver(
                Settings.Secure.getUriFor(LiftToWakeController.SETTING), false,
                observer, UserHandle.USER_ALL);
        getContentResolver().registerContentObserver(
                Settings.Secure.getUriFor(GameTouchApps.SETTING), false,
                new ContentObserver(mHandler) {
                    @Override
                    public void onChange(boolean selfChange) {
                        gameTouch.refresh();
                    }
                }, UserHandle.USER_ALL);
        IntentFilter filter = new IntentFilter(Intent.ACTION_USER_SWITCHED);
        filter.addAction(Intent.ACTION_SCREEN_ON);
        filter.addAction(Intent.ACTION_SCREEN_OFF);
        filter.addAction(Intent.ACTION_USER_PRESENT);
        registerReceiver(new BroadcastReceiver() {
            @Override
            public void onReceive(Context context, Intent intent) {
                synchronizeSetting();
                gameTouch.refresh();
            }
        }, filter, Context.RECEIVER_NOT_EXPORTED);
        synchronizeSetting();
        gameTouch.refresh();
    }

    void synchronizeSetting() {
        mHandler.post(() -> {
            mHandler.removeCallbacks(mApply);
            mRetries = 0;
            applySetting();
        });
    }

    private void applySetting() {
        try {
            mLiftToWake.update();
            if (mFingerprintManager == null) {
                mFingerprintManager = getSystemService(FingerprintManager.class);
            }
            if (mFingerprintManager != null && !mFingerprintListenerRegistered) {
                mFingerprintManager.registerBiometricStateListener(mFingerprintListener);
                mFingerprintListenerRegistered = true;
            }
            int userId = ActivityManager.getCurrentUser();
            boolean doubleTapEnabled = Settings.Secure.getIntForUser(getContentResolver(),
                    Settings.Secure.DOUBLE_TAP_TO_WAKE, 0, userId) != 0;
            // The ultrasonic HAL authenticates from its hardware interrupt. Without
            // bit 24, goodix_meizu_suspend() powers off the touch/FOD interrupt path
            // when the panel blanks — ~200 ms before ACTION_SCREEN_OFF or keyguard's
            // BiometricStateListener arrives. FOD_switch_enable is only read on
            // suspend and in gesture mode, so keep bit 24 armed whenever the user
            // has enrolled fingerprints and allows screen-off auth.
            boolean fingerprintEnabled = mFingerprintManager != null
                    && mFingerprintManager.hasEnrolledFingerprints(userId)
                    && Settings.Secure.getIntForUser(getContentResolver(),
                            DOZE_PULSE_ON_AUTH, 1, userId) != 0;
            GestureControl.setGesturesEnabled(doubleTapEnabled, fingerprintEnabled);
        } catch (IOException | RuntimeException e) {
            if (mRetries++ < MAX_RETRIES) {
                // Persistent apps may start before sysfs or the user's settings are ready.
                mHandler.postDelayed(mApply, 1000);
            } else {
                Log.e(TAG, "Unable to apply wake gestures", e);
            }
        }
    }
}
