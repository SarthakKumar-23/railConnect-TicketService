# [RailConnect-Service]

**Description:** This is our Railway service smart contract which have `TrainTkt::addTrain()` function to add Train on route which we decided in `TrainTkt::bookTicket()` function and if user or passenger change their mind to cancel their tickets then cancel with `TrainTkt::cancelTicket()` function but not get full refund, we only take 10% of their amount remaining 90 goes to them.

**Features**
- Events for future we decide to make frontend.
- structures
- mappings
- we check some conditions with our custom errors to avoid unauthorize person calls, avoid breaking states and more

**Tools**
- Solidity
- Foundry (forge, anvil)

<hr>

# [Unit Tests: 3 | Fuzz Tests: 3 | Invariant Tests: 7]

**Description:** first we understand our `TrainTkt.sol` behaviour as we expect by running unit tests then we think that our contract states break or safe for this we will run Invariant Tests to avoid misleading behaviour, avoid breaking states and at last we run multiple iterations with fuzz tests for check if multiple passengers book ticket at same time and cancel their ticket at same time even though our contract behave properly.

**forge-GasReport**

1. testAddTrain() (gas: 112210)
2. testOwnerCannotAddDuplicateTrain() (gas: 111054)
3. testUserCanBookTicket() (gas: 543749)
4. testUserCanCancelTicket() (gas: 496456)

![Diagram of RailService Structure](./images/Untitled-2026-05-03-1032.png)

== Return ==
0: contract TrainTkt 0x4a91768aCBD96A7628ad0CA616F22B7462A4FFB7

## Setting up 1 EVM.

==========================

Chain 11155111

Estimated gas price: 0.001000042 gwei

Estimated total gas used for script: 2059371

Estimated amount required: 0.000002059457493582 ETH

==========================

### Test

```shell
$ forge test
```

### Format

```shell
$ forge fmt
```

### Gas Snapshots

```shell
$ forge snapshot
```

### Anvil

```shell
$ anvil
```

### Deploy

```shell
$ forge script script/Counter.s.sol:CounterScript --rpc-url <your_rpc_url> --private-key <your_private_key>
```
