#!/usr/bin/env bash
# Build mojo-ini into a local file:// channel and smoke-test a clean consumer.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHANNEL="${ROOT}/.tmp-forge-channel"
PROJECT="${ROOT}/.tmp-consumer"

rm -rf "${CHANNEL}" "${PROJECT}"
mkdir -p "${CHANNEL}" "${PROJECT}"

echo "==> Publishing mojo-ini to file://${CHANNEL}"
(
  cd "${ROOT}"
  pixi publish --target-channel "file://${CHANNEL}"
)

cat > "${PROJECT}/pixi.toml" <<TOML
[workspace]
name = "mojo-ini-consumer"
channels = [
  "file://${CHANNEL}",
  "https://conda.modular.com/max",
  "conda-forge",
]
platforms = ["osx-arm64", "linux-64", "linux-aarch64"]

[dependencies]
mojo-ini = "*"
mojo = ">=1.3.0,<1.4.0"
TOML

cat > "${PROJECT}/main.mojo" <<'MOJO'
from ini import parse, to_ini


def main() raises:
    var data = parse("[app]\nname = mojo-ini\nversion = 0.10.0\n")
    print(data["app"]["name"])
    print(data["app"]["version"])
    print(to_ini(data))
MOJO

echo "==> Installing consumer and running smoke import"
(
  cd "${PROJECT}"
  pixi install
  pixi run mojo run main.mojo
)

echo "==> Local publish + consumer smoke test OK"
