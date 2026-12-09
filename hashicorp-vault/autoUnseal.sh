#!/bin/sh
set -e

# Load adjacent .env file if not already injected by orchestrator
if [ -f ".env" ]; then
  set -a
  . .env
  set +a
fi

VAULT_ADDR="${VAULT_ADDR:-https://vault:8200}"

echo "Starting Vault auto-unseal sidecar targeting $VAULT_ADDR..."
sleep 5

STATUS_JSON=$(curl -k "$VAULT_ADDR/v1/sys/seal-status")

if [ -n "$STATUS_JSON" ]; then
INITIALIZED=$(echo "$STATUS_JSON" | jq -r '.initialized')
SEALED=$(echo "$STATUS_JSON" | jq -r '.sealed')
fi

if [ "$INITIALIZED" = "true" ] && [ "$SEALED" = "true" ]; then
    echo "Vault is sealed. Attempting auto-unseal..."

    # Iterate over the hardcoded variable names
    for KEY in "$VAULT_UNSEAL_KEY_1" "$VAULT_UNSEAL_KEY_2" "$VAULT_UNSEAL_KEY_3"; do
    if [ -n "$KEY" ]; then
        curl -k -X PUT \
        -H "Content-Type: application/json" \
        -d "{\"key\": \"$KEY\"}" \
        "$VAULT_ADDR/v1/sys/unseal"
    fi
    done

    echo "Unseal payload submitted."
fi

STATUS_JSON=$(curl -s -k "$VAULT_ADDR/v1/sys/seal-status")

if [ -n "$STATUS_JSON" ]; then
INITIALIZED=$(echo "$STATUS_JSON" | jq -r '.initialized')
SEALED=$(echo "$STATUS_JSON" | jq -r '.sealed')
fi

if [ "$INITIALIZED" = "true" ] && [ "$SEALED" = "false" ]; then
    echo "Vault has been unsealed."
else
    echo "Vault was not unsealed."
    exit 1
fi