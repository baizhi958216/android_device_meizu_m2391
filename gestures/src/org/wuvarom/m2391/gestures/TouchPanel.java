// SPDX-License-Identifier: Apache-2.0
package org.wuvarom.m2391.gestures;

import java.io.FileOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

final class TouchPanel {
    private static final Path WAKE = Paths.get("/sys/class/meizu/tp/gesture_control");
    private static final String GAME = "/sys/devices/platform/goodix_ts.0/game_mode_node";
    private static final int TAP = 1 << 4;
    private static final int UDFPS = 1 << 24;
    private Boolean highRate;

    static int wakeMask(int current, boolean tap, boolean fingerprint) {
        int flags = current & ~(Integer.MIN_VALUE | TAP | UDFPS);
        if (tap) flags |= TAP;
        if (fingerprint) flags |= UDFPS;
        return flags == 0 ? 0 : flags | Integer.MIN_VALUE;
    }

    private static int readMask() throws IOException {
        return Integer.parseUnsignedInt(
                new String(Files.readAllBytes(WAKE), StandardCharsets.US_ASCII).trim(), 16);
    }

    void setWake(boolean tap, boolean fingerprint) throws IOException {
        int current = readMask();
        int desired = wakeMask(current, tap, fingerprint);
        if (current == desired) return;
        // The driver prints hexadecimal on read but accepts four little-endian bytes.
        try (FileOutputStream out = new FileOutputStream(WAKE.toFile())) {
            out.write(new byte[] {(byte) desired, (byte) (desired >>> 8),
                    (byte) (desired >>> 16), (byte) (desired >>> 24)});
        }
        if (readMask() != desired) throw new IOException("Touch wake mask was not applied");
    }

    void setHighRate(boolean enabled) throws IOException {
        if (Boolean.valueOf(enabled).equals(highRate)) return;
        try (FileOutputStream out = new FileOutputStream(GAME)) {
            out.write(enabled ? '1' : '0');
        }
        highRate = enabled;
    }
}
