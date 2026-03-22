#!/bin/bash

set -euo pipefail

PROJECT="tzmate.xcodeproj"
SCHEME="tzmate"
BUILD_DIR="build"

echo "Building ${SCHEME}..."

rm -rf "${BUILD_DIR}"

xcodebuild \
  -project "${PROJECT}" \
  -scheme "${SCHEME}" \
  -configuration Release \
  -derivedDataPath "${BUILD_DIR}" \
  ONLY_ACTIVE_ARCH=NO

APP_PATH="${BUILD_DIR}/Build/Products/Release/${SCHEME}.app"

if [ ! -d "${APP_PATH}" ]; then
  echo "Build failed: ${APP_PATH} was not produced."
  exit 1
fi

echo "Build succeeded: ${APP_PATH}"
