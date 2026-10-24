#!/usr/bin/env bash
set -euo pipefail

adb -e reverse tcp:8000 tcp:8000
adb -e reverse tcp:3001 tcp:3001
adb -e reverse --list
