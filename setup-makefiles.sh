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

INITIAL_COPYRIGHT_YEAR=2018

# Load extract_utils and do some sanity checks
MY_DIR="${BASH_SOURCE%/*}"
if [[ ! -d "${MY_DIR}" ]]; then MY_DIR="${PWD}"; fi

LINEAGE_ROOT="${MY_DIR}/../../.."

HELPER="${LINEAGE_ROOT}/vendor/lineage/build/tools/extract_utils.sh"
if [ ! -f "${HELPER}" ]; then
    echo "Unable to find helper script at ${HELPER}"
    exit 1
fi
source "${HELPER}"

# Initialize the helper for common
setup_vendor "${DEVICE_COMMON}" "${VENDOR}" "${LINEAGE_ROOT}" true

# Copyright headers and guards
write_headers "discovery pioneer voyager kirin mermaid"

# TA stack for the *_tar.mbn phones (see proprietary-files-tar.txt). Written first: the first
# PRODUCT_COPY_FILES entry for a path wins, so it replaces the base list's Xperia 10 copies.
printf 'ifneq ($(filter %%_pioneer %%_discovery %%_voyager,$(TARGET_PRODUCT)),)\nPRODUCT_COPY_FILES += \\\n' >> "$PRODUCTMK"
grep -v '^#' "${MY_DIR}/proprietary-files-tar.txt" | sed -e '/^$/d' -e 's/^[^:]*://' -e 's/|.*//' | \
    awk -v v="vendor/${VENDOR}/${DEVICE_COMMON}/proprietary" '{d=$0; sub(/^ta-pie\/vendor\//,"",d); printf "    %s/%s:$(TARGET_COPY_OUT_VENDOR)/%s%s\n", v, $0, d, (NR<n?" \\":"")}' n="$(grep -v '^#' "${MY_DIR}/proprietary-files-tar.txt" | sed '/^$/d' | wc -l)" >> "$PRODUCTMK"
printf 'endif\n\n' >> "$PRODUCTMK"

# The standard common blobs
write_makefiles "${MY_DIR}/proprietary-files.txt" true

# MCFG modem switcher: ganges only (nile devices use *_tar.mbn + CustomizationSelector)
printf '\nifneq ($(filter %%_kirin %%_mermaid,$(TARGET_PRODUCT)),)\n' >> "$PRODUCTMK"
write_makefiles "${MY_DIR}/proprietary-files-mcfg.txt" true
printf 'endif\n' >> "$PRODUCTMK"

# Finish
write_footers

if [ -s "${MY_DIR}/../${DEVICE}/proprietary-files.txt" ]; then
    # Reinitialize the helper for device
    INITIAL_COPYRIGHT_YEAR="$DEVICE_BRINGUP_YEAR"
    setup_vendor "${DEVICE}" "${VENDOR}" "${LINEAGE_ROOT}" false

    # Copyright headers and guards
    write_headers

    # The standard device blobs
    write_makefiles "${MY_DIR}/../${DEVICE}/proprietary-files.txt" true

    # Finish
    write_footers
fi
