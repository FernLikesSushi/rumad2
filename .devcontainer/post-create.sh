#!/usr/bin/env bash
set -euo pipefail

# Named volumes are created root-owned.
sudo chown -R "$(id -u):$(id -g)" node_modules /workspaces/target

# Picks up the pnpm version pinned in package.json's "packageManager" field.
corepack enable
pnpm install

cargo fetch --manifest-path src-tauri/Cargo.toml
