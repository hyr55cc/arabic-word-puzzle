# -*- coding: utf-8 -*-
"""Validates assets/data/levels.json integrity. Used by CI."""
import json, os, re, sys
from collections import Counter

ROOT = os.path.join(os.path.dirname(__file__), "..")

def normalize(w):
    w = re.sub(r'[ً-ْٰ]', '', w)
    return (w.replace('أ','ا').replace('إ','ا').replace('آ','ا').replace('ٱ','ا')
             .replace('ى','ي').replace('ة','ه'))

def main():
    with open(os.path.join(ROOT, "assets/data/levels.json"), encoding="utf-8") as f:
        levels = json.load(f)["levels"]
    with open(os.path.join(ROOT, "assets/data/dictionary.txt"), encoding="utf-8") as f:
        dictionary = {w.strip() for w in f if w.strip()}

    errors = []
    if len(levels) != 100:
        errors.append(f"expected 100 levels, got {len(levels)}")
    for i, lv in enumerate(levels, 1):
        if lv["id"] != i:
            errors.append(f"level id mismatch at index {i}")
        letters = Counter(lv["letters"])
        words = lv["words"] + lv.get("bonus", [])
        if len(lv["words"]) < 3:
            errors.append(f"level {i}: fewer than 3 words")
        if len(set(words)) != len(words):
            errors.append(f"level {i}: duplicate words")
        for w in words:
            if w != normalize(w):
                errors.append(f"level {i}: '{w}' not normalized")
            if Counter(w) - letters:
                errors.append(f"level {i}: '{w}' not formable from letters")
            if w not in dictionary:
                errors.append(f"level {i}: '{w}' missing from dictionary")

    if errors:
        print("\n".join(errors))
        sys.exit(1)
    print(f"OK: {len(levels)} levels valid, dictionary: {len(dictionary)} words")

if __name__ == "__main__":
    main()
