# 14 — Low-Level Call (`call()`)

## Assignment kya hai?

Contract A, contract B ke function ko low-level `call()` se bulaye. Success
flag check karo, returned data parho, aur B ki storage dekh kar confirm karo
ke update kahan hua.

## Kahani simple si hai

Samjho ContractA, ContractB ko **phone call** kar raha hai.

- **Normal call** aisi hai jaise tum khud ja kar kaam karwao — kaam na ho to
  poora din barbaad, matlab poori transaction revert.
- **Low-level call** phone wali hai — call connect na ho ya dusri taraf se
  mana ho jaye to tumhein sirf itna pata chalta hai ke "call kamyab nahi hui"
  (success flag = false), lekin tum khud gir nahi parte. Aagay kya karna hai,
  ye faisla tumhara apna hota hai.
- Dusri taraf jo jawab deta hai, wo **returned data** hai — bytes ki surat
  mein aata hai, `abi.decode` karke parhna parta hai.

Aur ek ahem farq assignment 15 (delegatecall) se: low-level `call()` mein code
**B ka** chalta hai aur storage bhi **B ki** badalti hai, aur B ko
`msg.sender` ContractA nazar aata hai. Delegatecall mein code B ka lekin
storage A ki badalti thi.

## Folder mein kya hai?

```
14-low-level-call/
├── foundry.toml
├── src/
│   ├── ContractB.sol   # value, lastCaller, setValue(), alwaysRevert()
│   └── ContractA.sol   # callSetValue(), callRevertingFunction()
├── script/
│   └── DeployLowLevelCall.s.sol   # B deploy, A deploy, A se setValue(42)
└── test/
    └── LowLevelCall.t.sol
```

- `ContractA.callSetValue(42)` — `address(B).call(abi.encodeWithSignature("setValue(uint256)", 42))`
  chalata hai, success flag check karta hai, returned data decode karke
  `(success, returnedValue)` wapas deta hai, event emit karta hai.
- `ContractA.callRevertingFunction()` — B ke hamesha-revert walay function ko
  bulata hai. Success **false** aata hai lekin A khud revert **nahi** hota.

Koi external dependency nahi hai, `forge install` ki zaroorat nahi.

## Step 1 — Build aur test

```bash
forge build
forge test -vv
```

Expected: **3 tests pass**:

1. Low-level call kamyab — success true, returned data 42, B ki value 42,
   B ka lastCaller ContractA
2. Failing call — success false, A revert nahi hua, B ki purani value qaim
3. Dusri call B ki storage dobara update karti hai (42 se 7)

## Step 2 — Anvil par local deploy (practice)

Ek terminal mein `anvil`, dusre mein is folder se:

```bash
forge script script/DeployLowLevelCall.s.sol --rpc-url http://127.0.0.1:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --broadcast
```

Script B aur A deploy karke A se `setValue(42)` bhi bula deti hai. Fresh Anvil
par addresses: B = `0x5FbDB2315678afecb367f032d93F642f64180aa3`,
A = `0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512`. B ki storage check karo:

```bash
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "value()(uint256)" --rpc-url http://127.0.0.1:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "lastCaller()(address)" --rpc-url http://127.0.0.1:8545
```

Expected: value `42`, lastCaller ContractA ka address.

## Step 3 — Sepolia par deploy

Root `Solidity-Projects` ki `.env` istemal hogi. Is folder se:

```bash
source ../.env
forge script script/DeployLowLevelCall.s.sol --rpc-url "$SEPOLIA_RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
```

Output mein B aur A dono ke addresses aur hashes aayenge (deploy B, deploy A,
aur setValue(42) wali call). Phir B ki storage check karo, `<B_ADDRESS>` ki
jagah apna wala address dalna:

```bash
cast call <B_ADDRESS> "value()(uint256)" --rpc-url "$SEPOLIA_RPC_URL"
cast call <B_ADDRESS> "lastCaller()(address)" --rpc-url "$SEPOLIA_RPC_URL"
```

Expected: value `42`, lastCaller ContractA ka address — matlab update B ki
storage mein hua aur bulane wala A tha. Addresses aur hashes mujhe bhej dena.

## Checklist

- [x] A, B ko low-level `call()` se bulata hai
- [x] Success flag check hota hai (true bhi, false bhi)
- [x] Returned data `abi.decode` se parha jata hai
- [x] B ki storage inspect hoti hai (value + lastCaller)
- [ ] Sepolia deploy (tumhara step, upar commands hain)
