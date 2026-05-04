unit(
    name = "nvidia-kernel-oot-dtb",
    version = "36.5.0",
    scope = "machine",
    source = "https://developer.nvidia.com/downloads/embedded/l4t/r36_release_v5.0/release/public_sources.tbz2",
    license = "GPL-2.0 & MIT & BSD-3-Clause",
    description = "Tegra234 device trees built from NVIDIA's out-of-tree DTS sources (l4t-r36.5)",
    # linux-tegra stages /usr/src/linux-tegra/ into the sysroot for this unit
    # to use as KERNEL_PATH when invoking nvidia-oot's Makefile.
    deps = ["linux-tegra", "toolchain-musl"],
    container = "toolchain-musl",
    container_arch = "target",
    tasks = [
        task("build", steps = [
            # Stage OE4T bucket-1 patches (build-system fixups) into the
            # source dir so the shell step below can apply them. install_file
            # writes on the host and respects $SRCDIR, so the patch files
            # land in srcDir but never end up in the apk (only $DESTDIR is
            # packaged).
            install_file("0001-Reapply-OE-patches-to-main-Makefile.patch",
                         "$SRCDIR/oe4t-patches/root/0001.patch"),
            install_file("0002-Update-conftest-and-makefiles-for-OE-builds.patch",
                         "$SRCDIR/oe4t-patches/nvdisplay/0002.patch"),
            install_file("0003-conftest-add-fshort-wchar-to-compilation-commands.patch",
                         "$SRCDIR/oe4t-patches/nvdisplay/0003.patch"),
            install_file("0005-Kbuild-add-EXTRA_CFLAGS-to-ccflags-y-when-necessary.patch",
                         "$SRCDIR/oe4t-patches/nvdisplay/0005.patch"),
            install_file("0006-Kbuild-Fix-quoting-on-NV_VERSION_STRING.patch",
                         "$SRCDIR/oe4t-patches/nvdisplay/0006.patch"),
            install_file("0007-Kbuild-fix-symlink-commands.patch",
                         "$SRCDIR/oe4t-patches/nvdisplay/0007.patch"),
            install_file("0017-conftest-work-around-stringify-issue-with-__assign_s.patch",
                         "$SRCDIR/oe4t-patches/nvidia-oot/0017.patch"),

            # public_sources.tbz2 contains nested archives; extract the OOT
            # modules tree (assembled by NVIDIA from nvidia-oot, nvdisplay,
            # hwpm, nvgpu, t23x-dts, tegra-dts, kernel-devicetree).
            """
mkdir -p oot
tar -xjf source/kernel_oot_modules_src.tbz2 -C oot --strip-components=0
""",

            # Apply OE4T bucket-1 patches at their respective patchdir. These
            # adapt nvidia-oot's Makefile/conftest harness for OE-style
            # external builds; the same harness drives `make dtbs`, so we
            # need the build-system fixups even for DTB-only output.
            """
patch -d oot          -p1 < oe4t-patches/root/0001.patch
for p in oe4t-patches/nvdisplay/*.patch; do
    patch -d oot/nvdisplay -p1 < "$p"
done
patch -d oot/nvidia-oot -p1 < oe4t-patches/nvidia-oot/0017.patch
""",

            # Build DTBs. KERNEL_PATH points at the configured kernel build
            # tree staged by linux-tegra into the read-only sysroot. nvidia-oot
            # invokes the kernel's Makefile, which writes generated headers
            # into KERNEL_PATH — so we copy the staged tree into a writable
            # location first.
            """
KSRC=/build/src/kernel-build
cp -a /build/sysroot/usr/src/linux-tegra "$KSRC"
make -C oot/nvidia-oot \\
     KERNEL_PATH="$KSRC" \\
     IGNORE_PREEMPT_RT_PRESENCE=1 \\
     ARCH=arm64 \\
     -j$NPROC dtbs
""",

            # Install the Orin Nano devkit DTB. Path matches meta-tegra's
            # /boot/devicetree/ convention so jetson-extlinux can find it.
            """
install -d $DESTDIR/boot/devicetree
install -m 0644 \\
    oot/kernel-devicetree/generic-dts/dtbs/tegra234-p3768-0000+p3767-0005-nv-super.dtb \\
    $DESTDIR/boot/devicetree/
""",
        ]),
    ],
)
