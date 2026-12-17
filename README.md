# blockchain-lab

My hands-on Solidity learning lab, built with [Foundry](https://getfoundry.sh/). Every contract and test here is written by hand while studying how the EVM works: storage, gas, data locations and testing.

## Contracts

| Contract | What I practiced |
|---|---|
| `Counter` | `private` state is not secret: tests read the variable directly from its storage slot with `vm.load`. |
| `Layout` / `Layout2` | Storage layout: how state variables are assigned to slots and packed, verified with `forge inspect`. |
| `MiniBank` | ETH deposits with a `mapping`, a custom error, an indexed event, and tests for balances, reverts, events and the invariant *contract balance == sum of deposits*. |

## Run the tests

```shell
git submodule update --init --recursive
forge test
```
