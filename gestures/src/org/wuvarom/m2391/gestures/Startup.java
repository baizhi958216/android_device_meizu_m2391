// SPDX-License-Identifier: Apache-2.0
package org.wuvarom.m2391.gestures;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

public final class Startup extends BroadcastReceiver {
    @Override
    public void onReceive(Context context, Intent intent) {
        context.startService(new Intent(context, HardwareService.class));
    }
}
