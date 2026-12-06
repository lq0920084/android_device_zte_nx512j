LOCAL_PATH := $(call my-dir)

include $(CLEAR_VARS)

LOCAL_MODULE_TAGS := optional
LOCAL_C_INCLUDES := system/core/init
LOCAL_CFLAGS := -Wall
LOCAL_SRC_FILES := init_nx513j.cpp
LOCAL_MODULE := libinit_nx513j

include $(BUILD_STATIC_LIBRARY)