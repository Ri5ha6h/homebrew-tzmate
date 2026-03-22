#!/bin/bash

set -euo pipefail

usage() {
  echo "Usage: $0 <version>" >&2
  echo "Example: $0 1.2.0" >&2
}

if [ "$#" -ne 1 ]; then
  usage
  exit 1
fi

VERSION="$1"

if [[ ! "${VERSION}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Invalid version: ${VERSION}" >&2
  usage
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

PROJECT="tzmate.xcodeproj"
SCHEME="tzmate"
BUNDLE_ID="com.ri5ha6h.tzmate"
GITHUB_REPO="Ri5ha6h/homebrew-tzmate"
HOMEPAGE="https://github.com/${GITHUB_REPO}"
RELEASE_URL="${HOMEPAGE}/releases/download/v${VERSION}/tzmate-${VERSION}.dmg"

PROJECT_FILE="${REPO_ROOT}/tzmate.xcodeproj/project.pbxproj"
CASK_FILE="${REPO_ROOT}/Casks/tzmate.rb"
DIST_DIR="${REPO_ROOT}/dist/${VERSION}"
BUILD_DIR="${DIST_DIR}/build"
STAGING_DIR="${DIST_DIR}/dmg-root"
DMG_PATH="${DIST_DIR}/tzmate-${VERSION}.dmg"
APP_PATH="${BUILD_DIR}/Build/Products/Release/${SCHEME}.app"

update_project_metadata() {
  VERSION="${VERSION}" BUNDLE_ID="${BUNDLE_ID}" perl -0pi -e '
    s/MARKETING_VERSION = [^;]+;/MARKETING_VERSION = $ENV{VERSION};/g;
    s/PRODUCT_BUNDLE_IDENTIFIER = [^;]+;/PRODUCT_BUNDLE_IDENTIFIER = $ENV{BUNDLE_ID};/g;
  ' "${PROJECT_FILE}"
}

update_cask_metadata() {
  local sha="$1"

  VERSION="${VERSION}" SHA="${sha}" HOMEPAGE="${HOMEPAGE}" BUNDLE_ID="${BUNDLE_ID}" GITHUB_REPO="${GITHUB_REPO}" perl -0pi -e '
    s/version "[^"]+"/version "$ENV{VERSION}"/g;
    s/sha256 "[^"]+"/sha256 "$ENV{SHA}"/g;
    s|url "[^"]+"|url "https://github.com/$ENV{GITHUB_REPO}/releases/download/v#{version}/tzmate-#{version}.dmg"|g;
    s|homepage "[^"]+"|homepage "$ENV{HOMEPAGE}"|g;
    s|~/Library/Preferences/[^"]+|~/Library/Preferences/$ENV{BUNDLE_ID}.plist|g;
    s|~/Library/Caches/[^"]+|~/Library/Caches/$ENV{BUNDLE_ID}|g;
  ' "${CASK_FILE}"
}

echo "Updating release metadata for ${VERSION}..."
update_project_metadata
update_cask_metadata "REPLACE_WITH_ACTUAL_SHA256"

echo "Preparing output directory..."
rm -rf "${DIST_DIR}"
mkdir -p "${STAGING_DIR}"

echo "Building ${SCHEME}..."
xcodebuild \
  -project "${REPO_ROOT}/${PROJECT}" \
  -scheme "${SCHEME}" \
  -configuration Release \
  -derivedDataPath "${BUILD_DIR}" \
  ONLY_ACTIVE_ARCH=NO

if [ ! -d "${APP_PATH}" ]; then
  echo "Build failed: ${APP_PATH} was not produced." >&2
  exit 1
fi

echo "Creating DMG..."
cp -R "${APP_PATH}" "${STAGING_DIR}/"
hdiutil create \
  -volname "${SCHEME}" \
  -srcfolder "${STAGING_DIR}" \
  -ov \
  -format UDZO \
  "${DMG_PATH}" >/dev/null
rm -rf "${STAGING_DIR}"

SHA256="$(shasum -a 256 "${DMG_PATH}" | awk '{print $1}')"
update_cask_metadata "${SHA256}"

echo
echo "Release ready"
echo "Version: ${VERSION}"
echo "DMG: ${DMG_PATH}"
echo "SHA256: ${SHA256}"
echo "Upload URL: ${RELEASE_URL}"
