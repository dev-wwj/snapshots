#!/bin/sh
# Copy vendored Cargokit artifacts into the Xcode temp cache.
#
# ArtifactProvider skips the GitHub download when this file already exists:
#   $TARGET_TEMP_DIR/precompiled/<crate-hash>/<rust-triple>_lib<name>.a
# The hash directory must match the published crate (super_native_extensions
# 0.9.1 is e150673d77a4fd6654b60843c3cbb22d). Replace the directory when that
# package changes. See cargokit_options.yaml.

set -eu

if [ -z "${TARGET_TEMP_DIR:-}" ] || [ -z "${PODS_ROOT:-}" ]; then
  exit 0
fi

vendor="${PODS_ROOT}/../../third_party/cargokit/super_native_extensions"
if [ ! -d "$vendor" ]; then
  exit 0
fi

for hashdir in "$vendor"/*; do
  [ -d "$hashdir" ] || continue
  dest="${TARGET_TEMP_DIR}/precompiled/$(basename "$hashdir")"
  mkdir -p "$dest"
  for artifact in "$hashdir"/*; do
    [ -f "$artifact" ] || continue
    cp "$artifact" "${dest}/$(basename "$artifact")"
  done
done
