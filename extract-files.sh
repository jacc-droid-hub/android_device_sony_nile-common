#!/bin/bash
#
# Copyright (C) 2018-2019 The LineageOS Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

set -e

# Load extract_utils and do some sanity checks
MY_DIR="${BASH_SOURCE%/*}"
if [[ ! -d "${MY_DIR}" ]]; then MY_DIR="${PWD}"; fi

LINEAGE_ROOT="${MY_DIR}"/../../..

HELPER="${LINEAGE_ROOT}/vendor/lineage/build/tools/extract_utils.sh"
if [ ! -f "${HELPER}" ]; then
    echo "Unable to find helper script at ${HELPER}"
    exit 1
fi
source "${HELPER}"

function blob_fixup() {
    case "${1}" in
    vendor/bin/sony-modem-switcher)
        # Read the modem configs from /vendor/modemconf, and the selected config from vendor props
        # (ModemConfig's persist.vendor.somc.cust.modemX, copied by init.qcom.rc), as on tama
        sed -i "s/\/oem\/modem-config\/%s\/modem.conf/\/vendor\/modemconf\/%s\/modem.conf/" "${2}"
        sed -i "s/\/oem\/modem-config\/modem.conf/\/vendor\/modemconf\/modem.conf/" "${2}"
        sed -i "s/persist.radio.multisim.config/vendor.radio.multisim.config\x00/" "${2}"
        sed -i -r 's/persist\.somc\.cust\.modem(0|1)\x00/persist.vendor.somc.sim\1\x00/' "${2}"
        ;;
    vendor/etc/init/init.sony-modem-switcher.rc)
        sed -i "s/\/system\/bin\/sony-modem-switcher/\/vendor\/bin\/sony-modem-switcher/" "${2}"
        sed -i -r 's/persist\.somc\.cust\.modem(0|1)/persist.vendor.somc.sim\1/' "${2}"
        ;;
    vendor/etc/acdbdata/Sony/Sony_ganges_Global_cal.acdb)
        # Play music (app type 0x11130) through Qualcomm's SA+ chain (0x1000ffff) instead of
        # Sony's (0x10002101). It has the equalizer, bass boost and virtualizer, and it is the
        # only one the kernel lets them run on.
        LC_ALL=C sed -i "s/\x30\x11\x01\x00\x01\x21\x00\x10/\x30\x11\x01\x00\xff\xff\x00\x10/" "${2}"
        ;;
    vendor/etc/acdbdata/Sony/Sony_ganges_Headset_cal.acdb)
        # Sony lowers headphone playback here (RX_CODEC_GAIN, Q13): by 10.5 dB (0x098d) on
        # pioneer, voyager and discovery, by 8 dB (0x0cbd) on kirin and mermaid.
        # Set it to 0 dB (0x2000), the codec stays clean up to full scale.
        case "${DEVICE}" in
        kirin|mermaid)
            # Calls share the stored 0x0cbd, so point the headphone entry at the stored 0x2000
            LC_ALL=C sed -i "s/\x4a\x07\x00\x00\x12\x09\x00\x00/\x4a\x07\x00\x00\x96\x04\x00\x00/" "${2}"
            ;;
        *)
            LC_ALL=C sed -i "s/\x04\x00\x00\x00\x8d\x09\x00\x00/\x04\x00\x00\x00\x00\x20\x00\x00/" "${2}"
            ;;
        esac
        ;;
    vendor/etc/perf/perfboostsconfig.xml)
        # Keep the CPUs out of power collapse during app launches on sdm630 (resource 0x40400000).
        # Sony has that in launch boost type 2, but our power HAL only requests type 1.
        sed -i '/Type="1".*Target="sdm630"/,/\/>/s/0x41800000, 0xFF"/0x41800000, 0xFF, 0x40400000, 0x1"/' "${2}"
        ;;
    vendor/lib/libbtnv.so)
        sed -i "s/.bt_nv.bin/.bt_nv.noo/" "${2}"
        ;;
    vendor/lib64/libbtnv.so)
        sed -i "s/.bt_nv.bin/.bt_nv.noo/" "${2}"
        ;;
    esac
}

# Default to sanitizing the vendor folder before extraction
CLEAN_VENDOR=true

SECTION=
KANG=

while [ "${#}" -gt 0 ]; do
    case "${1}" in
        -n | --no-cleanup )
                CLEAN_VENDOR=false
                ;;
        -k | --kang )
                KANG="--kang"
                ;;
        -s | --section )
                SECTION="${2}"; shift
                CLEAN_VENDOR=false
                ;;
        * )
                SRC="${1}"
                ;;
    esac
    shift
done

if [ -z "${SRC}" ]; then
    SRC="adb"
fi

# Initialize the helper for common device
setup_vendor "${DEVICE_COMMON}" "${VENDOR}" "${LINEAGE_ROOT}" true "${CLEAN_VENDOR}"

extract "${MY_DIR}/proprietary-files.txt" "${SRC}" \
        "${KANG}" --section "${SECTION}"
extract "${MY_DIR}/proprietary-files-mcfg.txt" "${SRC}" \
        "${KANG}" --section "${SECTION}"
# Pinned: extract from an H3123 50.2.A.3.77 dump (see proprietary-files-tar.txt)
extract "${MY_DIR}/proprietary-files-tar.txt" "${SRC}" \
        "${KANG}" --section "${SECTION}"

if [ -s "${MY_DIR}/../${DEVICE}/proprietary-files.txt" ]; then
    # Reinitialize the helper for device
    source "${MY_DIR}/../${DEVICE}/extract-files.sh"
    setup_vendor "${DEVICE}" "${VENDOR}" "${LINEAGE_ROOT}" false "${CLEAN_VENDOR}"

    extract "${MY_DIR}/../${DEVICE}/proprietary-files.txt" "${SRC}" \
            "${KANG}" --section "${SECTION}"
fi

COMMON_BLOB_ROOT="${LINEAGE_ROOT}/vendor/${VENDOR}/${DEVICE_COMMON}/proprietary"

"${MY_DIR}/setup-makefiles.sh"
