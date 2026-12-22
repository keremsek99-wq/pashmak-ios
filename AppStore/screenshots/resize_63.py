"""Resize the 6.9-inch store screenshots (1320x2868) to the required 6.3-inch slot (1206x2622).

Usage: python3 AppStore/screenshots/resize_63.py OUT_DIR
Writes OUT_DIR/<lang>/<name>.png for en, de, tr, ru, es, fr.
"""
import glob
import os
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))


def main():
    out_root = sys.argv[1]
    for lang in ("en", "de", "tr", "ru", "es", "fr"):
        out = os.path.join(out_root, lang)
        os.makedirs(out, exist_ok=True)
        for path in sorted(glob.glob(os.path.join(HERE, lang, "*.png"))):
            im = Image.open(path).convert("RGB")
            # 2868 -> 2622 keeps the height exact; width lands at 1207, trim 1 px.
            im = im.resize((1207, 2622), Image.LANCZOS).crop((0, 0, 1206, 2622))
            im.save(os.path.join(out, os.path.basename(path)), optimize=True)


if __name__ == "__main__":
    main()
