#!/bin/bash
# SPDX-License-Identifier: Apache-2.0

# Sourced by build/envsetup.sh. Keep temporary variables out of the build shell.
(
    top=$(gettop) || exit 1
    patch_dir="$top/device/meizu/m2391/patches"
    patches=(
        "hardware/qcom-caf/common:hardware-qcom-caf-common-audio-multilib.patch"
        "hardware/qcom-caf/sm8550/audio/agm:hardware-qcom-caf-sm8550-audio-agm-portability.patch"
        "hardware/qcom-caf/sm8550/display:hardware-qcom-caf-sm8550-display-boot-resolution.patch"
        "hardware/qcom-caf/sm8550/display:hardware-qcom-caf-sm8550-display-linux-618-ion.patch"
    )
    pending=()
    for entry in "${patches[@]}"; do
        repo="$top/${entry%%:*}"
        patch="$patch_dir/${entry#*:}"
        if [[ ! -e "$repo/.git" || ! -r "$patch" ]]; then
            echo "m2391: missing checkout or patch for $entry" >&2
            exit 1
        fi
        if git -C "$repo" apply --reverse --check "$patch" 2>/dev/null; then
            continue
        fi
        if ! git -C "$repo" apply --check "$patch"; then
            echo "m2391: ${entry#*:} does not apply cleanly in ${entry%%:*}" >&2
            exit 1
        fi
        pending+=("$entry")
    done

    for entry in "${pending[@]}"; do
        git -C "$top/${entry%%:*}" apply "$patch_dir/${entry#*:}" || exit 1
        echo "m2391: applied ${entry#*:}"
    done
)
