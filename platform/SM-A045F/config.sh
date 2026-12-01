# Device Configuration for Samsung Galaxy A04 (SM-A045F)
DEVICE_NAME="Samsung Galaxy A04"
DEVICE_CODENAME="a04"
DEVICE_MODEL="SM-A045F"
DEVICE_SOC="mt6765"
DEVICE_PLATFORM="mt6765"

# Architecture & ABI (SM-A045F uses 64-bit kernel with 32-bit/64-bit userspace support)
TARGET_ARCH="arm64"
TARGET_CPU_ABILIST="arm64-v8a,armeabi-v7a,armeabi"
TARGET_IS_64_BIT="true"

# Super Partition Configuration (Standard 32GB/64GB MT6765 Samsung layout)
# Note: Verify exact bytes via `blockdev --getsize64 /dev/block/by-name/super` on your device
SUPER_SIZE="6442450944"
SUPER_METADATA_SLOTS="2"
SUPER_GROUP_NAME="group_basic"
SUPER_GROUP_SIZE="6438256640"

# Partitions included in super.img
# SM-A045F stock uses system, vendor, product, odm (system_ext is merged into system on stock, or dynamic in port)
SUPER_PARTITIONS="system product vendor odm"
HAS_SYSTEM_EXT="false"
HAS_VNDK="true"
VNDK_VERSION="31"

# Display & Hardware Specs
LCD_DENSITY="300"
SCREEN_RESOLUTION="720x1600"
HAS_FINGERPRINT="false"
HAS_NFC="false"
HAS_AOD="false"
HAS_DEX="false"

# Filesystem & Kernel
STOCK_FILESYSTEM="ext4"
KERNEL_VERSION="4.19"
USE_UI_8_TETHERING_APEX="True"
