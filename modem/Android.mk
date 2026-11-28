LOCAL_PATH := $(call my-dir)

# /system/etc/customization/modem links for the *_tar.mbn modem switcher (nile devices).
# "default" is the config used when nothing else is selected; reset_modemst* clear the modem EFS.
# Same approach as yoshino-common/hardware/modem.
ifneq ($(NILE_MODEM_DEFAULT_CONFIG),)
CUSTOMIZATION_MODEM_SYMLINKS := $(TARGET_OUT)/etc/customization/modem
$(CUSTOMIZATION_MODEM_SYMLINKS):
	@echo "Create customization modem links: $@"
	@mkdir -p $@
	$(hide) ln -sf amss_fs_empty.mbn $@/reset_modemst1
	$(hide) ln -sf amss_fs_empty.mbn $@/reset_modemst2
	$(hide) ln -sf $(NILE_MODEM_DEFAULT_CONFIG) $@/default

ALL_DEFAULT_INSTALLED_MODULES += $(CUSTOMIZATION_MODEM_SYMLINKS)
endif
