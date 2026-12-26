/*
 * SPDX-FileCopyrightText: The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */
package org.lineageos.m2391.gestures;

import android.content.Context;
import android.os.Bundle;
import android.provider.Settings;

import androidx.preference.PreferenceScreen;
import androidx.preference.SwitchPreferenceCompat;

import com.android.settingslib.collapsingtoolbar.CollapsingToolbarBaseActivity;
import com.android.settingslib.widget.SettingsBasePreferenceFragment;

/** Settings entry for the vendor raise sensor, which has no standard wake-gesture type. */
public final class LiftToWakeSettings extends CollapsingToolbarBaseActivity {
    private static final String TAG_FRAGMENT = "lift_to_wake";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        if (savedInstanceState == null) {
            getSupportFragmentManager()
                    .beginTransaction()
                    .replace(
                            com.android.settingslib.collapsingtoolbar.R.id.content_frame,
                            new LiftToWakeFragment(),
                            TAG_FRAGMENT)
                    .commit();
        }
    }

    public static final class LiftToWakeFragment extends SettingsBasePreferenceFragment {
        private SwitchPreferenceCompat mSwitch;

        @Override
        public void onCreatePreferences(Bundle savedInstanceState, String rootKey) {
            Context context = getPreferenceManager().getContext();
            PreferenceScreen screen = getPreferenceManager().createPreferenceScreen(context);
            mSwitch = new SwitchPreferenceCompat(context);
            mSwitch.setTitle(R.string.lift_to_wake_title);
            mSwitch.setSummary(R.string.lift_to_wake_summary);
            mSwitch.setPersistent(false);
            mSwitch.setOnPreferenceChangeListener((preference, value) ->
                    Settings.Secure.putInt(requireContext().getContentResolver(),
                            LiftToWakeController.SETTING, (Boolean) value ? 1 : 0));
            screen.addPreference(mSwitch);
            setPreferenceScreen(screen);
        }

        @Override
        public void onResume() {
            super.onResume();
            mSwitch.setChecked(Settings.Secure.getInt(requireContext().getContentResolver(),
                    LiftToWakeController.SETTING, 0) != 0);
        }
    }
}
