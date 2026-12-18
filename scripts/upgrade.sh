#!/bin/bash
# Full upgrade (may add/remove packages). Run manually and review what it does.
set -euo pipefail
sudo apt-get update
sudo apt-get dist-upgrade
