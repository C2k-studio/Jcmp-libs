#!/bin/sh
# runs tests/websocket_test.jex against the fake server (python3 needed): sh tests/websocket_test.sh   (JCMP=path of the compiler)
set -eu
cd "$(dirname "$0")/.."
T=$(mktemp -d); trap 'kill $SP 2>/dev/null; rm -rf "$T"' EXIT
PORT=${WS_TEST_PORT:-18777}
python3 -I tools/ws_fake.py $PORT > /dev/null 2>&1 &
SP=$!
sleep 1
J2K_PATH="$PWD/libs" "${JCMP:-jexcmp}" -d tests/websocket_test.jex -o "$T/t" 2>&1 | head -5
timeout 60 "$T/t" $PORT
