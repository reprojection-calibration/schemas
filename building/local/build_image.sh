#!/bin/bash

set -eou pipefail

no_cache=()
stage=code-checks

for i in "$@"; do
  case "${i}" in
    --no-cache)
      no_cache=("--no-cache")
      shift
      ;;
    --stage)
      stage="${2}"
      shift 2
      ;;
    -*)
      echo "Unknown option $i"
      exit 1;
      ;;
    *)
      ;;
  esac
done

image=schemas
script_folder="$(dirname "$(realpath -s "$0")")"
tag=${image}:${stage}

echo "Building image with tag '$tag' targeting stage '$stage'..."
DOCKER_BUILDKIT=1 docker build \
    "${no_cache[@]}" \
    --file "${script_folder}"/../Dockerfile \
    --tag "${tag}" \
    --target "${stage}"-stage \
    --progress=plain \
    "${script_folder}"/../../

echo "Build successful: ${tag}"
