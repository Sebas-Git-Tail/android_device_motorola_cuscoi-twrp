#!/system/bin/sh
# Arranca el ADSP (necesario para batería/cargador) después de que TWRP
# cargó los módulos de vendor_dlkm (adsp_loader_dlkm, qti_glink_charger, ...).

SLOT=$(getprop ro.boot.slot_suffix)
mkdir -p /firmware
mount -t ext4 -o ro /dev/block/bootdevice/by-name/modem$SLOT /firmware
echo -n /firmware/image > /sys/module/firmware_class/parameters/path
echo 1 > /proc/sys/kernel/firmware_config/force_sysfs_fallback
[ -e /sys/kernel/boot_adsp/boot ] && echo 1 > /sys/kernel/boot_adsp/boot

exit 0
