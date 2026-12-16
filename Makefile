include $(TOPDIR)/rules.mk
include $(INCLUDE_DIR)/kernel.mk

PKG_NAME:=rtl88x2bu
PKG_RELEASE:=1

PKG_SOURCE_PROTO:=git
PKG_SOURCE_URL:=https://github.com
PKG_SOURCE_DATE:=2026-10-21
PKG_SOURCE_VERSION:=d31ffa8
PKG_MIRROR_HASH:=skip

PKG_LICENSE:=GPL-2.0
PKG_MAINTAINER:=Custom

include $(INCLUDE_DIR)/package.mk

define KernelPackage/rtl88x2bu
  SUBMENU:=Wireless Drivers
  TITLE:=Realtek RTL8812BU/RTL8822BU USB Wi-Fi driver (morrownr)
  DEPENDS:=@USB_SUPPORT +kmod-usb-core +kmod-cfg80211
  FILES:=$(PKG_BUILD_DIR)/88x2bu.ko
  AUTOLOAD:=$(call AutoProbe,88x2bu)
endef

define KernelPackage/rtl88x2bu/description
  Out-of-tree Realtek RTL8812BU / RTL8822BU USB Wi-Fi driver from morrownr/88x2bu-20210702.
endef

NOSTDINC_FLAGS := \
	$(KERNEL_NOSTDINC_FLAGS) \
	-I$(PKG_BUILD_DIR) \
	-I$(PKG_BUILD_DIR)/include \
	-I$(STAGING_DIR)/usr/include/mac80211-backport \
	-I$(STAGING_DIR)/usr/include/mac80211-backport/uapi \
	-I$(STAGING_DIR)/usr/include/mac80211 \
	-I$(STAGING_DIR)/usr/include/mac80211/uapi \
	-include backport/backport.h

MAKE_OPTS:= \
	$(KERNEL_MAKE_FLAGS) \
	M="$(PKG_BUILD_DIR)" \
	NOSTDINC_FLAGS="$(NOSTDINC_FLAGS)" \
	CONFIG_RTL8822BU=m \
	CONFIG_PLATFORM_I386_PC=n \
	CONFIG_PLATFORM_OPENWRT=y \
	USER_EXTRA_CFLAGS="-DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT -DRTW_BACKPORTS_6_17 -Wno-error"

define Build/Configure
	rm -f $(PKG_BUILD_DIR)/include/linux/wireless.h
endef

define Build/Compile
	+$(MAKE) $(PKG_JOBS) -C "$(LINUX_DIR)" \
		$(MAKE_OPTS) \
		modules
endef

$(eval $(call KernelPackage,rtl88x2bu))
