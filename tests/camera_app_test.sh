#!/bin/sh
# runs tests/camera_cases.jex against the fake app tools/ex_fake.py (a unix socket in a temporary folder; python3 needed): sh tests/camera_app_test.sh   (JCMP = path of the compiler)
# the program runs twice: with CMF_API (inside the app) and without it (camera_cases.jex). The last line is PASS n/n when both runs passed.
set -eu
cd "$(dirname "$0")/.."
command -v python3 >/dev/null 2>&1 || { echo "SKIP python3 is needed for the fake app"; exit 0; }
command -v "${JCMP:-jexcmp}" >/dev/null 2>&1 || { echo "SKIP no compiler (set JCMP)"; exit 0; }
T=$(mktemp -d); trap 'kill $SP 2>/dev/null; rm -rf "$T"' EXIT
python3 -I tools/ex_fake.py "$T/api.sock" > /dev/null 2>&1 &
SP=$!
sleep 1
kill -0 $SP 2>/dev/null || { echo "SKIP the fake app could not start (no unix socket here)"; exit 0; }
J2K_PATH="$PWD/libs" "${JCMP:-jexcmp}" tests/camera_cases.jex -o "$T/t" 2>&1 | head -5
a=$(CMF_API="$T/api.sock" timeout 60 "$T/t" app || true)
b=$(env -u CMF_API timeout 60 "$T/t" none || true)
echo "$a" | sed '$d'; echo "$b" | sed '$d'
la=$(echo "$a" | tail -1); lb=$(echo "$b" | tail -1)
case "$la:$lb" in
    PASS\ *:PASS\ *) na=${la#PASS }; na=${na%%/*}; nb=${lb#PASS }; nb=${nb%%/*}; echo "PASS $((na + nb))/$((na + nb))";;
    *) echo "FAILED (app: $la; none: $lb)"; exit 1;;
esac
