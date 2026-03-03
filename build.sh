#!/usr/bin/env bash
set -o errexit
set -o nounset
set -o pipefail

docker build --tag cel-go .

container=$(docker container create cel-go)
trap 'docker rm "${container}" > /dev/null' EXIT
docker cp "${container}:/out/." .

wasm2wat server.wasm > server.wat

node test.mjs
