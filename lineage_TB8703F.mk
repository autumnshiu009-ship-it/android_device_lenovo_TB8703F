#
# Copyright (C) 2017-2021 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/product_launched_with_m.mk)

# Android 15 VINTF only ships FCM 5-8; the device's original API 23 (FCM 3)
# framework matrix no longer exists, so pin shipping API level to 28 (FCM 5).
PRODUCT_SHIPPING_API_LEVEL := 28

# Inherit from TB8703F device
$(call inherit-product, device/lenovo/TB8703F/device.mk)

# build62 P0-3: WiFi-only P8 has no modem; remove the complete telephony/
# telecom/IMS/CNE/DPM app stack so no persistent process starts on first boot.
#
# The filter-out below is the requested product-level hook. NOTE: inherited
# product lists are still @inherit placeholders at this point, so it is a
# no-op for inherited entries (the same build59 Jelly lesson). The effective
# removal is:
#   - AOSP apps: Via's overrides list in
#     device/lenovo/msm8953-common/prebuilts/apps/Android.bp; the Make
#     module-overrides pass runs after inheritance expansion;
#   - PRODUCT_SYSTEM_SERVER_APPS Telecom: removed at its source in
#     build/make/target/product/handheld_system.mk (a filter here would also
#     not see the inherited value);
#   - Qualcomm APKs/daemons: removed from
#     vendor/lenovo/msm8953-common/msm8953-common-vendor.mk.
# The filter is kept so direct PRODUCT_PACKAGES additions in future device
# makefiles are also covered.
PRODUCT_PACKAGES := $(filter-out \
    TeleService Telecom MmsService TelephonyProvider TelephonyProviderHsum \
    SecureElement SimAppDialog, \
    $(PRODUCT_PACKAGES))
PRODUCT_SYSTEM_SERVER_APPS := $(filter-out Telecom,$(PRODUCT_SYSTEM_SERVER_APPS))

# China defaults (build59): boot in Simplified Chinese and Asia/Shanghai.
# PRODUCT_LOCALES drives ro.product.locale (gen_build_prop.py uses the first
# entry); the persist.* overrides land in /system/build.prop. Both are
# build.prop values, so a factory reset does not change them.
PRODUCT_LOCALES := zh_CN $(filter-out zh_CN,$(PRODUCT_LOCALES))
PRODUCT_PROPERTY_OVERRIDES += \
    persist.sys.locale=zh-CN \
    persist.sys.timezone=Asia/Shanghai

# Device identifier. This must come after all inclusions.
# build64: product/device is TB8703F (WiFi-only retail name). The camera/WCNSS
# guards in device/lenovo/msm8953-common/Android.mk and the vendor guards accept
# both TB8703F and the legacy TB8703N so the vendor blobs under
# vendor/lenovo/TB8703N still match.
PRODUCT_DEVICE := TB8703F
PRODUCT_NAME := lineage_TB8703F
BOARD_VENDOR := Lenovo
PRODUCT_BRAND := Lenovo
# Owner's unit is the WiFi-only TB-8703F; report the correct retail model.
PRODUCT_MODEL := Lenovo TB-8703F
PRODUCT_MANUFACTURER := Lenovo
TARGET_VENDOR := Lenovo

PRODUCT_GMS_CLIENTID_BASE := android-lenovo

# Android 15 的 gen_build_prop 不再接受 PRODUCT_BUILD_PROP_OVERRIDES 中的
# PRIVATE_BUILD_DESC / TARGET_DEVICE（"isn't a valid prop override"），
# 这里不再覆盖；BUILD_FINGERPRINT 仍单独设置。

# Set BUILD_FINGERPRINT variable to be picked up by both system and vendor build.prop
# Kept as TB-8703N: no verified stock fingerprint exists for the TB-8703F
# (WiFi) variant, and inventing a build number would make ro.build.fingerprint
# claim a ROM that never shipped. The device/product/model visible to users and
# apps is TB8703F / lineage_TB8703F / Lenovo TB-8703F.
BUILD_FINGERPRINT := "Lenovo/TB-8703N/TB-8703N:6.0.1/MMB29M/TB-8703N_USR_S038_180905_Q1241_PRC:user/release-keys"

# build64: build62 A/B showed Settings cold start 838.2 -> 786.8 ms (-6.1%)
# after `cmd package compile -m speed -f com.android.settings`; preopt Settings
# with the speed filter so the shipped image is already in that state. Only
# Settings; other apps keep their existing filters.
PRODUCT_DEXPREOPT_SPEED_APPS += Settings
