#!/usr/bin/env bash
# Install the dependencies needed to build and deploy the blogs.
# Pelican 4.x requires Python 3.8+; use a virtualenv to avoid touching
# the system Python:
#
#   python3 -m venv .venv
#   source .venv/bin/activate
#   ./dependencies.sh
#
set -euo pipefail

python3 -m pip install --upgrade pip
python3 -m pip install \
    pelican \
    markdown \
    GitPython \
    pelican-sitemap \
    pelican-i18n-subsites
