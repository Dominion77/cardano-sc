# Cardano Smart Contracts

A collection of Cardano smart contracts written in Aiken.

Write validators in the `validators` folder, and supporting functions in the `lib` folder using `.ak` as a file extension.

```aiken
validator my_first_validator {
  spend(_datum: Option<Data>, _redeemer: Data, _output_reference: Data, _context: Data) {
    True
  }
}
```

## Contracts Overview

### 1. `always.ak` (Testing and Utility Validators)
This module provides rudimentary validators typically used for testing environments or highly permissive scenarios where other security mechanisms are assumed.
* **`always`**: A permissive validator with two main endpoints:
  * `mint`: Always evaluates to `True`, allowing unrestricted minting of tokens under this policy.
  * `spend`: Evaluates to `True` solely based on the presence of a datum (`Some(_)`), failing only if no datum is provided.
* **`alwaysW`**: A straightforward withdrawal validator (`withdraw`) that always succeeds.
* **`vstingTokens`**: 
  * `mint`: Acts as a minting policy that ensures the newly minted tokens are sent to an output addressed to the script's own `PolicyId`.
  * `spend`: Acts identically to the generic `always` spend endpoint, succeeding if a datum exists.

### 2. `statecommitment.ak` (L2 / Rollup State Management)
This module features the `state_commitment` validator, which is designed to securely anchor an external state (such as an L2 Rollup or an AppChain) onto the Cardano mainnet. It enforces state machine transitions driven by a designated "sequencer".
* **`PublishBatch`**: The primary endpoint to submit a new rollup batch.
  * **Authentication**: Demands the transaction to be signed by the current `sequencer` (verified via `transaction.extra_signatories`).
  * **Continuity Check**: Ensures the new `batch_id` increments exactly by 1 (`next_datum.batch_id == current_datum.batch_id + 1`).
  * **State Linkage**: Guarantees the chain remains unbroken by verifying that the incoming `pre_state_root` perfectly matches the existing `post_state_root`.
  * **Immutability**: Prevents the sequencer from altering its own identity during a batch update.
* **`UpdateSequencer`**: A specialized endpoint for handing over sequencer rights.
  * **Authentication**: Must be signed by the current sequencer.
  * **State Preservation**: Strictly enforces that the new sequencer inherits the exact same state as the current one. All state variables—`batch_id`, `pre_state_root`, `post_state_root`, `start_block`, `end_block`, and `transactions_root`—must remain identical during the transition.

### 3. `a/marketplace.ak` (Fixed-Price Asset Marketplace)
This module implements a decentralized, fixed-price marketplace validator (`market`). It enables users to list assets (like NFTs or custom tokens) for sale in ADA. The state is governed by a `MarketDatum` defining the `seller` and `price`.
* **`MBuy` (Purchase)**: 
  * Permits any user to consume the UTxO and take ownership of the listed asset.
  * Validates the trade by ensuring a payment output is routed directly to the `seller`'s address.
  * Enforces that the payment amount strictly matches the `price` specified in the listing datum (in Lovelace).
* **`MEdit` (Update Listing)**:
  * Allows the seller to modify the asking price.
  * Ensures the transaction is authorized by the `seller`.
  * Verifies that the asset remains locked in the same script address with the exact same value.
  * Ensures the updated `MarketDatum` retains the original seller but applies the newly requested price.
* **`MDelist` (Cancel Listing)**:
  * Enables the seller to completely withdraw their listing.
  * The only requirement is that the transaction includes the `seller`'s signature, allowing them to reclaim their locked assets.

## Building

```sh
aiken build
```

## Configuring

**aiken.toml**
```toml
[config.default]
network_id = 41
```

Or, alternatively, write conditional environment modules under `env`.

## Testing

You can write tests in any module using the `test` keyword. For example:

```aiken
use config

test foo() {
  config.network_id + 1 == 42
}
```

To run all tests, simply do:

```sh
aiken check
```

To run only tests matching the string `foo`, do:

```sh
aiken check -m foo
```

## Documentation

If you're writing a library, you might want to generate an HTML documentation for it.

Use:

```sh
aiken docs
```

## Resources

Find more on the [Aiken's user manual](https://aiken-lang.org).
