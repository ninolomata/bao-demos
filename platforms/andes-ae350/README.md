# Andes AE350 (AX66)

This guide targets the AE350 platform with a four-hart AX66 cluster, 2 GiB of
DRAM and AIA (APLIC and IMSIC), running from an FPGA bitstream. There is no
storage to boot from: the firmware and Bao are downloaded into memory with GDB
through the JTAG debug server (ICEman or OpenOCD).

## 1) Get the firmware

Bao runs on top of the U-Boot SPL, OpenSBI and U-Boot built from the Andes AST
v5.4.0 release for this platform. OpenSBI is loaded at 0x0 and Bao at
0x200000. Build them as described in the release and copy the two resulting
images to the platform's working directory:

```
cp /path/to/u-boot/spl/u-boot-spl.bin $BAO_DEMOS_WRKDIR_PLAT
cp /path/to/u-boot/u-boot.itb $BAO_DEMOS_WRKDIR_PLAT
```

## 2) Create the Bao U-Boot image

Wrap Bao in a U-Boot image and compress the result, so the download through
JTAG is as small as possible:

```
mkimage -A riscv -O linux -T kernel -C none -a 0x200000 -e 0x200000\
    -n "Bao Hypervisor" -d $BAO_DEMOS_WRKDIR_IMGS/bao.bin\
    $BAO_DEMOS_WRKDIR_IMGS/bao.uImage
gzip -c $BAO_DEMOS_WRKDIR_IMGS/bao.uImage > $BAO_DEMOS_WRKDIR_IMGS/bao.uImage.gz
```

The U-Boot image itself is not compressed because U-Boot refuses to
decompress or copy an image larger than 64 MiB, which the demos with several
Linux guests exceed. Instead, U-Boot unpacks the whole file so that Bao lands
directly on its load address.

<!--- instruction#1 -->
## 3) Open the console

Connect to the board's UART at 115200 baud, for example:

```
minicom -D /dev/ttyUSB0 -b 115200
```

<!--- instruction#2 -->
## 4) Load the images

Start GDB in the platform's working directory and connect it to the debug
server (replace the address with the one of your setup):

```
cd $BAO_DEMOS_WRKDIR_PLAT
riscv64-unknown-elf-gdb -ex "target remote localhost:1111"
```

Then load the firmware and the demo image, and let the harts run:

```
(gdb) source $BAO_DEMOS/platforms/andes-ae350/load.gdb
(gdb) load_demo $DEMO
(gdb) continue
```

<!--- instruction#3 -->
## 5) Boot Bao

Stop U-Boot's autoboot, or wait for it to give up. Unpack the image right
below Bao's load address, so that Bao itself, which follows the 64-byte image
header, is placed at 0x200000, and boot it. U-Boot asks for a device tree,
which Bao does not use, so pass U-Boot's own:

```
unzip 0x20000000 0x1fffc0
bootm 0x1fffc0 - ${fdtcontroladdr}
```

You should see Bao's banner followed by the output of the guests.

## Demos with Linux

The board has a single UART and no network connection to the host, so the
demos that include Linux differ from the other platforms in how the guests
are reached:

* Linux, or the backend Linux in the virtio demo, owns the UART and shows its
  console there. Log in as `root` with password `root` instead of using ssh
  from the host.
* FreeRTOS has no console of its own. In the linux+freertos demo it is only
  visible through the shared memory channel (`/dev/baoipc0`). In the virtio
  demo its output arrives at the VirtIO console of the backend.
* In the virtio demo the two Linux frontends are reached with ssh from the
  backend's console, over the bridge the demo's setup scripts create. The
  scripts also try to add the nonexistent `eth0` to that bridge, which fails
  harmlessly.

The images with Linux are tens of megabytes, which takes several minutes to
download through JTAG.

<!--- instruction#end -->
