#!/usr/bin/env bash
set -euo pipefail

workflow_id=$1
apk_path=${2:-}
api=https://codemagic.io/api/v3
legacy_api=https://api.codemagic.io
: "${CODEMAGIC_API_TOKEN:?Set the CODEMAGIC_API_TOKEN GitHub Actions secret.}"
: "${CODEMAGIC_APP_ID:?The Codemagic app ID is required.}"
: "${RELEASE_COMMIT:?The pull request merge commit is required.}"
[[ "$RELEASE_COMMIT" =~ ^[a-f0-9]{40}$ ]]

request=$(jq -n --arg workflow "$workflow_id" --arg commit "$RELEASE_COMMIT" '{
    workflow_id: $workflow,
    branch: "main",
    environment: {variables: {OBSERVATORY_RELEASE_COMMIT: $commit}}
}')

response=$(curl --fail-with-body --silent --show-error --max-time 60 \
    --header "x-auth-token: $CODEMAGIC_API_TOKEN" \
    --header 'Content-Type: application/json' --data "$request" \
    "$api/apps/$CODEMAGIC_APP_ID/builds")
build_id=$(jq -er '.data.id | select(type == "string" and test("^[a-f0-9-]+$"))' <<< "$response")
echo "Codemagic build: https://codemagic.io/app/$CODEMAGIC_APP_ID/build/$build_id"

previous_status=
while true; do
    response=$(curl --fail --silent --show-error --retry 3 --max-time 30 \
        --header "x-auth-token: $CODEMAGIC_API_TOKEN" "$api/builds/$build_id")
    status=$(jq -er '.data.status' <<< "$response")
    if [[ "$status" != "$previous_status" ]]; then
        echo "Codemagic status: $status"
        previous_status=$status
    fi

    case "$status" in
        finished) break ;;
        failed|canceled|timeout|skipped) exit 1 ;;
        initializing|queued|waiting|preparing|fetching|testing|building|publishing|finishing) sleep 30 ;;
        *) echo "Unexpected Codemagic status: $status" >&2; exit 1 ;;
    esac
done

if [[ -z "$apk_path" ]]; then
    exit 0
fi

response=$(curl --fail --silent --show-error --retry 3 --max-time 30 \
    --header "x-auth-token: $CODEMAGIC_API_TOKEN" "$legacy_api/builds/$build_id")
artifact_url=$(jq -er '
    [.build.artefacts[] | select(.name | endswith(".apk")) | .url]
    | if length == 1 then .[0] else error("Expected one universal APK") end
' <<< "$response")
[[ "$artifact_url" == "$legacy_api/artifacts/"* ]]

expires_at=$(( $(date +%s) + 600 ))
response=$(curl --fail --silent --show-error --max-time 30 \
    --header "x-auth-token: $CODEMAGIC_API_TOKEN" \
    --header 'Content-Type: application/json' --data "{\"expiresAt\":$expires_at}" \
    "$artifact_url/public-url")
download_url=$(jq -er '.url | select(startswith("https://api.codemagic.io/artifacts/"))' <<< "$response")
curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
    --retry 3 --max-time 180 --output "$apk_path" "$download_url"
