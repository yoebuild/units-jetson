unit(
    name = "tegra-bsp",
    version = "36.5.0",
    source = "https://developer.nvidia.com/downloads/embedded/l4t/r36_release_v5.0/release/Jetson_Linux_R36.5.0_aarch64.tbz2",
    license = "NVIDIA-Tegra-Linux",
    description = "NVIDIA L4T BSP runtime firmware and tegraflash bootloader binaries for Tegra234 (Orin)",
    deps = ["toolchain-musl"],
    container = "toolchain-musl",
    container_arch = "target",
    tasks = [
        task("build", steps = [
            # The yoe source extractor strips the leading "Linux_for_Tegra/"
            # component, so paths below are relative to that directory.

            # Runtime firmware loaded by the kernel and Tegra subsystems.
            # Installed under /usr/lib/firmware so kernel firmware loader and
            # Tegra-specific paths (/etc/firmware) can find them.
            "mkdir -p $DESTDIR/usr/lib/firmware",
            "cp -r nv_tegra/nv-firmwares/* $DESTDIR/usr/lib/firmware/ 2>/dev/null || true",
            "cp -r bootloader/*.bin $DESTDIR/usr/lib/firmware/ 2>/dev/null || true",
            # /etc/firmware is a Tegra convention used by tegra234.inc
            # (firmware_class.path=/etc/firmware on the kernel cmdline).
            "mkdir -p $DESTDIR/etc",
            "ln -sf /usr/lib/firmware $DESTDIR/etc/firmware",

            # Boot binaries staged for tegraflash / QSPI provisioning. These
            # are NOT installed into the rootfs at runtime; they live under
            # /usr/share/tegraflash so an external flashing tool can pick
            # them up. Boot itself relies on these being already present in
            # the board's QSPI (factory or previously flashed).
            #
            # DTBs are NOT taken from this BSP tarball — they come from
            # nvidia-kernel-oot-dtb, built from NVIDIA's public DTS sources
            # so users can customize the device tree.
            "mkdir -p $DESTDIR/usr/share/tegraflash",
            "cp -r bootloader/* $DESTDIR/usr/share/tegraflash/ 2>/dev/null || true",
        ]),
    ],
)
