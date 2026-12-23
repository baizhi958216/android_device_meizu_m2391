/*
 * SPDX-FileCopyrightText: 2026 The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */
package org.lineageos.m2391.gestures;

import android.content.ContentResolver;
import android.content.Intent;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import android.content.pm.ResolveInfo;
import android.os.Bundle;
import android.os.UserHandle;
import android.preference.CheckBoxPreference;
import android.preference.PreferenceActivity;
import android.preference.PreferenceScreen;
import android.provider.Settings;

import java.text.Collator;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

public final class GameTouchSettings extends PreferenceActivity {
    private static final class AppEntry {
        final String packageName;
        final String label;
        final boolean automatic;

        AppEntry(String packageName, String label, boolean automatic) {
            this.packageName = packageName;
            this.label = label;
            this.automatic = automatic;
        }
    }

    private final ExecutorService mExecutor = Executors.newSingleThreadExecutor();
    private int mLoadGeneration;

    @Override
    public void onCreate(Bundle state) {
        super.onCreate(state);
        if (getActionBar() != null) {
            getActionBar().setDisplayHomeAsUpEnabled(true);
        }
        setPreferenceScreen(getPreferenceManager().createPreferenceScreen(this));
    }

    @Override
    public void onResume() {
        super.onResume();
        final int generation = ++mLoadGeneration;
        final int userId = UserHandle.myUserId();
        final PackageManager packages = getPackageManager();
        final ContentResolver resolver = getContentResolver();

        mExecutor.execute(() -> {
            Intent launcher = new Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER);
            Map<String, AppEntry> installed = new HashMap<>();
            for (ResolveInfo activity : packages.queryIntentActivities(launcher, 0)) {
                ApplicationInfo app = activity.activityInfo.applicationInfo;
                if (!installed.containsKey(app.packageName)) {
                    CharSequence rawLabel = app.loadLabel(packages);
                    String label = rawLabel != null ? rawLabel.toString() : app.packageName;
                    installed.put(app.packageName,
                            new AppEntry(app.packageName, label, GameTouchApps.isGame(app)));
                }
            }
            List<AppEntry> entries = new ArrayList<>(installed.values());
            Collator collator = Collator.getInstance();
            entries.sort((a, b) -> {
                int cmp = collator.compare(a.label, b.label);
                return cmp != 0 ? cmp : a.packageName.compareTo(b.packageName);
            });
            Set<String> selected = GameTouchApps.read(resolver, userId);

            runOnUiThread(() -> {
                if (isFinishing() || isDestroyed() || generation != mLoadGeneration) {
                    return;
                }
                populatePreferences(entries, selected, userId);
            });
        });
    }

    private void populatePreferences(List<AppEntry> entries, Set<String> selected, int userId) {
        PreferenceScreen screen = getPreferenceScreen();
        if (screen == null) {
            return;
        }
        screen.removeAll();
        for (AppEntry app : entries) {
            CheckBoxPreference preference = new CheckBoxPreference(this);
            preference.setPersistent(false);
            preference.setTitle(app.label);
            preference.setSummary(app.automatic
                    ? getString(R.string.game_touch_automatic) : app.packageName);
            preference.setChecked(app.automatic || selected.contains(app.packageName));
            preference.setEnabled(!app.automatic);
            preference.setOnPreferenceChangeListener((item, checked) -> {
                Set<String> updated = GameTouchApps.read(getContentResolver(), userId);
                if ((Boolean) checked) {
                    updated.add(app.packageName);
                } else {
                    updated.remove(app.packageName);
                }
                return Settings.Secure.putString(getContentResolver(), GameTouchApps.SETTING,
                        String.join(",", updated));
            });
            screen.addPreference(preference);
        }
    }

    @Override
    public void onDestroy() {
        ++mLoadGeneration;
        mExecutor.shutdownNow();
        super.onDestroy();
    }

    @Override
    public boolean onNavigateUp() {
        finish();
        return true;
    }
}
