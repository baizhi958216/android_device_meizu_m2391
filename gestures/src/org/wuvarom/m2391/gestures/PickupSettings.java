// SPDX-License-Identifier: Apache-2.0
package org.wuvarom.m2391.gestures;

import android.os.Bundle;
import android.preference.PreferenceActivity;
import android.preference.SwitchPreference;
import android.preference.PreferenceScreen;
import android.provider.Settings;

public final class PickupSettings extends PreferenceActivity {
    private SwitchPreference toggle;

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        toggle = new SwitchPreference(this);
        toggle.setPersistent(false);
        toggle.setTitle(R.string.lift_to_wake_title);
        toggle.setSummary(R.string.lift_to_wake_summary);
        toggle.setOnPreferenceChangeListener((p, value) -> Settings.Secure.putInt(
                getContentResolver(), PickupMonitor.SETTING, Boolean.TRUE.equals(value) ? 1 : 0));
        PreferenceScreen page = getPreferenceManager().createPreferenceScreen(this);
        page.addPreference(toggle);
        setPreferenceScreen(page);
        if (getActionBar() != null) getActionBar().setDisplayHomeAsUpEnabled(true);
    }

    @Override protected void onResume() {
        super.onResume();
        toggle.setChecked(Settings.Secure.getInt(getContentResolver(), PickupMonitor.SETTING, 0) == 1);
    }

    @Override public boolean onNavigateUp() { finish(); return true; }
}
