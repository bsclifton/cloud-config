#!/bin/bash
# The test itself. Runs inside a throwaway Ubuntu 24.04 container (see
# test/run.sh) as a regular sudo user, like a fresh droplet.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

banner() { printf '\n\033[1;35m######## %s ########\033[0m\n' "$*"; }

# There's no DNS pointing here, so certificates can't actually be requested.
export SKIP_CERTS=1

# A real droplet generates SSH host keys on first boot; a container may have none.
sudo ssh-keygen -A

banner "Phase 1: fresh install, no certificates yet"
./install.sh
# With no certs, only the catch-all and HTTP-only sites may be enabled, and nginx must still be valid.
sudo nginx -t
enabled=$(ls /etc/nginx/sites-enabled | sort | xargs)
if [[ "$enabled" != "default w126.net" ]]; then
  echo "Expected only 'default w126.net' enabled without certs, got: $enabled"; exit 1
fi

banner "Phase 2: certificates present; re-run install (idempotency)"
./test/fake-certs.sh
./install.sh

banner "Verify"
./test/verify.sh
