#!/usr/bin/env bash
set -euo pipefail

cd "${CM_BUILD_DIR:-.}"
version=$(sed -nE 's/^version:[[:space:]]*([^+[:space:]]+).*/\1/p' pubspec.yaml)
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]

prepare() {
    : "${PROJECT_BUILD_NUMBER:?Codemagic must provide the project build number.}"
    : "${OBSERVATORY_ANDROID_SIGNING:?The Android release signing secret is missing.}"
    [[ "$PROJECT_BUILD_NUMBER" =~ ^[1-9][0-9]*$ ]]

    # Keep Android's version code independent of the GitHub release suffix.
    sed "s/^version:.*/version: $version+$PROJECT_BUILD_NUMBER/" pubspec.yaml > pubspec.yaml.tmp
    mv pubspec.yaml.tmp pubspec.yaml

    umask 077
    signing_dir=$(mktemp -d)
    signing_json=$(printf '%s' "$OBSERVATORY_ANDROID_SIGNING" | base64 --decode)
    keystore="$signing_dir/observatory-github-release.keystore"
    printf '%s' "$signing_json" | jq -er .keystore | base64 --decode > "$keystore"
    signing_password=$(printf '%s' "$signing_json" | jq -er .password)
    printf 'storeFile=%s\nstorePassword=%s\nkeyAlias=observatory-github\nkeyPassword=%s\n' \
        "$keystore" "$signing_password" "$signing_password" > android/key.properties
}

next_tag() {
    local existing name suffix next=0
    existing=$(
        git ls-remote --refs --tags origin "refs/tags/v$version*" "refs/tags/$version*" |
            awk '{ sub(/^refs\/tags\//, "", $2); print $2 }'
    ) || return 1
    existing+=$'\n'"$(gh api --paginate "repos/$repo/releases?per_page=100" --jq '.[].tag_name')" || return 1

    while IFS= read -r name; do
        name=${name#v}
        if [[ "$name" == "$version" ]]; then
            (( next > 0 )) || next=1
        elif [[ "$name" == "$version+"* ]]; then
            suffix=${name#*+}
            if [[ "$suffix" =~ ^[1-9][0-9]{0,8}$ ]] && (( suffix >= next )); then
                next=$((suffix + 1))
            elif (( next == 0 )); then
                next=1
            fi
        fi
    done <<< "$existing"

    if (( next > 0 )); then
        printf 'v%s+%s\n' "$version" "$next"
    else
        printf 'v%s\n' "$version"
    fi
}

publish() {
    : "${GITHUB_TOKEN:?Set the GITHUB_TOKEN secret for this Codemagic workflow.}"
    export GH_TOKEN="$GITHUB_TOKEN"

    local apk=build/app/outputs/flutter-apk/app-release.apk
    local repo=benjamindean/visual-novel-observatory
    local certificate=2cbf4b3015a4ff38bcc24cba1369edc516f008c1e4ebb9bc0ce8fc954bb963d5
    local sdk="${ANDROID_SDK_ROOT:-${ANDROID_HOME:?The Android SDK path is missing.}}"
    local tools='' directory badging version_code commit tag attempt
    local work_dir
    for directory in "$sdk"/build-tools/*; do
        if [[ -x "$directory/apksigner" && -x "$directory/aapt2" ]]; then
            tools=$directory
        fi
    done
    : "${tools:?Could not find Android apksigner and aapt2.}"

    local signing_report fingerprints
    echo "Verifying the APK with $tools/apksigner."
    signing_report=$("$tools/apksigner" verify --print-certs "$apk")
    # Build Tools 37 prefixes each signer with its signature scheme.
    fingerprints=$(
        awk '/^(V[0-9]+(\.[0-9]+)? )?Signer([[:space:]]|:).*certificate SHA-256 digest:/ {
            print tolower($NF)
        }' <<< "$signing_report" | sort -u
    )
    if [[ "$fingerprints" != "$certificate" ]]; then
        printf 'APK signing certificate mismatch. Expected %s; found %s.\n' \
            "$certificate" "${fingerprints:-no signer fingerprint}" >&2
        return 1
    fi
    echo "APK signature matches the published Android signing certificate."
    badging=$("$tools/aapt2" dump badging "$apk")
    grep -F "package: name='com.example.visual_novel_observatory'" <<< "$badging"
    grep -F "versionName='$version'" <<< "$badging"
    grep -F "uses-permission: name='android.permission.INTERNET'" <<< "$badging"
    version_code=$(sed -nE "s/^package:.* versionCode='([0-9]+)'.*/\1/p" <<< "$badging")
    test "$version_code" -eq "${PROJECT_BUILD_NUMBER:?The APK build number is missing.}"

    work_dir=$(mktemp -d)
    cp "$apk" "$work_dir/visual-novel-observatory.apk"
    commit=$(git rev-parse HEAD)

    for attempt in 1 2 3; do
        tag=$(next_tag)
        # GitHub creates the ref only if it does not exist. Consecutive builds
        # can therefore never publish two APKs under the same tag.
        if gh api --method POST "repos/$repo/git/refs" \
            -f "ref=refs/tags/$tag" -f "sha=$commit" >/dev/null; then
            gh release create "$tag" "$work_dir/visual-novel-observatory.apk" \
                --repo "$repo" --verify-tag --latest \
                --title "Visual Novel Observatory ${tag#v} for Android" \
                --notes "Download visual-novel-observatory.apk from Assets to install on Android."
            return
        fi

        if ! git ls-remote --exit-code --refs origin "refs/tags/$tag" >/dev/null; then
            return 1
        fi
        echo "Could not reserve $tag on attempt $attempt because the tag already exists."
    done
    echo "Could not reserve a GitHub release tag." >&2
    return 1
}

case "${1:-}" in
    prepare) prepare ;;
    publish) publish ;;
    *) echo "Usage: $0 prepare|publish" >&2; exit 2 ;;
esac
