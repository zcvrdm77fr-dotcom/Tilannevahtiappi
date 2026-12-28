#!/bin/bash
set -euo pipefail
mkdir -p out/check
cp Resources/* out/check/
xcrun --sdk macosx swiftc -swift-version 5 -parse-as-library Sources/Model.swift Tests/Area.swift -o out/check/Area
out/check/Area
