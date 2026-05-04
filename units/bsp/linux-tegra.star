unit(
    name = "linux-tegra",
    version = "5.15.185",
    scope = "machine",
    source = "https://github.com/OE4T/linux-jammy-nvidia-tegra.git",
    branch = "oe4t-patches-l4t-r36.4",
    license = "GPL-2.0",
    description = "NVIDIA Jetson Linux kernel (OE4T patched 5.15 for L4T R36.x)",
    deps = ["toolchain-musl"],
    container = "toolchain-musl",
    container_arch = "target",
    tasks = [
        task("build", steps=[
            # NVIDIA's tegra defconfig lives at arch/arm64/configs/defconfig
            "make ARCH=arm64 defconfig",
            "make ARCH=arm64 -j$NPROC Image modules",
            # Generate the headers that out-of-tree builds need
            # (asm-generic wrappers, autoconf.h, etc.).
            "make ARCH=arm64 modules_prepare",

            # Install kernel image. DTBs come from nvidia-kernel-oot-dtb
            # (NVIDIA's out-of-tree DTS source).
            "install -D arch/arm64/boot/Image $DESTDIR/boot/Image",

            # Install modules. DEPMOD=true skips depmod (target runs it).
            "make ARCH=arm64 INSTALL_MOD_PATH=$DESTDIR DEPMOD=true modules_install",
            # Drop broken build/source symlinks pointing into the host build tree.
            "rm -f $DESTDIR/lib/modules/*/build $DESTDIR/lib/modules/*/source",

            # Stage the configured kernel build tree at /usr/src/linux-tegra/
            # so out-of-tree consumers (nvidia-kernel-oot-dtb, future OOT
            # module units) can run `make -C $KERNEL_PATH M=…` against it
            # via the per-unit sysroot. Includes only what kbuild needs:
            # Makefiles, scripts/, include/, arch/arm64/, .config,
            # Module.symvers, and the kernel version markers. Excludes
            # object files and the source proper (~5GB) — kbuild will
            # rebuild what it needs.
            #
            # Note: this lands in the rootfs apk too. On Jetson the
            # NVIDIA runtime libs are multi-GB anyway; treat this as
            # acceptable for now. Splitting into a build-only subpackage
            # is future work.
            """
KSRC=$DESTDIR/usr/src/linux-tegra
mkdir -p $KSRC
cp -a Makefile .config Module.symvers System.map vmlinux $KSRC/ 2>/dev/null || true
cp -a scripts $KSRC/
cp -a include $KSRC/
mkdir -p $KSRC/arch/arm64
cp -a arch/arm64/Makefile arch/arm64/include arch/arm64/boot/dts $KSRC/arch/arm64/ 2>/dev/null || true
# Strip generated object files to keep the staged tree small.
find $KSRC -name '*.o' -delete
find $KSRC -name '*.cmd' -delete
""",
        ]),
    ],
)
