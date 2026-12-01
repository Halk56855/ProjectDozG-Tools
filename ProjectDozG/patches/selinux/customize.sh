#!/bin/bash

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)/scripts/lib/common.sh"

PATCH_SELINUX() {
    echo " "

    if [ "$#" -ne 1 ]; then
        echo -e "Usage: ${FUNCNAME[0]} <EXTRACTED_FIRM_DIR>"
        return 1
    fi
    SHOW_MODULE_PROP patches selinux

    local EXTRACTED_FIRM_DIR="$1"
    local TARGET_ROM_SYSTEM_EXT_DIR="$(GET_SYSTEM_EXT_DIR "$EXTRACTED_FIRM_DIR")"

    echo -e "Patching selinux."

    UNSUPPORTED_SELINUX=(
        "audiomirroring"
        "fabriccrypto"
        "hal_dsms_default"
        "qb_id_prop"
        "hal_dsms_service"
        "proc_compaction_proactiveness"
        "sbauth"
        "ker_app"
        "kpp_app"
        "kpp_data"
        "attiqi_app"
        "kpoc_charger"
        "sec_diag"
        "mosey_app"
        "vendor_smcinvoke_device"
        "perf_prop"
        "uwb_regulation_skip_prop"
        "wvkprov_prop"
    )

    if [ -d "${EXTRACTED_FIRM_DIR}/system" ]; then
        echo "- Patching selinux for system"
        local PLAT_SEPOLICY="${EXTRACTED_FIRM_DIR}/system/system/etc/selinux/plat_sepolicy.cil"
        if [ -f "$PLAT_SEPOLICY" ]; then
            REMOVE_LINE '(genfscon sysfs "/bus/usb/devices" (u object_r sysfs_usb ((s0) (s0))))' "$PLAT_SEPOLICY" >/dev/null 2>&1 || true
            REMOVE_LINE '(genfscon proc "/sys/vm/compaction_proactiveness" (u object_r proc_compaction_proactiveness ((s0) (s0))))' "$PLAT_SEPOLICY" >/dev/null 2>&1 || true
        fi
    else
        echo -e "- No system directory found."
    fi

    if [ -n "$TARGET_ROM_SYSTEM_EXT_DIR" ] && [ -d "$TARGET_ROM_SYSTEM_EXT_DIR" ]; then
        echo -e "- Patching selinux for system_ext"

        local MAPPING_DIR="${TARGET_ROM_SYSTEM_EXT_DIR}/etc/selinux/mapping"
        if [ -d "$MAPPING_DIR" ]; then
            while IFS= read -r -d '' SELINUX_FILE; do
                [ -f "$SELINUX_FILE" ] || continue
                for keyword in "${UNSUPPORTED_SELINUX[@]}"; do
                    if grep -qF -- "$keyword" "$SELINUX_FILE" 2>/dev/null; then
                        sed -i "\|$keyword|d" "$SELINUX_FILE" 2>/dev/null || true
                    fi
                done
            done < <(find "$MAPPING_DIR" -type f -name "*.0.cil" -print0 2>/dev/null || true)
        else
            echo "  - No mapping directory found in system_ext, skipping .cil mapping cleanup."
        fi

        local EXT_SEPOLICY="${TARGET_ROM_SYSTEM_EXT_DIR}/etc/selinux/system_ext_sepolicy.cil"
        local EXT_PROP_CTX="${TARGET_ROM_SYSTEM_EXT_DIR}/etc/selinux/system_ext_property_contexts"

        if [ -f "$EXT_SEPOLICY" ]; then
            REMOVE_LINE '(genfscon proc "/sys/kernel/firmware_config" (u object_r proc_fmw ((s0) (s0))))' "$EXT_SEPOLICY" >/dev/null 2>&1 || true
            REMOVE_LINE '(genfscon proc "/sys/vm/compaction_proactiveness" (u object_r proc_compaction_proactiveness ((s0) (s0))))' "$EXT_SEPOLICY" >/dev/null 2>&1 || true
        fi

        if [ -f "$EXT_PROP_CTX" ]; then
            REMOVE_LINE 'init.svc.vendor.wvkprov_server_hal                           u:object_r:wvkprov_prop:s0' "$EXT_PROP_CTX" >/dev/null 2>&1 || true
        fi
    else
        echo -e "- No system_ext directory found (or merged into system for SM-A045F)."
    fi

    return 0
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
    if [ "$#" -eq 0 ]; then
        echo "Usage: $0 <FUNCTION> [ARGS...]"
        echo "Functions: PATCH_SELINUX"
        exit 1
    fi
    "$@"
fi
