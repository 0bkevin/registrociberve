#!/usr/bin/env sh

set -eu

if [ ! -f .env.azure-postgres ]; then
	echo "Missing .env.azure-postgres. Create the Azure Postgres credentials file first." >&2
	exit 1
fi

set -a
. ./.env.azure-postgres
set +a

CURRENT_IP="$(curl -fsS https://api.ipify.org)"
RULE_NAME="${AZURE_POSTGRES_FIREWALL_RULE_NAME:-local-current-ip}"

if az postgres flexible-server firewall-rule show \
	--resource-group "$AZURE_POSTGRES_RESOURCE_GROUP" \
	--server-name "$AZURE_POSTGRES_SERVER" \
	--name "$RULE_NAME" >/dev/null 2>&1; then
	az postgres flexible-server firewall-rule update \
		--resource-group "$AZURE_POSTGRES_RESOURCE_GROUP" \
		--server-name "$AZURE_POSTGRES_SERVER" \
		--name "$RULE_NAME" \
		--start-ip-address "$CURRENT_IP" \
		--end-ip-address "$CURRENT_IP" \
		--output table
else
	az postgres flexible-server firewall-rule create \
		--resource-group "$AZURE_POSTGRES_RESOURCE_GROUP" \
		--server-name "$AZURE_POSTGRES_SERVER" \
		--name "$RULE_NAME" \
		--start-ip-address "$CURRENT_IP" \
		--end-ip-address "$CURRENT_IP" \
		--output table
fi

echo "Azure Postgres firewall rule '$RULE_NAME' now allows $CURRENT_IP."
