#!/usr/bin/env bash
set -euo pipefail

adb -e reverse tcp:3001 tcp:3001
adb -e reverse --list
