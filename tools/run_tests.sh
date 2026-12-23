#!/bin/sh
# tools/run_tests.sh -- build and run every test of tests/ ; one line each (PASS/FAIL/SKIP name ...), then
# "tests: N passed, M failed, K skipped". Exit 1 when M > 0. Builds go to a folder under $TMPDIR, never into the repository.
# PASS = the last line of the output is "PASS n/n" (python tests: exit code 0, they print their own ok line); FAIL = "FAILED ...",
# a failed build, another last line, or no end within the limit (10 s; 60 s for the names in SLOW).
# A needed thing that the machine lacks gives SKIP with the reason; a skip is listed, never hidden.
# Usage: sh tools/run_tests.sh [NAME ...]   (only those tests; JCMP = path of the compiler)
cd "$(dirname "$0")/.." || exit 1
ROOT=$PWD
JC=${JCMP:-$HOME/Jcmp/bin/jcmp}
W=$(mktemp -d "${TMPDIR:-/tmp}/runtests.XXXXXX") || exit 1
trap 'rm -rf "$W"' EXIT
SLOW=" websocket_test camera_app_test exapi_app_test web_server_test xtorch_gpt_test difflib_patch_test ml_panic_test host_stat_test logger_format_test termcanvas_frame_test process_test syncx_test cgate_many_test elf_test jexgui_test mime_test smtp_test mail_conn_test imap_test sqlite_test oauth_test pop3_test jexui_test cbor_test msgpack_test xml_test multipart_test cookie_test fdt_test jexask_test "   # websocket_test.sh starts a local fake server and sleeps 1 s before the run
SELF=" websocket_test.jex "  # needs the fake server: run through websocket_test.sh, not alone
np=0; nf=0; ns=0
build() { JCMP_LIB=$HOME/Jcmp/Library J2K_PATH=$ROOT/libs "$JC" "$1" -o "$2" > "$W/build.log" 2>&1; }
report() { # status name detail
    case "$1" in PASS) np=$((np+1));; FAIL) nf=$((nf+1)); [ -n "$4" ] && echo "$4";; SKIP) ns=$((ns+1));; esac
    echo "$1 $2 $3"
}
want() { [ $# -eq 0 ] && return 0; for a in "$@"; do [ "$a" = "$N" ] && return 0; done; return 1; }
for f in tests/*_test.jex tests/*_test.py tests/*_test.sh; do
    [ -f "$f" ] || continue
    b=$(basename "$f"); N=${b%.*}
    want "$@" || continue
    case "$b" in *.jex) case "$SELF" in *" $b "*) continue;; esac;; esac
    lim=10; case "$SLOW" in *" $N "*) lim=60;; esac; [ "$N" = leak_test ] && lim=400
    case "$b" in
    *.jex)
        if ! build "$f" "$W/$N"; then report FAIL "$N" "(build failed)" "  $(head -1 "$W/build.log")"; continue; fi
        timeout $lim "$W/$N" > "$W/out.txt" 2>&1; rc=$?;;
    *.py)
        case "$N" in
        busy_test) build examples/busy_demo.jex "$W/bd" || { report FAIL "$N" "(build of busy_demo failed)" "  $(head -1 "$W/build.log")"; continue; };;
        animsfx_player_test) build tests/sfx_play.jex "$W/sfx_play" || { report FAIL "$N" "(build of sfx_play failed)" "  $(head -1 "$W/build.log")"; continue; };;
        esac
        TMPDIR=$W timeout $lim python3 -I "$f" > "$W/out.txt" 2>&1; rc=$?;;
    *.sh)
        JCMP=$JC timeout $lim sh "$f" > "$W/out.txt" 2>&1; rc=$?;;
    esac
    last=$(awk 'NF{l=$0} END{print l}' "$W/out.txt")
    if [ $rc -eq 124 ]; then report FAIL "$N" "(no end in ${lim}s)" "  last: $last"
    elif [ "$b" != "${b%.py}" ]; then
        case "$last" in "SKIP "*) report SKIP "$N" "(${last#SKIP })" ""; continue;; esac
        if [ $rc -eq 0 ]; then report PASS "$N" "($last)"; else report FAIL "$N" "(exit $rc)" "  last: $last"; fi
    else
        case "$last" in
        "SKIP "*) report SKIP "$N" "(${last#SKIP })" ""; continue;;
        "PASS "*/*|*[0-9]" / "[0-9]*" passed"|[0-9]*/[0-9]*" passed") # some tests print "n / n passed": same meaning, counted only when n equals n
            echo "$last" | awk '{for(i=1;i<=NF;i++) if($i=="/"){exit !($(i-1)==$(i+1))} else if($i ~ /^[0-9]+\/[0-9]+$/){split($i,a,"/");exit !(a[1]==a[2])}; exit 1}' || { report FAIL "$N" "(not all pass: $last)" ""; continue; }
            if [ $rc -eq 0 ]; then report PASS "$N" "${last#PASS }"; else report FAIL "$N" "(exit $rc after: $last)" ""; fi;;
        *) report FAIL "$N" "(exit $rc)" "  last: $last";;
        esac
    fi
done
echo "tests: $np passed, $nf failed, $ns skipped"
[ "$nf" = 0 ]
