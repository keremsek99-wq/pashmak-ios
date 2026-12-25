#!/usr/bin/env python3
"""Checks AppStore/listing.json against App Store Connect limits and the listing rules of this app."""
import json, os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIMITS = {"name": 30, "subtitle": 30, "promotionalText": 170, "keywords": 100, "description": 4000}
BANNED = ["duolingo", "kartuli", "siang", "native speaker", "recorded by", "muttersprachler", "anadili", "носител", "osmanlı"]
listing = json.load(open(os.path.join(ROOT, "AppStore", "listing.json"), encoding="utf-8"))
problems = 0
for locale, fields in listing.items():
    print(locale)
    for key, limit in LIMITS.items():
        value = fields[key]
        size = len(value)
        flag = "" if size <= limit else "  <-- too long"
        print(f"  {key:16} {size:4}/{limit}{flag}")
        problems += size > limit
    kw = fields["keywords"]
    if " ," in kw or ", " in kw:
        print("  keywords: spaces around commas waste characters"); problems += 1
    words = [w for w in kw.split(",")]
    title = (fields["name"] + " " + fields["subtitle"]).lower()
    repeated = [w for w in words if w and w in re.findall(r"\w+", title)]
    if repeated:
        print(f"  keywords repeat title words: {repeated}")
    text = " ".join(fields.values()).lower()
    for word in BANNED:
        if word in text:
            print(f"  banned word: {word}"); problems += 1
print("OK" if problems == 0 else f"{problems} problem(s)")
sys.exit(1 if problems else 0)
