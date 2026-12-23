#!/usr/bin/env bash
# Puts the ALIF contracts on the BNB test network. Usage:
#   FOUNDER=0xYourAddress bash deploy.sh            check everything, change nothing
#   FOUNDER=0xYourAddress bash deploy.sh --go       deploy
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
NODE=${NODE:-https://bsc-testnet-rpc.publicnode.com}
export SAFE=${SAFE:-0x1B5e7c22DfB20e599E6C0eFA4d9edeEC40265c92}
export FOUNDER=${FOUNDER:?Set FOUNDER to the address that should own your locked share}
export MINING_START=${MINING_START:-$(( $(date +%s) + 86400 ))}
WALLET=alif-test-deployer
STORE="$HOME/.foundry/keystores"

command -v forge >/dev/null || { echo "Install Foundry first: https://getfoundry.sh"; exit 1; }
bash get-libs.sh
if [ ! -f "$STORE/$WALLET" ]; then
  echo "Making a wallet for deploying. Choose a password for it. You will need it again below."
  mkdir -p "$STORE"
  cast wallet new "$STORE" "$WALLET"
fi
read -rsp "Password of the deploying wallet: " PASS; echo
PASSFILE=$(mktemp); trap 'rm -f "$PASSFILE"' EXIT
printf %s "$PASS" > "$PASSFILE"
FROM=$(cast wallet address --keystore "$STORE/$WALLET" --password-file "$PASSFILE")
echo "Deploying wallet: $FROM"
echo "Your locked share goes to: $FOUNDER"
echo "Multisig: $SAFE"
echo "Mining opens: $(date -d "@$MINING_START")"
[ "$(cast chain-id --rpc-url "$NODE")" = 97 ] || { echo "That is not the BNB test network."; exit 1; }
if [ "$(cast balance "$FROM" --rpc-url "$NODE")" = 0 ]; then
  echo "Send about 0.05 test BNB to $FROM, then run this again."; exit 1
fi
ARGS=(script script/Deploy.s.sol --rpc-url "$NODE" --keystore "$STORE/$WALLET" --password-file "$PASSFILE" --sender "$FROM")
forge test
if [ "${1:-}" != --go ]; then
  forge "${ARGS[@]}"
  echo "Everything checks out. Nothing was deployed. Add --go to deploy."
  exit 0
fi
[ -d broadcast ] && mv broadcast "broadcast-old-$(date +%s)"
rm -rf cache/Deploy.s.sol
forge "${ARGS[@]}" --broadcast --legacy --with-gas-price 1gwei | tee deployed.txt
TOKEN=$(awk '$1=="token"{print $2;exit}' deployed.txt)
MINING=$(cast call "$TOKEN" "mining()(address)" --rpc-url "$NODE")
echo
echo "Done. The addresses are saved in deployed.txt. To mine:"
echo "  bash miner/start.sh --contract $MINING"
echo "To publish the source code on BscScan: bash verify.sh $TOKEN"
