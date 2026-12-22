# Cases for tests/qr_test.jex: Python `qrcode` (an independent encoder) makes the module matrix of each text for every mask 0..7 at the version the standard gives
# (the smallest that holds the data), with one data mode for the whole text (numeric, alphanumeric or bytes; optimize=0 so that no run is split into another mode).
# Usage: python3 -I tests/lb2b10_qr_gen.py > tests/fixtures/qr_cases.txt
# a line:  case LEVEL TEXTHEX N   then 8 lines  mask M BITS  (BITS = the N * N modules row by row, 1 = dark, as a string of 0 and 1)
import qrcode, sys
from qrcode import constants
LV = {0: constants.ERROR_CORRECT_L, 1: constants.ERROR_CORRECT_M, 2: constants.ERROR_CORRECT_Q, 3: constants.ERROR_CORRECT_H}
cases = [("01234567", 1), ("01234567", 0), ("0123456789012345678901234567890123456789", 2), ("12345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890", 3),
         ("HELLO WORLD", 1), ("HELLO WORLD", 3), ("HTTPS://EXAMPLE.COM/A-B?C=1", 0), ("ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:0123456789", 2),
         ("hello", 1), ("Hello, World!", 0), ("https://example.com/path?x=1&y=2", 2), ("a" * 150, 1), ("The quick brown fox jumps over the lazy dog. " * 6, 3),
         ("สวัสดี", 1), ("x", 3), ("A", 0)]
out = []
for text, lvl in cases:
    data = text.encode()
    rows = []
    n = None
    for mask in range(8):
        q = qrcode.QRCode(version=None, error_correction=LV[lvl], mask_pattern=mask, border=0)
        q.add_data(data, optimize=0)
        q.make(fit=True)
        m = q.modules
        n = len(m)
        rows.append("".join("1" if c else "0" for r in m for c in r))
    out.append("case %d %s %d" % (lvl, data.hex(), n))
    for mask in range(8): out.append("mask %d %s" % (mask, rows[mask]))
sys.stdout.write("\n".join(out) + "\n")
