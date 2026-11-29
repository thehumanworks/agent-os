#!/usr/bin/env -S mise exec age -- bash
set -euo pipefail

mkdir -p ~/.config/mise
age-keygen -o ~/.config/mise/age.txt
chmod 600 ~/.config/mise/age.txt
