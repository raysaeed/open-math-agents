#!/usr/bin/env python3
"""tweetlen.py [file|-]: X (Twitter) weighted length of a tweet. Limit 280.
X rules (twitter-text v3): every URL counts as 23; characters in the Latin/general-punctuation ranges count 1;
everything else (emoji, CJK, most symbols) counts 2. Line breaks count 1."""
import re, sys
URL = re.compile(r"(https?://\S+|\b[a-z0-9.-]+\.(?:com|org|net|io|ai|dev|app|co)(?:/\S*)?)", re.I)
ONE = [(0x0000, 0x10FF), (0x2000, 0x200D), (0x2010, 0x201F), (0x2032, 0x2037)]
def weight(ch):
    o = ord(ch)
    return 1 if any(a <= o <= b for a, b in ONE) else 2
def tweet_len(t):
    t = t.strip("\n")
    n, last = 0, 0
    for m in URL.finditer(t):
        n += sum(weight(c) for c in t[last:m.start()]) + 23
        last = m.end()
    return n + sum(weight(c) for c in t[last:])
if __name__ == "__main__":
    src = sys.stdin.read() if len(sys.argv) < 2 or sys.argv[1] == "-" else open(sys.argv[1]).read()
    parts = [p for p in re.split(r"\n-{3,}\n", src) if p.strip()]
    for i, p in enumerate(parts, 1):
        L = tweet_len(p); print(f"tweet {i}: {L}/280 {'OK' if L <= 280 else 'TOO LONG by ' + str(L - 280)}")
