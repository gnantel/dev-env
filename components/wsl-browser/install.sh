# Installs wslview, which opens links in the Windows browser. The package is
# no longer maintained, so newer Ubuntu releases may not have it.
# shellcheck shell=bash

if apt-cache show wslu >/dev/null 2>&1; then
  install_packages wslu
else
  warn "wslu is not available on this Ubuntu release: links won't open in Windows"
fi
