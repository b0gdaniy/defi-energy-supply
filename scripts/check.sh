#!/bin/bash
# One command that says whether this project works. Exit 0 green, 1 red, 75 cannot run here.
#   scripts/check.sh          forge build and tests (Arc), Hardhat tests
#   scripts/check.sh --full   the same with a forced rebuild and contract sizes
# Both tools run from cache_forge/check/, a folder without .env: forge and hardhat.config.ts
# would otherwise load the private keys in the project's .env.
cd "$(dirname "$0")/.." || exit 1
root="$PWD"
export FOUNDRY_FFI=false
cannot() { echo "CANNOT RUN: $1"; echo "fix: $2"; exit 75; }
command -v forge >/dev/null || cannot "forge is not on PATH" "foundryup"
command -v node >/dev/null || cannot "node is not on PATH" "brew install node"
[ -d node_modules/solady ] && [ -d node_modules/@openzeppelin ] && [ -x node_modules/.bin/hardhat ] ||
  cannot "node_modules is missing or incomplete" "cd '$root' && yarn install --frozen-lockfile"
[ -d lib/forge-std/src ] || cannot "lib/forge-std is empty" "git submodule update --init"
ls "$HOME"/Library/Caches/hardhat-nodejs/compilers* "$HOME"/.cache/hardhat-nodejs/compilers* 2>/dev/null | grep -q . ||
  cannot "Hardhat has no solc compiler yet (first download needs network)" "cd '$root' && mkdir -p cache_forge/check && cd cache_forge/check && ../../node_modules/.bin/hardhat compile"

mkdir -p cache_forge/check || exit 1
for f in foundry.toml contracts foundry lib node_modules; do
  [ -e "cache_forge/check/$f" ] || ln -s "../../$f" "cache_forge/check/$f"
done
cd cache_forge/check || exit 1

failed=()
step() {  # step <name> <command...>
  local name="$1" out; shift
  if out="$("$@" 2>&1)"; then echo "ok   $name"; else echo "FAIL $name"; echo "$out" | tail -30; failed+=("$name"); fi
}

force=""
if [ "${1:-}" = "--full" ]; then
  force="--force"
  step sizes forge build --offline --force --sizes --skip test --skip script
fi
step forge-tests   forge test --offline $force
step hardhat-tests "$root/node_modules/.bin/hardhat" test

if [ ${#failed[@]} -gt 0 ]; then echo "CHECK FAILED: ${failed[*]}"; exit 1; fi
echo "CHECK OK"
