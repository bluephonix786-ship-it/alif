#!/usr/bin/env bash
# Publishes the source of all five contracts. Usage:
#   bash verify.sh TOKEN_ADDRESS              on Sourcify, no key needed
#   bash verify.sh TOKEN_ADDRESS --bscscan    on BscScan, needs a free Etherscan API key
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
NODE=${NODE:-https://bsc-testnet-rpc.publicnode.com}
T=${1:?Give the token address}
get() { cast call "$1" "$2" --rpc-url "$NODE" | awk '{print $1}'; }
MINING=$(get "$T" "mining()(address)"); SOLVER=$(get "$T" "solverRewards()(address)")
PROJECT=$(get "$T" "projectVault()(address)"); FOUNDERV=$(get "$T" "founderVault()(address)")
SAFE=$(get "$SOLVER" "safe()(address)"); FOUNDER=$(get "$FOUNDERV" "owner()(address)")
START=$(get "$MINING" "miningStart()(uint64)")
CREATED=$(( $(get "$PROJECT" "start()(uint256)") - 90 * 86400 ))
SIZE="($(get "$MINING" "worlds()(uint8)"),$(get "$MINING" "props()(uint8)"),$(get "$MINING" "clauses()(uint16)"),$(get "$MINING" "parities()(uint16)"))"
FIRST_TARGET=6901746346790563787434755862277025452451108972170386555162524223799296 # 2^232, as in script/Deploy.s.sol
A_MINING=$(cast abi-encode "c(uint64,(uint8,uint8,uint16,uint16),uint256)" "$START" "$SIZE" "$FIRST_TARGET")
A_SOLVER=$(cast abi-encode "c(address)" "$SAFE")
A_PROJECT=$(cast abi-encode "c(address,uint64)" "$SAFE" "$CREATED")
A_FOUNDER=$(cast abi-encode "c(address,uint64)" "$FOUNDER" "$CREATED")
A_TOKEN=$(cast abi-encode "c(address,address,uint64,(uint8,uint8,uint16,uint16),uint256)" "$SAFE" "$FOUNDER" "$START" "$SIZE" "$FIRST_TARGET")
if [ "${2:-}" = --show ]; then printf '%s %s\n' "$MINING" "$A_MINING" "$SOLVER" "$A_SOLVER" "$PROJECT" "$A_PROJECT" "$FOUNDERV" "$A_FOUNDER" "$T" "$A_TOKEN"; exit; fi
VERIFIER=sourcify
if [ "${2:-}" = --bscscan ]; then
  read -rsp "Etherscan API key: " ETHERSCAN_API_KEY; echo
  export ETHERSCAN_API_KEY; VERIFIER=etherscan
fi
FAILED=
v() { forge verify-contract "$1" "$2" --chain 97 --rpc-url "$NODE" --verifier "$VERIFIER" --constructor-args "$3" --watch || FAILED=1; }
v "$MINING" src/AlifMining.sol:AlifMining "$A_MINING"
v "$SOLVER" src/AlifSolverRewards.sol:AlifSolverRewards "$A_SOLVER"
v "$PROJECT" src/AlifVault.sol:AlifVault "$A_PROJECT"
v "$FOUNDERV" src/AlifVault.sol:AlifVault "$A_FOUNDER"
v "$T" src/AlifToken.sol:AlifToken "$A_TOKEN"
[ -z "$FAILED" ] && echo "All five are published." || { echo "At least one was not published. Run this again in a few minutes."; exit 1; }
