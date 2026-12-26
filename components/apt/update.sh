# Updates everything installed with apt.
# shellcheck shell=bash

sudo apt-get update -qq
sudo apt-get upgrade --with-new-pkgs -y -qq
ok "apt packages updated"
