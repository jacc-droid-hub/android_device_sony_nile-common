# Open modem switching for nile devices whose modem loads Sony *_tar.mbn configs.
# Usage (device.mk): NILE_MODEM_DEFAULT_CONFIG := amss_fsg_<device>_tar.mbn
#                    $(call inherit-product, device/sony/nile-common/modem/modem.mk)
# The device's vendor repo provides etc/customization/modem/*.mbn.

# Customization ids whose shared modem.conf (below) names a variant the nile modem configs call
# something else. Listed first so they win over the shared mapping.
PRODUCT_COPY_FILES += \
    device/sony/nile-common/modem/config/134/modem.conf:$(TARGET_COPY_OUT_SYSTEM)/etc/customization/modem/134/modem.conf \
    device/sony/nile-common/modem/config/310/modem.conf:$(TARGET_COPY_OUT_SYSTEM)/etc/customization/modem/310/modem.conf

# CustomizationSelector and its carrier -> modem config mapping, shared with yoshino
$(call inherit-product, hardware/sony/XperiaModules/CustomizationSelector/customizationselector.mk)

PRODUCT_COPY_FILES += \
    device/sony/nile-common/modem/init.sony-modem-switcher-tar.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.sony-modem-switcher-tar.rc
