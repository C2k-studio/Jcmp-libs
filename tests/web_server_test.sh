#!/bin/sh
# runs tests/web_cases.jex and tests/telegram_cases.jex against the fake server tools/web_fake.py (127.0.0.1 only; python3 needed): sh tests/web_server_test.sh   (JCMP = path of the compiler)
# the last line is PASS n/n when every case of both programs passed, else FAILED.
set -eu
cd "$(dirname "$0")/.."
command -v python3 >/dev/null 2>&1 || { echo "SKIP python3 is needed for the fake server"; exit 0; }
T=$(mktemp -d); trap 'kill $SP $SP2 2>/dev/null; rm -rf "$T"' EXIT
PORT=${WEB_TEST_PORT:-18791}
WSPORT=$((PORT + 1))
python3 -I tools/web_fake.py $PORT > /dev/null 2>&1 &
SP=$!
python3 -I tools/ws_fake.py $WSPORT > /dev/null 2>&1 &
SP2=$!
sleep 1
bad=0; total=0
for t in web_cases telegram_cases discord_cases discord_gateway_cases; do
    J2K_PATH="$PWD/libs" "${JCMP:-jexcmp}" tests/$t.jex -o "$T/$t" 2>&1 | head -5
    out=$(timeout 60 "$T/$t" $PORT $WSPORT || true)
    echo "$out" | head -20 | sed '$d'
    last=$(echo "$out" | tail -1)
    case "$last" in
        PASS\ *) n=${last#PASS }; n=${n%%/*}; total=$((total + n));;
        *) bad=1; echo "$t: $last";;
    esac
done
if [ $bad = 0 ]; then echo "PASS $total/$total"; else echo "FAILED (see above)"; exit 1; fi
