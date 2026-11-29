# Open modem switching for nile devices whose modem loads Sony *_tar.mbn configs.
# Usage (device.mk): NILE_MODEM_DEFAULT_CONFIG := amss_fsg_<device>_tar.mbn
#                    $(call inherit-product, device/sony/nile-common/modem/modem.mk)
# The device's vendor repo provides etc/customization/modem/*.mbn.

# CustomizationSelector and its carrier -> modem config mapping, shared with yoshino
$(call inherit-product, hardware/sony/XperiaParts/CustomizationSelector/customizationselector.mk)

PRODUCT_COPY_FILES += \
    device/sony/nile-common/modem/init.sony-modem-switcher-tar.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.sony-modem-switcher-tar.rc
