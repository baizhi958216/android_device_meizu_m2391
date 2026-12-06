/*
 * SPDX-FileCopyrightText: 2026 The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */
package org.lineageos.m2391.gestures;

import android.content.Context;
import android.hardware.display.DisplayManager;
import android.os.Handler;
import android.os.SystemProperties;
import android.util.Log;
import android.view.Display;

/** Persists the built-in display resolution for early DRM mode selection on reboot. */
final class BootResolutionController implements DisplayManager.DisplayListener {
    private static final String TAG = "M2391BootResolution";
    private static final String PROP = "persist.sys.m2391.boot_resolution";

    private final DisplayManager mDisplayManager;

    BootResolutionController(Context context, Handler handler) {
        mDisplayManager = context.getSystemService(DisplayManager.class);
        if (mDisplayManager != null) {
            mDisplayManager.registerDisplayListener(this, handler);
            handler.post(this::sync);
        }
    }

    @Override
    public void onDisplayAdded(int displayId) {
        if (displayId == Display.DEFAULT_DISPLAY) {
            sync();
        }
    }

    @Override
    public void onDisplayRemoved(int displayId) {}

    @Override
    public void onDisplayChanged(int displayId) {
        if (displayId == Display.DEFAULT_DISPLAY) {
            sync();
        }
    }

    private void sync() {
        if (mDisplayManager == null) {
            return;
        }
        Display display = mDisplayManager.getDisplay(Display.DEFAULT_DISPLAY);
        if (display == null) {
            return;
        }
        Display.Mode mode = display.getMode();
        if (mode == null) {
            return;
        }
        int width = mode.getPhysicalWidth();
        int height = mode.getPhysicalHeight();
        if (width <= 0 || height <= 0) {
            return;
        }
        String desired = width + "x" + height;
        if (!desired.equals(SystemProperties.get(PROP, ""))) {
            try {
                SystemProperties.set(PROP, desired);
            } catch (RuntimeException e) {
                Log.w(TAG, "Unable to persist boot resolution " + desired, e);
            }
        }
    }
}
