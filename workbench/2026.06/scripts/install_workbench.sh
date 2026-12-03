#!/bin/bash
set -euo pipefail

# Output delimiter
d="===="

# Update apt repositories
apt-get update -yq

echo "$d Fetching Posit Workbench 2026.06.0+242.pro13 $d"
# For non-development versions, download the deb package using apt-get
# The package was renamed rstudio-server -> posit-workbench (rstudio-server is now
# a virtual package that cannot be downloaded), so fall back for older releases.
apt-get download "posit-workbench=2026.06.0+242.pro13" || apt-get download "rstudio-server=2026.06.0+242.pro13"
deb_file="$(compgen -G "$(pwd)/posit-workbench_*.deb" || compgen -G "$(pwd)/rstudio-server_*.deb")"

# Name of the installed package (posit-workbench, or rstudio-server for older debs)
package_name="$(dpkg-deb -f "$deb_file" Package)"
postinst="/var/lib/dpkg/info/${package_name}.postinst"

# Install dependencies. `apt-get satisfy` takes the Depends field verbatim, so
# alternatives (e.g. `libcurl4t64 | libcurl4`) and version constraints resolve
# correctly on every distro release.
apt-get satisfy -yq "$(dpkg-deb -f "$deb_file" Depends)"

# Patch the installer to not activate the service
echo "$d Patching ${deb_file} $d"
dpkg --unpack "${deb_file}"
sed -i 's/^rstudio-server force-suspend-all/# rstudio-server force-suspend-all/' "${postinst}"
sed -i 's/systemctl enable rstudio-server.service/# systemctl enable rstudio-server.service/g' "${postinst}"
sed -i 's/systemctl enable rstudio-launcher.service/# systemctl enable rstudio-launcher.service/g' "${postinst}"
awk '/if test "\$RSTUDIO_INSTALL_NO_LICENSE_INITIALIZATION" != "1"/ { skip=1 }
    skip { if (/fi/) { skip=0 } next }
    { print }
' "${postinst}" > "${postinst}.tmp" && mv "${postinst}.tmp" "${postinst}"

# Install Workbench
echo "$d Install Posit Workbench 2026.06.0+242.pro13 $d"
dpkg --configure "${package_name}"
apt-get install -yf
rm -f "${deb_file}"

# Clean up
apt-get clean -yqq && \
rm -rf /var/lib/apt/lists/*
