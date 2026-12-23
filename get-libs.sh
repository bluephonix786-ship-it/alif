#!/usr/bin/env bash
# Fetches the two libraries the contracts use, at exact commits.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
get() {
  [ -d "lib/$1/.git" ] && return
  rm -rf "lib/$1"; mkdir -p "lib/$1"; git -C "lib/$1" init -q
  git -C "lib/$1" fetch -q --depth 1 "https://github.com/$2" "$3"
  git -C "lib/$1" -c advice.detachedHead=false checkout -q FETCH_HEAD
}
get openzeppelin-contracts OpenZeppelin/openzeppelin-contracts cab19933c33c2ad1d4c7a84864a3601dddfd16f3 # v5.7.0
get forge-std foundry-rs/forge-std 429be6ed31a005436cf769b5919680a53d3cefac                             # v1.18.0
