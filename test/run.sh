#!/bin/bash
# Run the install test in a fresh Ubuntu 24.04 container. Needs docker or podman
# and network access (apt, GitHub, nodejs.org). Takes ~10 minutes (compiles Ruby).
#
#   ./test/run.sh            build the image and run the test
#   ./test/run.sh --shell    ...then drop into a shell in the container afterwards
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

engine=$(command -v docker || command -v podman || true)
[[ -n "$engine" ]] || { echo "docker or podman is required" >&2; exit 1; }

"$engine" build -t cloud-config-test -f test/Dockerfile .
if [[ "${1:-}" == --shell ]]; then
  "$engine" run --rm -it cloud-config-test bash -c './test/in-container.sh; exec bash'
else
  "$engine" run --rm cloud-config-test
fi
