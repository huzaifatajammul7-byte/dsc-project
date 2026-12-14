# Decentralized StableCoin (DSC) – Foundry

A complete educational implementation of a **decentralized, overcollateralized, crypto-backed stablecoin** inspired by the classic DSC architecture (Patrick Collins / Cyfrin Updraft style).

> **Educational only.** This system is **not** guaranteed to maintain a $1 peg. It is not production-ready. Real systems require audits, formal verification, robust liquidator networks, governance, and extensive risk management.

## What is a Decentralized Stablecoin?

A decentralized stablecoin aims to hold a stable value (usually $1) without relying on a centralized custodian holding fiat. This implementation is:

- **Exogenous collateral** – backed by external crypto assets (WETH, WBTC)
- **Overcollateralized** – requires more collateral value than DSC debt
- **Algorithmic** – minting and burning are governed by smart contracts + market incentives
- **Oracle-powered** – uses Chainlink-style price feeds for valuation

## How DSC Works

```
User deposits WETH/WBTC  ──▶  DSCEngine
User mints DSC           ◀──  DSCEngine (only if health factor ≥ 1)
Price of collateral falls ──▶  Health factor may drop below 1
Liquidator repays debt   ──▶  Receives collateral + 10% bonus
```

### Core Parameters

| Parameter               | Value      | Meaning                                      |
|-------------------------|------------|----------------------------------------------|
| Liquidation Threshold   | 50         | Effective 200% collateralization requirement |
| Min Health Factor       | 1e18       | Below this → liquidatable                    |
| Liquidation Bonus       | 10%        | Incentive for liquidators                    |
| Oracle Timeout          | 3 hours    | Stale prices freeze the engine               |

### Health Factor

```
healthFactor = (collateralValueInUsd × liquidationThreshold / 100) / dscDebt
```

- `≥ 1e18` → safe  
- `< 1e18` → can be liquidated  

## Project Structure

```
dsc-project/
├── src/
│   ├── DecentralizedStableCoin.sol   # ERC20 DSC token (engine-controlled mint)
│   ├── DSCEngine.sol                 # Core engine (deposit, mint, redeem, liquidate)
│   ├── interfaces/
│   │   └── AggregatorV3Interface.sol
│   └── libraries/
│       └── OracleLib.sol             # Stale price protection
├── test/
│   ├── DSCEngineTest.t.sol
│   └── mocks/
│       ├── MockERC20.sol
│       └── MockV3Aggregator.sol
├── script/
│   ├── DeployDSC.s.sol
│   └── HelperConfig.s.sol
├── foundry.toml
├── remappings.txt
├── .env.example
└── README.md
```

## Setup

```bash
cd dsc-project

forge install OpenZeppelin/openzeppelin-contracts
forge install foundry-rs/forge-std

cp .env.example .env
# set PRIVATE_KEY and RPC URLs
```

## Build & Test

```bash
forge build
forge test
forge test --match-contract DSCEngineTest
forge test --match-test testFuzz
forge test -vvv
```

## Deployment

### Anvil

```bash
anvil

# other terminal
source .env
forge script script/DeployDSC.s.sol --rpc-url http://127.0.0.1:8545 --broadcast -vvvv
```

### Sepolia

```bash
source .env
forge script script/DeployDSC.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  -vvvv
```

> On Sepolia update the placeholder token addresses in `HelperConfig.s.sol` with real WETH/WBTC and confirmed Chainlink feeds.

## Security Features

- Only DSCEngine can mint DSC (ownership transferred at deploy)
- Health-factor checks on mint and redeem
- Cannot liquidate healthy positions
- Stale oracle prices cause reverts (engine freezes intentionally)
- Reentrancy guards + Checks-Effects-Interactions
- Custom errors for gas efficiency
- Multi-collateral support (WETH + WBTC)

## Risks & Depeg Scenarios

| Risk                        | Description                                      |
|-----------------------------|--------------------------------------------------|
| Cascading liquidations      | Forced selling pushes collateral price lower     |
| Oracle failure / lag        | Wrong or stale prices → bad debt or unfair liqs  |
| Insufficient liquidators    | Undercollateralized positions go unresolved      |
| Extreme volatility          | Collateral crashes faster than liquidations      |
| Smart-contract bugs         | Accounting or access-control errors              |
| Liquidity crises            | Hard to exit or arbitrage the peg                |

**This token makes no promise of maintaining a peg.**

## Commands Cheat-Sheet

```bash
forge install OpenZeppelin/openzeppelin-contracts
forge install foundry-rs/forge-std
forge build
forge test
forge test --match-contract DSCEngineTest
forge test --match-test testFuzz
anvil
forge script script/DeployDSC.s.sol --rpc-url http://127.0.0.1:8545 --broadcast
forge script script/DeployDSC.s.sol --rpc-url $SEPOLIA_RPC_URL --broadcast --verify
```

## License

MIT
