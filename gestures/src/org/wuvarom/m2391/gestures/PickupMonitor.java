// SPDX-License-Identifier: Apache-2.0
package org.wuvarom.m2391.gestures;

import android.content.Context;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import android.os.Handler;
import android.os.PowerManager;
import android.os.SystemClock;
import android.telecom.TelecomManager;
import android.view.Display;

final class PickupMonitor implements SensorEventListener {
    static final String SETTING = "wake_gesture_enabled";
    private static final long QUIET_NS = 500_000_000L;
    private static final int PROX_MS = 250;
    private final SensorManager sensors;
    private final Sensor pickup;
    private final Sensor proximity;
    private final PowerManager power;
    private final TelecomManager telecom;
    private final Handler handler;
    private final PowerManager.WakeLock sampling;
    private final Runnable timeout = () -> complete(true);
    private boolean armed;
    private boolean samplingDistance;
    private int lastAction;
    private long startedAt;
    private long acceptAfter;
    private long sampleAfter;

    PickupMonitor(Context ctx, Handler handler) {
        this.handler = handler;
        sensors = ctx.getSystemService(SensorManager.class);
        power = ctx.getSystemService(PowerManager.class);
        telecom = ctx.getSystemService(TelecomManager.class);
        pickup = sensors.getSensorList(Sensor.TYPE_ALL).stream()
                .filter(s -> s.isWakeUpSensor() && "com.meizu.sensor.raise".equals(s.getStringType()))
                .findFirst().orElse(null);
        proximity = sensors.getDefaultSensor(Sensor.TYPE_PROXIMITY);
        sampling = power.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "wuwa:pickup-proximity");
    }

    void listen(boolean wanted) {
        if (pickup == null || wanted == armed) return;
        if (!wanted) {
            armed = false;
            complete(false);
            sensors.unregisterListener(this);
            return;
        }
        startedAt = SystemClock.elapsedRealtimeNanos();
        acceptAfter = startedAt + QUIET_NS;
        lastAction = 0;
        armed = sensors.registerListener(this, pickup, SensorManager.SENSOR_DELAY_NORMAL, handler);
        if (!armed) throw new IllegalStateException("Raise sensor registration failed");
    }

    static boolean isPickup(int previous, int current) {
        return current == 6 || (current == 2 && previous != 6 && previous != 7);
    }

    @Override
    public void onSensorChanged(SensorEvent event) {
        if (!armed || event.values.length == 0) return;
        float value = event.values[0];
        if (event.sensor == proximity) {
            if (samplingDistance && event.timestamp >= sampleAfter) {
                complete(value >= Math.min(5f, proximity.getMaximumRange()));
            }
            return;
        }
        if (event.sensor != pickup || event.timestamp < startedAt || !Float.isFinite(value)
                || (int) value != value) return;
        boolean raised = isPickup(lastAction, (int) value);
        lastAction = (int) value;
        if (!raised || event.timestamp < acceptAfter || power.isInteractive() || samplingDistance) return;
        sampleAfter = SystemClock.elapsedRealtimeNanos();
        acceptAfter = sampleAfter + QUIET_NS;
        if (proximity == null || (telecom != null && telecom.isRinging())) {
            wake();
            return;
        }
        samplingDistance = true;
        sampling.acquire(PROX_MS + 1000L);
        if (sensors.registerListener(this, proximity, SensorManager.SENSOR_DELAY_FASTEST, handler)) {
            handler.postDelayed(timeout, PROX_MS);
        } else {
            complete(true);
        }
    }

    private void complete(boolean clear) {
        if (!samplingDistance) return;
        samplingDistance = false;
        handler.removeCallbacks(timeout);
        sensors.unregisterListener(this, proximity);
        try {
            if (clear && armed && !power.isInteractive()) wake();
        } finally {
            if (sampling.isHeld()) sampling.release();
        }
    }

    private void wake() {
        power.wakeUp(SystemClock.uptimeMillis(), PowerManager.WAKE_REASON_GESTURE,
                "wuwa:pickup", Display.DEFAULT_DISPLAY);
    }

    @Override public void onAccuracyChanged(Sensor sensor, int accuracy) {}
}
