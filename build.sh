#!/bin/sh
# Build the heverOS ISO.
# Run on Debian/Ubuntu (VM, WSL2 or CI container).
set -e
cd "$(dirname "$0")"

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
    SUDO="sudo"
fi

# Checkouts made on Windows may lack the executable bit.
chmod +x auto/config config/hooks/live/*.hook.chroot 2>/dev/null || true
chmod 0755 packages/*/DEBIAN/postinst 2>/dev/null || true
find packages -type f \( -path '*/usr/bin/*' -o -path '*/usr/libexec/*' \) -exec chmod 0755 {} + 2>/dev/null || true

# Stage the local branding package for the chroot.
rm -rf config/packages.chroot
mkdir -p config/packages.chroot
if [ -d packages/heveros-branding/DEBIAN ]; then
    dpkg-deb --root-owner-group --build packages/heveros-branding \
        config/packages.chroot/heveros-branding_0.2.0_all.deb
fi

$SUDO lb clean --all >/dev/null 2>&1 || true
lb config
lb build

ISO="$(ls -1 live-image-*.hybrid.iso 2>/dev/null | head -n1 || true)"
if [ -n "$ISO" ]; then
    echo "ISO ready: $ISO"
else
    echo "ISO not found - check the build log above." >&2
    exit 1
fi
