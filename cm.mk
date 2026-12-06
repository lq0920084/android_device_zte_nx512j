# Copyright (C) 2014 The CyanogenMod Project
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

$(call inherit-product, device/nubia/nx513j/full_nx513j.mk)

# Inherit some common CM stuff.
$(call inherit-product, vendor/cm/config/common_full_phone.mk)

PRODUCT_NAME := cm_nx513j
BOARD_VENDOR := zte
TARGET_VENDOR := nubia
PRODUCT_DEVICE := nx513j


# CMHW
BOARD_USES_CYANOGEN_HARDWARE := true
BOARD_HARDWARE_CLASS += hardware/cyanogen/cmhw



PRODUCT_GMS_CLIENTID_BASE := android-zte

TARGET_VENDOR_PRODUCT_NAME := NX513J
TARGET_VENDOR_DEVICE_NAME := Z9MAX
PRODUCT_BUILD_PROP_OVERRIDES += TARGET_DEVICE=NX513J PRODUCT_NAME=NX513J

ifneq ($(SIGN_BUILD),true)
PRODUCT_BUILD_PROP_OVERRIDES += \
    BUILD_FINGERPRINT=nubia/NX513J/NX513J:5.1.1/LMY47V/eng.nubia.20160618.003512:user/release-keys \
    PRIVATE_BUILD_DESC="NX513J-user 5.1.1 LMY47V eng.nubia.20160618.003512 release-keys"
endif
