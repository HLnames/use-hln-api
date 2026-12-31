# Onchain minting (HyperEVM)

**Keep in sync with upstream:** Contract addresses, chain parameters, and client examples are maintained in [`hln_api_minting`](https://github.com/HLnames/hln_api_minting). If that repo or the official Hyperliquid HyperEVM docs change, update this file and re-run `scripts/sync-codex-skill.sh`.

This reference covers the step **after** a successful `POST /sign_mintpass/:label`. The HL Names HTTP API does not broadcast mint transactions.

## Environment table

| | Production | Testnet |
| --- | --- | --- |
| HL Names API base | `https://api.hlnames.xyz/` | `https://api.testnet.hlnames.xyz/` |
| HyperEVM chain ID | `999` | `998` |
| Minter contract | `0xb1d8b142c6B8C1738D0F522164D618218d53aB00` | `0x39114061C1Fbd0d3E73CEd5eABf602D5d8813967` |

Chain IDs follow HyperEVM / viem conventions; confirm in [Hyperliquid HyperEVM docs](https://hyperliquid.gitbook.io/hyperliquid-docs/for-developers/hyperevm) if your stack disagrees.

Use your own RPC or the wallet’s default transport; this skill does not endorse a specific public RPC provider.

## Label and API preflight

- **Path parameter:** label **without** the `.hl` suffix (same as `sign_mintpass`).
- **Normalization:** For minting, upstream requires an **ENS-normal** label (typically 1–30 characters). In TypeScript, use `normalize` from `viem/ens` before calling the API, as in `hln_api_minting`—do not only strip `.hl` if the raw string is not valid ENS input.
- **Timing:** Call `POST /sign_mintpass/:label` only when the wallet is ready to build and send the transaction **immediately**. The returned `sig` is short-lived (on the order of **one minute** from the response `timestamp`); stale passes should revert onchain—request a **fresh** mint-pass, never treat it as a long-lived secret.

## Mint-pass response → contract call

A typical JSON shape from the API (field names per Swagger / examples):

- `label`, `sig`, `timestamp`, `token`, `amountRequired` (string or numeric; preserve precision for native amount)

### Function: `mintWithNative` (native HYPE)

When `token` indicates native payment, call the **minter** contract for the matching network:

```solidity
function mintWithNative(
    string calldata label,
    uint256 durationInYears,
    bytes calldata sig,
    uint256 timestamp,
    bytes32 referral
) external payable;
```

Argument mapping:

| Argument | Source |
| --- | --- |
| `label` | From API response `label` (normalized). |
| `durationInYears` | Chosen by the client (upstream examples default **1** year). |
| `sig` | From API response `sig`. |
| `timestamp` | From API response `timestamp`. |
| `referral` | `bytes32`: namehash of the referrer’s `.hl` name for affiliate attribution; use **32 zero bytes** (`0x000…000`) for no referrer. |

### `msg.value` and `amountRequired`

The published minting README states **`msg.value` must equal `amountRequired`** from the API for native mints.

The maintained **`getSignedArgs+Mint.ts`** example may add a small **slippage buffer** on top of `amountRequired` for HYPE/USD oracle volatility; follow whichever behavior your product aligns with (`hln_api_minting` README vs current example code).

### Non-native `token`

If the API ever returns a non-native `token` mode, do not guess the ABI path here—use the latest `hln_api_minting` repo and API docs.

## Referrals (optional)

- **With referral:** set `referral` to the **namehash** of the referrer’s HL name (same concept as `GET /utils/namehash/:domain` for `referrer.hl`).
- **Without referral:** pass zero `bytes32`.

Referral economics and discount behavior are described in the `hln_api_minting` README.

## Failure and safety

- **Expired or reused pass:** Request a new `sign_mintpass` and submit promptly.
- **Wrong network or contract:** Transaction fails or sends funds to the wrong environment—match API base (prod vs testnet) to chain ID and minter address.
- **Label already registered:** May surface as API error before mint or as onchain revert; use `GET /utils/registered/:nameHashOrId` after hashing if you need a read-only check first.
- **Who pays:** By default the **user’s connected wallet** pays `msg.value` and gas. A sponsored relayer is a separate architecture; do not assume the API or skill submits transactions.
- **Secrets and logs:** Do not log full `X-API-Key`, full mint-pass payloads, or private keys. When showing examples, redact or truncate `sig` and keys.

## Confirming success

After broadcast, confirm with the wallet receipt and a block explorer for the correct HyperEVM network. Follow-up read-only checks can use `GET /utils/registered/:nameHashOrId` or `GET /records/full_record/:nameHashOrId`.

## Code and demo pointers

- Examples: [`example/getSignedArgs+Mint.ts`](https://github.com/HLnames/hln_api_minting/blob/master/example/getSignedArgs%2BMint.ts), [`example/getSignedArgs+Mint.py`](https://github.com/HLnames/hln_api_minting/blob/master/example/getSignedArgs%2BMint.py)
- ABI: `hln_api_minting` repo (e.g. `abi/minterAbi`)
- Demo dApp: https://demo.hlnames.xyz
