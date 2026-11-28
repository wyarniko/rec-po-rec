#!/usr/bin/env bash
set -euo pipefail

make format
make lint
make test-unit
make test-integration
make build
