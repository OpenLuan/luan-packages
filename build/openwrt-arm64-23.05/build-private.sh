#!/bin/sh
set -eu
# Legacy alias for the normal download stage; no private credentials are consumed.
exec sh "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)/build.sh" prepare
