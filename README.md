# StableCoin (DSC) — Decentralized Algorithmic Stablecoin

A decentralized, exogenously collateralized stablecoin pegged 1:1 to the US Dollar. Built with Solidity and Foundry, inspired by MakerDAO's DAI — but without governance and no fees.

---

## Overview

| Property | Value |
|---|---|
| Peg | 1 DSC = $1.00 USD |
| Collateral Type | Exogenous (wETH, wBTC) |
| Stability Mechanism | Algorithmic (Chainlink Oracles) |
| Governance | None |
| Fees | None |

The system is designed to always be **overcollateralized**. At no point should the total value of all collateral be less than or equal to the total value of all minted DSC.

---

## Invariants / Properties

1. The total supply of DSC must always be less than the total value of collateral deposited.
2. Getter/view functions must never revert (CEI pattern enforced).
3. A user's collateral value must always exceed their DSC minted by the minimum health factor threshold.
4. If a user's health factor drops below `1e18`, they can be liquidated.
5. Liquidators receive a 10% bonus on seized collateral.

---

## Contracts

| Contract | Description |
|---|---|
| `DSCEngine.sol` | Core logic — minting, burning, liquidation, health factor |
| `DecentralizedStableCoin.sol` | ERC20 token with burn/mint controlled by DSCEngine |
| `OracleLib.sol` | Chainlink oracle wrapper with staleness check |

---

## Deployment Addresses

> Update these after deploying to testnet/mainnet.

### Sepolia Testnet

| Contract | Address |
|---|---|
| `DecentralizedStableCoin` | `0x...` |
| `DSCEngine` | `0x...` |
| wETH (Collateral) | `0xdd13E55209Fd76AfE204dBda4007C227904f0a81` |
| wBTC (Collateral) | `0x8f3Cf7ad23Cd3CaDbD9735AFf958023239c6A063` |
| ETH/USD Price Feed | `0x694AA1769357215DE4FAC081bf1f309aDC325306` |
| BTC/USD Price Feed | `0x1b44F3514812d835EB1BDB0acB33d3fA3351Ee43` |

### Mainnet

| Contract | Address |
|---|---|
| `DecentralizedStableCoin` | `0x...` |
| `DSCEngine` | `0x...` |

---

## Getting Started

### Requirements

- [Git](https://git-scm.com/)
- [Foundry](https://getfoundry.sh/) — `curl -L https://foundry.paradigm.xyz | bash`

### Install

```shell
git clone https://github.com/RabinAlam/StableCoin
cd StableCoin
forge install
```

---

## Usage

### Build

```shell
forge build
```

### Test

```shell
forge test
```

Run with verbosity for detailed output:

```shell
forge test -vvvv
```

### Coverage

```shell
forge coverage
```

### Fuzz / Invariant Tests

```shell
forge test --match-path test/fuzz/**
```

### Format

```shell
forge fmt
```

### Gas Snapshots

```shell
forge snapshot
```

### Local Node (Anvil)

```shell
anvil
```

### Deploy

```shell
forge script script/DeployDSC.s.sol:DeployDSC \
  --rpc-url <your_rpc_url> \
  --private-key <your_private_key> \
  --broadcast
```

### Cast (Interact)

```shell
cast call <DSCEngine_address> "getHealthFactor(address)" <user_address>
```

---

## Testing Strategy

| Layer | Tool | Description |
|---|---|---|
| Unit Tests | Forge | Individual function behavior |
| Integration Tests | Forge | Full user flows (deposit → mint → burn) |
| Fuzz Tests | Forge | Random input edge cases |
| Invariant Tests | Forge + Handler | Stateful property testing via `Handler.t.sol` |

---

## Security

- Chainlink oracle staleness check implemented via `OracleLib.sol` (1 hour timeout)
- Reentrancy protected with CEI pattern throughout `DSCEngine`
- Health factor checked before and after every state-changing operation
- Audited using [Slither](https://github.com/crytic/slither) static analysis

---

## Documentation

- [Foundry Book](https://book.getfoundry.sh/)
- [Chainlink Price Feeds](https://docs.chain.link/data-feeds)
- [OpenZeppelin ERC20](https://docs.openzeppelin.com/contracts/4.x/erc20)

---

## License

MIT — see [LICENSE](./LICENSE)
