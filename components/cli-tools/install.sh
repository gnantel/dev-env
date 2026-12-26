# Installs general command-line tools that need no configuration.
# shellcheck shell=bash

if [ "$PLATFORM" = macos ]; then
  install_packages jq tree wget # macOS comes with the others
else
  install_packages curl jq tree unzip vim wget zip
fi
