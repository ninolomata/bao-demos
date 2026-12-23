ARCH:=riscv64

# Bao is downloaded through JTAG as a gzip-compressed U-Boot image, to keep the
# download short. The U-Boot image itself is uncompressed and U-Boot unpacks it
# so that Bao lands directly on its load address, 0x200000, the base of its
# memory region: U-Boot does not copy or decompress an image larger than 64 MiB
# (CONFIG_SYS_BOOTM_LEN), which the demos with several Linux guests exceed.
bao_load_addr:=0x200000
bao_uimage:=$(wrkdir_demo_imgs)/bao.uImage.gz

$(bao_uimage): $(bao_image)
	mkimage -A riscv -O linux -T kernel -C none\
		-a $(bao_load_addr) -e $(bao_load_addr)\
		-n "Bao Hypervisor" -d $< $(wrkdir_demo_imgs)/bao.uImage
	gzip -c $(wrkdir_demo_imgs)/bao.uImage > $@

# The board has a single UART and no usable network connection, so Linux
# takes the UART as its console in the demos that include it. FreeRTOS, which
# shares those demos, is then built without a console.
ifneq ($(filter linux+freertos virtio,$(DEMO)),)
export NO_CONSOLE:=y
endif

instructions:=$(bao_demos)/platforms/$(PLATFORM)/README.md

platform: $(bao_uimage)
	$(call print-instructions, $(instructions), 1, false)
	$(call print-instructions, $(instructions), 2, false)
	$(call print-instructions, $(instructions), 3, true)
