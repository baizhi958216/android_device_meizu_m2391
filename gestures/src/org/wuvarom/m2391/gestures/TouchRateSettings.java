// SPDX-License-Identifier: Apache-2.0
package org.wuvarom.m2391.gestures;

import android.app.ListActivity;
import android.content.Intent;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import android.content.pm.ResolveInfo;
import android.os.Bundle;
import android.os.UserHandle;
import android.view.View;
import android.widget.ArrayAdapter;
import android.widget.ListView;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

public final class TouchRateSettings extends ListActivity {
    private final List<ApplicationInfo> apps = new ArrayList<>();

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        getListView().setChoiceMode(ListView.CHOICE_MODE_MULTIPLE);
        if (getActionBar() != null) getActionBar().setDisplayHomeAsUpEnabled(true);
    }

    @Override protected void onResume() {
        super.onResume();
        PackageManager pm = getPackageManager();
        Set<String> seen = new HashSet<>();
        apps.clear();
        Intent launch = new Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER);
        for (ResolveInfo item : pm.queryIntentActivities(launch, 0)) {
            ApplicationInfo app = item.activityInfo.applicationInfo;
            if (seen.add(app.packageName)) apps.add(app);
        }
        apps.sort(new ApplicationInfo.DisplayNameComparator(pm));
        List<String> labels = new ArrayList<>();
        for (ApplicationInfo app : apps) {
            String detail = TouchProfiles.automatic(app) ? getString(R.string.game_touch_automatic) : app.packageName;
            labels.add(app.loadLabel(pm) + "\n" + detail);
        }
        setListAdapter(new ArrayAdapter<String>(this, android.R.layout.simple_list_item_multiple_choice, labels) {
            @Override public boolean areAllItemsEnabled() { return false; }
            @Override public boolean isEnabled(int position) { return !TouchProfiles.automatic(apps.get(position)); }
        });
        Set<String> selected = TouchProfiles.selected(getContentResolver(), UserHandle.myUserId());
        for (int i = 0; i < apps.size(); i++) {
            ApplicationInfo app = apps.get(i);
            getListView().setItemChecked(i, TouchProfiles.automatic(app) || selected.contains(app.packageName));
        }
    }

    @Override protected void onListItemClick(ListView list, View view, int position, long id) {
        String pkg = apps.get(position).packageName;
        boolean checked = list.isItemChecked(position);
        if (!TouchProfiles.select(getContentResolver(), UserHandle.myUserId(), pkg, checked)) {
            list.setItemChecked(position, !checked);
        }
    }

    @Override public boolean onNavigateUp() { finish(); return true; }
}
