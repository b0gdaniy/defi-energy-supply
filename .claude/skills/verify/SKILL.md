---
name: verify
description: Prove that a change to defi-energy-supply contracts works end to end. Use after any edit here, before saying the work is done.
---

# Verify defi-energy-supply

1. Run `bash scripts/check.sh`. It covers the Foundry tests in `foundry/test` and the Hardhat tests in `test/`. It does not cover `dashboard/`, `cre/`, the Python tools or a live network. Exit 75 prints the command that fixes the setup (first `yarn install`).
2. The check runs from `cache_forge/check/`, so that neither tool loads `.env`. Run single tests the same way: `cd cache_forge/check && forge test --offline --match-test <name> -vvv`.
3. Exercise the part you changed with its test file, for example `Escrow` with `test/Escrow.test.ts` and `foundry/test/DesArc.t.sol`.
4. For a changed guard, run the test that expects its revert.
5. Report the commands and their output. A red check is reported as red, with the reason.

Do not: read any `.env` file, deploy, broadcast, verify on an explorer, or run the `deploy:*`, `verify:*` or `demo:*` scripts.
