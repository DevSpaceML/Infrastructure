#!/usr/bin/env bash
set -euo pipefail

: "${GRAFANA_URL:?}" "${ENV:?}" "${GRAFANA_ADMIN_PASSWORD:?}"

SECRET_NAME="GF_TF_TOKEN"
TTL="${TOKEN_TTL:-7776000}" # 90 days
SA_NAME="grafana-svc-acc"

# check for existing token in SSM
if ["${FORCE_UPDATE:0}" != 1]; && aws secretsmanager describe-secret --secret-id "$SECRET_NAME" >/dev/null 2>&1; then
    echo "Grafana token, with name ${SECRET_NAME}, already exists in Secrets Manager. Use FORCE_UPDATE=1 to force a new token creation."
    exit 0
fi

# create basic auth header 
AUTH="$(printf 'admin:%s' "$GRAFANA_ADMIN_PASSWORD" | base64 -w0)"
api(){
   local method="$1"
   local endpoint="$2"
   local body="${3:-}"

   curl -fsS -X "$method" "${GRAFANA_URL}${endpoint}" \
        -K <(printf 'header = "Authorization: Basic %s"\n' "$AUTH") \
        -H 'Content-Type: application/json' ${body:+-d "$body"}
}

# -- Find or create service account for Grafana -- #
svc_acc_id="$(api GET "/api/serviceaccounts/search?query=${SA_NAME}" \
  | jq -r --arg n "$SA_NAME" '.serviceAccounts[] | select(.name==$n) | .id' | head -n1)"

if [ -z "$svc_acc_id" ]; then
  echo "No service account find. Creating new service account: ${SA_NAME}"
  svc_acc_id="$(api POST /api/serviceaccounts \
    "{\"name\":\"${SA_NAME}\",\"role\":\"Admin\",\"isDisabled\":false}" | jq -r .id)"
fi

# -- Create a new token for the service account -- #
token="$(api POST /api/serviceaccounts/${svc_acc_id}/tokens \
"{\"name\":\"terraform-$(date +%Y%m%d%H%M%S)\",\"secondsToLive\":${TTL}}" | jq -r .key)"
echo "::add-mask::${token}"

# -- Store the token in AWS Secrets Manager -- #

if aws secretsmanager describe-secret --secret-id "$SECRET_NAME" >/dev/null 2>&1; then
  aws secretsmanager put-secret-value --secret-id "$SECRET_NAME" --secret-string "$token" >/dev/null
else
  aws secretsmanager create-secret --name "$SECRET_NAME" --secret-string "$token" >/dev/null
fi

echo "${gf_api_key}=${token}" >> "$GITHUB_OUTPUT"