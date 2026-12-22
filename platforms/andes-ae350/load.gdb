# Load the firmware and a Bao image into an Andes AE350 (4x AX66) through JTAG.
#
# Run gdb from $BAO_DEMOS_WRKDIR_PLAT, connect to the debug server and then:
#
#   (gdb) source /path/to/bao-demos/platforms/andes-ae350/load.gdb
#   (gdb) load_demo baremetal
#   (gdb) continue
#
# File paths are relative to the directory gdb runs from.

set confirm off
set pagination off

# Halt every hart at the U-Boot SPL entry point.
define reset_harts
	monitor reset halt
	monitor targets tap0_target_0
	monitor reg pc 0x800000
	monitor targets tap0_target_0_1
	monitor reg pc 0x800000
	monitor targets tap0_target_0_2
	monitor reg pc 0x800000
	monitor targets tap0_target_0_3
	monitor reg pc 0x800000
	monitor targets tap0_target_0
end

# U-Boot SPL, and the FIT image with OpenSBI and U-Boot proper.
define load_firmware
	restore u-boot-spl.bin binary 0x800000
	restore u-boot.itb binary 0x10000000
end

# load_demo <demo>: reset the board and load the firmware and the demo image.
define load_demo
	monitor target smp tap0_target_0 tap0_target_0_1 tap0_target_0_2 tap0_target_0_3
	reset_harts
	load_firmware
	restore $arg0/bao.uImage.gz binary 0x20000000
end
