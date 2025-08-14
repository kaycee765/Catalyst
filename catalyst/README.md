# Catalyst

A chemistry-inspired decentralized exchange protocol built on Stacks blockchain.

## Overview

Catalyst is an innovative AMM (Automated Market Maker) protocol that reimagines DeFi through the lens of molecular chemistry. Users become "chemists" who can synthesize liquidity tokens (catalyst particles) and perform molecular exchanges between different compounds (tokens).

## Key Features

### 🧪 **Molecular Exchange System**
- **Alpha Compounds**: STX tokens in the ecosystem
- **Beta Compounds**: Custom SIP-010 tokens
- **Catalyst Particles**: Liquidity provider tokens representing pool ownership

### ⚗️ **Laboratory Operations**

#### Reactor Initialization
- Set up liquidity pools with initial concentrations of both compounds
- Requires equal catalyst particle generation from both alpha and beta compounds

#### Catalyst Synthesis (Add Liquidity)
- Deposit both alpha and beta compounds to mint new catalyst particles
- Earn proportional ownership of the molecular reservoir

#### Catalyst Decomposition (Remove Liquidity)
- Burn catalyst particles to withdraw proportional amounts of both compounds
- Maintain chemical equilibrium in the reservoir

#### Molecular Reactions (Swapping)
- **Alpha → Beta**: Convert STX to custom tokens
- **Beta → Alpha**: Convert custom tokens to STX
- 0.3% activation energy (trading fee) applied to all reactions

## Protocol Mechanics

### Reaction Kinetics Formula
The protocol uses a constant product formula with a 0.3% fee:
```
Product Yield = (Reactant × 0.997 × Product Reserve) / (Reactant Reserve × 1000 + Reactant × 0.997)
```

### Slippage Protection
- Minimum yield parameters prevent unfavorable reactions
- Users can specify minimum acceptable output amounts

### Reaction History
Complete transaction logging with:
- Chemist (user) address
- Reactant and product amounts
- Timestamp and reaction ID

## Technical Architecture

### Smart Contract Features
- **SIP-010 Token Standard**: Full compatibility with Stacks token ecosystem
- **Principal-based Access Control**: Secure laboratory operations
- **Comprehensive Error Handling**: Chemistry-themed error messages
- **Read-only Analysis Functions**: Real-time reservoir monitoring

### Safety Mechanisms
- Reactor operational status checks
- Compound interface validation
- Concentration and yield validations
- Catalyst balance verification

## Getting Started

### Prerequisites
- Stacks wallet (Hiro, Xverse, etc.)
- STX tokens for transactions
- Compatible SIP-010 tokens for beta compounds

### Basic Workflow

1. **Initialize Reactor**
   ```clarity
   (initialize-reactor .your-token initial-stx-amount initial-token-amount)
   ```

2. **Add Liquidity**
   ```clarity
   (synthesize-catalyst .your-token stx-amount token-amount min-catalyst-yield)
   ```

3. **Swap Tokens**
   ```clarity
   (react-alpha-to-beta .your-token stx-amount min-token-output)
   (react-beta-to-alpha .your-token token-amount min-stx-output)
   ```

4. **Remove Liquidity**
   ```clarity
   (decompose-catalyst .your-token catalyst-amount min-stx-output min-token-output)
   ```

## Analysis Functions

Monitor your laboratory in real-time:

```clarity
(analyze-reservoir-concentrations)          ; Check pool balances
(analyze-catalyst-particles .researcher)    ; Check LP tokens
(analyze-reactor-status)                    ; Check if pool is active
(calculate-reaction-yield amount res1 res2) ; Preview swap output
```

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| 1100 | Access Restricted | Unauthorized operation |
| 1101 | Reagent Depleted | Insufficient balance |
| 1102 | Concentration Invalid | Invalid input amount |
| 1103 | Reaction Yield Low | Output below minimum |
| 1104 | Compound Mismatch | Wrong token interface |
| 1105 | Synthesis Failed | Generic operation failure |
| 1106 | Reactor Active | Pool already initialized |
| 1107 | Reactor Offline | Pool not operational |

## Security Considerations

- Only the lab director (deployer) can initialize reactors
- All token transfers use the `as-contract` pattern for security
- Comprehensive input validation on all public functions
- Slippage protection on all exchange operations

## License

This project is open source and available under the MIT License.

## Contributing

We welcome contributions from the DeFi chemistry community! Please see our contributing guidelines for more information.
