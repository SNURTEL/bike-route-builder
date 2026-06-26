#!/usr/bin/env just --justfile
export PATH := join(justfile_directory(), ".env", "bin") + ":" + env_var('PATH')

setup:
    (cd app && uv sync)
    mkdir -p data
    cp .env.sample .env

download-data:
    bash -x scripts/download_all_data.sh

upgrade:
  (cd app && uv lock --upgrade)

cache-up:
    docker compose -f docker-compose.cache.yaml up -d

build-images:
    bazelisk run //:load_all
