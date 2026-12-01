#!/bin/sh
set -eu
bad=$(grep -rl 'package:http' lib/ | grep -v -e core/api -e _repository.dart || true)
bad2=$(grep -rl 'package:flutter/material' lib/ | grep -e _model.dart -e _repository.dart -e core/api || true)
if [ -n "$bad$bad2" ]; then printf '%s\n' "$bad" "$bad2"; exit 1; fi
