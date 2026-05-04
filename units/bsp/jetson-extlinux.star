unit(
    name = "jetson-extlinux",
    version = "1.0.0",
    scope = "machine",
    license = "MIT",
    description = "extlinux.conf for Jetson UEFI boot (loads kernel + DTB from rootfs)",
    deps = ["toolchain-musl"],
    container = "toolchain-musl",
    container_arch = "target",
    tasks = [
        task("build", steps=[
            """
mkdir -p $DESTDIR/boot/extlinux
cat > $DESTDIR/boot/extlinux/extlinux.conf << 'EOF'
TIMEOUT 30
DEFAULT primary

MENU TITLE Yoe Jetson boot

LABEL primary
    MENU LABEL primary kernel
    LINUX /boot/Image
    FDT /boot/devicetree/tegra234-p3768-0000+p3767-0005-nv-super.dtb
    APPEND ${cbootargs} root=/dev/mmcblk0p1 rw rootwait rootfstype=ext4 console=ttyTCU0,115200 firmware_class.path=/etc/firmware fbcon=map:0 nvme.use_threaded_interrupts=1
EOF
""",
        ]),
    ],
)
