/*
 * SPDX-FileCopyrightText: 2026 The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */
package org.lineageos.m2391.gestures;

import android.app.ActivityManager;
import android.content.Context;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import android.os.Handler;
import android.os.PowerManager;
import android.os.SystemClock;
import android.provider.Settings;
import android.telecom.TelecomManager;
import android.util.Log;
import android.view.Display;

final class LiftToWakeController implements SensorEventListener {
    static final String SETTING = "wake_gesture_enabled";
    private static final String TAG = "M2391LiftToWake";
    private static final String SENSOR_TYPE = "com.meizu.sensor.raise";
    private static final long ARM_DELAY_NS = 500_000_000L;
    private static final int PROXIMITY_TIMEOUT_MS = 250;
    private final Context mContext;
    private final Handler mHandler;
    private final SensorManager mSensors;
    private final PowerManager mPower;
    private final Sensor mRaise;
    private final Sensor mProximity;
    private final TelecomManager mTelecom;
    private final PowerManager.WakeLock mProximityLock;
    private final Runnable mTimeout = () -> finishProximityCheck(true);
    private boolean mCheckingProximity;
    private final RaiseGestureFilter mFilter = new RaiseGestureFilter();
    private boolean mListening;
    private long mArmedAt;

    LiftToWakeController(Context context, Handler handler) {
        mContext = context;
        mHandler = handler;
        mSensors = context.getSystemService(SensorManager.class);
        mPower = context.getSystemService(PowerManager.class);
        Sensor raise = null;
        if (mSensors != null) {
            for (Sensor sensor : mSensors.getSensorList(Sensor.TYPE_ALL)) {
                if (SENSOR_TYPE.equals(sensor.getStringType()) && sensor.isWakeUpSensor()) {
                    raise = sensor;
                    break;
                }
            }
        }
        mRaise = raise;
        mProximity = mSensors == null ? null : mSensors.getDefaultSensor(Sensor.TYPE_PROXIMITY);
        mTelecom = context.getSystemService(TelecomManager.class);
        mProximityLock = mPower.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, TAG + ":proximity");
    }

    void update() {
        boolean requested = mRaise != null && !mPower.isInteractive()
                && Settings.Secure.getIntForUser(mContext.getContentResolver(), SETTING, 0,
                        ActivityManager.getCurrentUser()) != 0;
        if (requested == mListening) {
            return;
        }
        if (requested) {
            mFilter.reset();
            mArmedAt = SystemClock.elapsedRealtimeNanos() + ARM_DELAY_NS;
            mListening = mSensors.registerListener(this, mRaise,
                    SensorManager.SENSOR_DELAY_NORMAL, mHandler);
            if (!mListening) {
                Log.w(TAG, "Unable to register raise sensor");
            }
        } else {
            finishProximityCheck(false);
            mSensors.unregisterListener(this);
            mListening = false;
        }
    }

    @Override
    public void onSensorChanged(SensorEvent event) {
        if (event.sensor == mProximity) {
            if (event.values.length > 0) {
                float distance = event.values[0];
                finishProximityCheck(distance >= Math.min(5f, mProximity.getMaximumRange()));
            }
            return;
        }
        if (!mListening || event.values.length == 0
                || event.timestamp < mArmedAt - ARM_DELAY_NS) {
            return;
        }
        // This sensor reports action codes, not a boolean. Keep action history
        // even during the arming delay, but never wake on a cached initial sample.
        boolean wake = mFilter.shouldWake(event.values[0]);
        Log.d(TAG, "Raise action=" + event.values[0] + " wake=" + wake);
        if (!wake || event.timestamp < mArmedAt || mPower.isInteractive()) {
            return;
        }
        mArmedAt = SystemClock.elapsedRealtimeNanos() + ARM_DELAY_NS;
        if (mCheckingProximity) {
            return;
        }
        if (mProximity == null || (mTelecom != null && mTelecom.isRinging())) {
            wake();
            return;
        }
        // Sample proximity only for a qualifying raise, while the AP is awake.
        mCheckingProximity = true;
        mProximityLock.acquire(PROXIMITY_TIMEOUT_MS + 1000L);
        if (mSensors.registerListener(this, mProximity, SensorManager.SENSOR_DELAY_FASTEST, mHandler)) {
            mHandler.postDelayed(mTimeout, PROXIMITY_TIMEOUT_MS);
        } else {
            finishProximityCheck(true);
        }
    }

    private void finishProximityCheck(boolean shouldWake) {
        if (!mCheckingProximity) {
            return;
        }
        mCheckingProximity = false;
        mHandler.removeCallbacks(mTimeout);
        mSensors.unregisterListener(this, mProximity);
        try {
            if (shouldWake && mListening && !mPower.isInteractive()) {
                wake();
            }
        } finally {
            if (mProximityLock.isHeld()) {
                mProximityLock.release();
            }
        }
    }

    private void wake() {
        mPower.wakeUp(SystemClock.uptimeMillis(),
                PowerManager.WAKE_REASON_GESTURE, "m2391:raise", Display.DEFAULT_DISPLAY);
    }

    @Override
    public void onAccuracyChanged(Sensor sensor, int accuracy) {}
}
