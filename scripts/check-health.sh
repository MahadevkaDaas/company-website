#!/bin/bash
set -e

curl --fail --retry 10 --retry-delay 3 --retry-connrefused http://localhost/health
