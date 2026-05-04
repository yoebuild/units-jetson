machine(
    name = "jetson-orin-nano-devkit",
    arch = "arm64",
    description = "NVIDIA Jetson Orin Nano Developer Kit (P3768+P3767-0005)",
    kernel = kernel(
        unit = "linux-tegra",
        provides = "linux",
        defconfig = "defconfig",
        cmdline = "root=/dev/mmcblk0p1 rw rootwait rootfstype=ext4 console=ttyTCU0,115200 firmware_class.path=/etc/firmware fbcon=map:0 nvme.use_threaded_interrupts=1",
    ),
    packages = ["tegra-bsp", "nvidia-kernel-oot-dtb", "jetson-extlinux"],
    partitions = [
        # Single rootfs partition. NVIDIA's bootrom + UEFI live in QSPI
        # (provisioned via tegraflash), so no separate boot partition is
        # required on the SD card. UEFI reads /boot/extlinux/extlinux.conf
        # from the rootfs.
        partition(label = "rootfs", type = "ext4", size = "4G", root = True),
    ],
)
