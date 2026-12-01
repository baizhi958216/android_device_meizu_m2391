// SPDX-License-Identifier: Apache-2.0
package org.wuvarom.m2391.gestures;

import android.content.ContentResolver;
import android.content.pm.ApplicationInfo;
import android.provider.Settings;
import android.text.TextUtils;
import java.util.Arrays;
import java.util.Set;
import java.util.TreeSet;

final class TouchProfiles {
    static final String SETTING = "m2391_game_touch_apps";

    static boolean automatic(ApplicationInfo info) {
        return info.category == ApplicationInfo.CATEGORY_GAME
                || (info.flags & ApplicationInfo.FLAG_IS_GAME) != 0;
    }

    static Set<String> selected(ContentResolver resolver, int user) {
        String csv = Settings.Secure.getStringForUser(resolver, SETTING, user);
        return TextUtils.isEmpty(csv) ? new TreeSet<>() : new TreeSet<>(Arrays.asList(csv.split(",")));
    }

    static boolean select(ContentResolver resolver, int user, String pkg, boolean enabled) {
        Set<String> apps = selected(resolver, user);
        if (enabled) apps.add(pkg); else apps.remove(pkg);
        return Settings.Secure.putStringForUser(resolver, SETTING, String.join(",", apps), user);
    }
}
