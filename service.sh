#!/system/bin/sh
MODDIR=${0%/*}
sleep 10

write() {
	
	[[ ! -f "$1" ]] && return 1
	
	chmod +w "$1" 2> /dev/null
	
	if ! echo "$2" > "$1" 2> /dev/null
	then
		echo "Failed: $1 → $2"
		return 1
	fi
}

function get_busybox_dir() {
BUSYBOX=$(find /data/adb/ -type f -name busybox | head -n 1)
}
get_busybox_dir

# Permissive SELinux
setenforce 0

# Unmount
mount -o remount, rw /dev
mount -o remount, rw /system
mount -o remount, rw /sys
mount -o remount, rw /proc
mount -o remount, rw /vendor
mount -o remount, rw /vendor_dlkm

# Best Kernel Parameters
echo "1" > /sys/devices/platform/goodix_ts.0/goodix_ts_report_rate
echo "1" > /sys/kernel/tracing/events/block/block_touch_buffer/enable
echo "state:enabled" > /sys/devices/platform/goodix_ts.0/goodix_ts_double_tap
echo "state:enabled" > /sys/devices/platform/goodix_ts.0/goodix_ts_aod
echo "state:enabled" > /sys/devices/platform/goodix_ts.0/goodix_ts_fod
echo "state:enabled" > /sys/devices/platform/goodix_ts.0/goodix_ts_esd_info
echo "state:enabled" > /sys/devices/platform/goodix_ts.0/goodix_ts_touch_boost
echo "1" > /sys/devices/platform/goodix_ts.0/goodix_ts_irq_info
echo "1" > /sys/devices/platform/goodix_ts.0/gesture/enable
echo "1" > /sys/touchpanel/double_tap
echo "1" > /sys/devices/virtual/touch/touch_dev/bump_sample_rate
echo "1" > /sys/devices/virtual/touch/touch_dev/clicktouch_raw
echo "1" > /sys/devices/virtual/touch/touch_dev/enable_touch_delta
echo "1" > /sys/devices/virtual/touch/touch_dev/enable_touch_raw
echo "1" > /sys/devices/virtual/touch/touch_dev/fod_press_status
echo "1" > /sys/devices/virtual/touch/touch_dev/touch_thp_downthd
echo "1" > /sys/devices/virtual/touch/touch_dev/touch_thp_dump
echo "1" > /sys/devices/virtual/touch/touch_dev/touch_thp_islandthd
echo "1" > /sys/devices/virtual/touch/touch_dev/touch_thp_movethd
echo "1" > /sys/devices/virtual/touch/touch_dev/touch_thp_noisefilter
echo "1" > /sys/devices/virtual/touch/touch_dev/touch_thp_smooth
echo "1" > /sys/devices/virtual/touch/touch_dev/touch_thp_upthd
echo "1" > /sys/devices/virtual/touch/touch_dev/resolution_factor
echo "Y" > /sys/module/wacom/parameters/touch_arbitration
echo "Y" > /sys/module/d8g_helper/parameters/touch_boost
echo "Y" > /sys/module/d8g_helper/parameters/touch_boost_cpu
echo "Y" > /sys/module/d8g_helper/parameters/touch_boost_mode
echo "Y" > /sys/module/d8g_helper/parameters/touch_boost_qos
echo "Y" > /sys/module/hid_magicmouse/parameters/scroll_acceleration
echo "Y" > /sys/module/hid_magicmouse/parameters/emulate_scroll_wheel
echo "1" > /proc/sys/walt/input_boost/sched_boost_on_input
echo "1" > /proc/sys/walt/input_boost/powerkey_sched_boost_on_input

# Optimize Sensors
chown root:everybody /system/lib64/libSurfaceFlingerProp.so
chown root:everybody /system/lib/libinputflinger.so
chown root:everybody /vendor/lib/libTouchInputVM.so
chown root:everybody /vendor/lib/sensors.touch.detect.so
chown root:everybody /vendor/lib/vendor.xiaomi.hw.touchfeature@1.0.so
chown root:everybody /vendor/lib64/vendor.xiaomi.hw.touchfeature@1.0.so
chown root:everybody /vendor/lib/vendor.xiaomi.sensor.citsensorservice@1.1.so
chown root:everybody /vendor/lib/vendor.xiaomi.sensor.citsensorservice@2.0.so
chown root:everybody /vendor_dlkm/lib/modules/xiaomi_touch.ko
chown root:everybody /vendor_dlkm/lib/modules/goodix_core.ko
chown root:everybody /vendor_dlkm/lib/modules/goodix_3626.ko
chown root:everybody /vendor_dlkm/lib/modules/goodix_health
chown root:everybody /vendor_dlkm/lib/modules/msm_drm.ko
chown root:everybody /vendor_dlkm/lib/modules/msm_ext_display.ko
chown root:everybody /vendor_dlkm/lib/modules/sensors_ssc.ko
chown root:everybody /vendor_dlkm/lib/modules/swr_haptics_dlkm.ko
chown root:everybody /vendor_dlkm/lib/modules/nt36xxx-spi.ko
chown root:everybody /vendor_dlkm/lib/modules/nt36xxx-i2c.ko
chown root:everybody /vendor_dlkm/lib/modules/synaptics_dsx.ko

# Calibrate Touch Screen
strings /system/lib/libinputflinger.so | grep -iE '(^touch\.|[ ][ ]touch\.)'| sed -e 's/^[ \t]*//' | sort -n | uniq

strings /system/lib64/libSurfaceFlingerProp.so | grep -iE '(^touch\.|[ ][ ]touch\.)'| sed -e 's/^[ \t]*//' | sort -n | uniq

# Tables Tweaks
su -c "cmd settings put secure refresh_rate_mode 2"
su -c "cmd settings put secure miui_refresh_rate 1"
su -c "cmd settings put secure touch_exploration_enabled 1"
su -c "cmd settings put secure windowsmgr.max_events_per_sec 150"
su -c "cmd settings put secure view.minimum_fling_velocity 25"
su -c "cmd settings put secure touch_exploration_enabled 1"
su -c "cmd settings put secure ro.max.fling_velocity 12000"
su -c "cmd settings put secure ro.min.fling_velocity 8000"
su -c "cmd settings put secure ro.min_pointer_dur 8"
su -c "cmd settings put secure screen_game_mode 1"

su -c "cmd settings put system touch_exploration_enabled 1"
su -c "cmd settings put system screen_game_mode 1"
su -c "cmd settings put system refresh_rate_mode 2"
su -c "cmd settings put system touch_exploration_enabled 1"
su -c "cmd settings put system windowsmgr.max_events_per_sec 150"
su -c "cmd settings put system view.minimum_fling_velocity 25"
su -c "cmd settings put system ro.max.fling_velocity 12000"
su -c "cmd settings put system ro.min.fling_velocity 8000"
su -c "cmd settings put system ro.min_pointer_dur 8"

# Setprop Tweaks - touchscreen improve, gyroscope improve, smooth ui
setprop debug.hwui.disable_vsync true
setprop hwui.disable_vsync true
setprop ro.vsync.control 0
setprop ro.sf.delayedtouches 0
setprop persist.device_config.runtime_native.usap_pool_enabled true
setprop ro.surface_flinger.max_frame_buffer_acquired_buffers 3
setprop persist.device_config.input_native_boot.palm_rejection_enabled 1
setprop persist.sys.force_high_end_gfx 1
setprop ro.vendor.touchfeature.type 3
setprop com.qc.hardware 1
setprop scroll.accelerated.hw true
setprop debug.qctwa.statusbar 1
setprop ro.vendor.touchfeature.gamemode.enable true
setprop persist.dev.pm.dyn_samplingrate 1
setprop ro.product.multi_touch_enabled true
setprop ro.product.max_num_touch 10
setprop debug.egl.hw 1
setprop video.accelerate.hw 1
setprop view.touch_slop 2
setprop view.scroll_friction 0
setprop ro.media.dec.jpeg.memcap 8000000
setprop ro.media.enc.hprof.vid.bps 8000000
setprop windowsmgr.max_events_per_sec 150
setprop view.minimum_fling_velocity 25
setprop ro.max.fling_velocity 12000
setprop ro.min.fling_velocity 8000
setprop ro.min_pointer_dur 8
setprop debug.performance.tuning 1
setprop mot.proximity.distance 1
setprop persist.sys.scrollingcache 3
setprop debug.sf.hw 1
setprop ro.vendor.perf.scroll_opt true
setprop persist.sys.lgospd.enable 0
setprop persist.sys.pcsync.enable 0
setprop sys.use_fifo_ui 1
setprop debug.qc.hardware true
setprop debug.qctwa.preservebuf 1
setprop ro.qc.sensors.wl_dis true
setprop ro.qualcomm.bthci_transport smd
setprop ro.qualcomm.sensors.smd true
setprop debug.egl.swapinterval -60
setprop mot.proximity.distance 1
setprop debug.sf.auto_latch_unsignaled true
setprop debug.sf.use_phase_offsets_as_durations 1
setprop debug.sf.late.sf.duration 3000000
setprop debug.sf.late.app.duration 29000000
setprop debug.sf.early.sf.duration 15000000
setprop debug.sf.early.app.duration 11000000
setprop debug.sf.earlyGl.sf.duration 10000000
setprop debug.sf.earlyGl.app.duration 16000000
setprop pm.dexopt.bg-dexopt speed-profile
setprop pm.dexopt.shared speed
setprop debug.sf.latch_unsignaled 1
setprop debug.sf.disable_backpressure 1
setprop ro.sys.fw.dex2oat_thread_count 4
setprop dalvik.vm.boot-dex2oat-threads 8
setprop dalvik.vm.dex2oat-threads 4
setprop dalvik.vm.image-dex2oat-threads 4
setprop dalvik.vm.dex2oat-filter speed
setprop dalvik.vm.image-dex2oat-filter speed
setprop dalvik.vm.heapgrowthlimit 256m
setprop dalvik.vm.heapstartsize 8m
setprop dalvik.vm.heapsize 512m
setprop dalvik.vm.heaptargetutilization 0.75
setprop dalvik.vm.heapminfree 512k
setprop dalvik.vm.heapmaxfree 8m
setprop persist.cust.tel.eons 1
setprop persist.sys.hw_screen_freq 120
setprop debug.cpurend.vsync false
setprop persist.sys.ui.accelerate 1
setprop hw3d.force 1
setprop hw2d.force 1
setprop ro.surfaceflinger.hardware 1
setprop ro.fb.mode 1
setprop debug.sf.enable_hwc_vds 1
setprop ro.sf.delayedtouches 1
setprop init.svc.touch-boost-sh running
setprop persist.sys.displayinset.top 1