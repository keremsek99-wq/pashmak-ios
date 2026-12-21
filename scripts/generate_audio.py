#!/usr/bin/env python3
"""Generate one spoken clip per letter name, word and line, with the two Persian neural voices.

Reads the Persian strings out of PashmakKit (Curriculum.swift for words, spoken forms and lines;
Script.swift for letter names, ReadingCatalog.swift and CoursePrompts.swift for additional lines), asks Azure AI Speech for an MP3 of each, and writes them to
Pashmak/Audio as <voice>_<code points>.mp3, the name Speaker.clipName builds. Existing clips are
kept, so a re-run only fills gaps. Never prints the key.

The voices are generated, not recorded. Store text and the app's Settings say so, and a native
speaker reviews the clips before release.
"""
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
from xml.sax.saxutils import escape

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KIT = os.path.join(ROOT, "PashmakKit", "Sources", "PashmakKit")
OUT = os.path.join(ROOT, "Pashmak", "Audio")

VOICES = {"dilara": "fa-IR-DilaraNeural", "farid": "fa-IR-FaridNeural"}
LETTER_VOICE = "dilara"
# Slower than conversation: these clips teach reading, one item at a time.
RATE = "-15%"
LETTER_RATE = "-25%"
PAUSE = float(os.environ.get("AUDIO_PAUSE_SECONDS", "1.5"))
TATWEEL = "ـ"


def read(name):
    with open(os.path.join(KIT, name), encoding="utf-8") as handle:
        return handle.read()


def items():
    curriculum = read("Curriculum.swift") + read("Nowruz.swift")
    script = read("Script.swift")
    readings = read("ReadingCatalog.swift")
    texts = re.findall(r'(?:Word|Line)\(\s*"([^"]+)"', curriculum)
    texts += re.findall(r'spoken:\s*"([^"]+)"', curriculum)
    texts += re.findall(r'^\s*(?:text|spoken):\s*"([^"]+)"', readings, re.MULTILINE)
    texts += re.findall(r'preview = Line\("([^"]+)"', read("CoursePrompts.swift"))
    letters = re.findall(r'spokenName:\s*"([^"]+)"', script)
    ordered, seen = [], set()
    for text in texts:
        # A suffix such as ـه is shown, not spoken on its own.
        if text.startswith(TATWEEL) or text in seen:
            continue
        seen.add(text)
        ordered.append((text, False))
    for name in letters:
        if name not in seen:
            seen.add(name)
            ordered.append((name, True))
    return ordered


def clip_name(voice, text):
    return voice + "_" + "-".join(format(ord(ch), "x") for ch in text) + ".mp3"


def synthesize(key, region, voice_id, text, letter):
    rate = LETTER_RATE if letter else RATE
    ssml = (
        "<speak version='1.0' xml:lang='fa-IR'>"
        f"<voice name='{voice_id}'><prosody rate='{rate}'>{escape(text)}</prosody></voice>"
        "</speak>"
    )
    request = urllib.request.Request(
        f"https://{region}.tts.speech.microsoft.com/cognitiveservices/v1",
        data=ssml.encode("utf-8"),
        method="POST",
        headers={
            "Ocp-Apim-Subscription-Key": key,
            "Content-Type": "application/ssml+xml",
            "X-Microsoft-OutputFormat": "audio-24khz-48kbitrate-mono-mp3",
            "User-Agent": "pashmak-ios-audio",
        },
    )
    with urllib.request.urlopen(request, timeout=60) as response:
        return response.read()


def main():
    key = os.environ.get("AZURE_SPEECH_KEY", "")
    region = os.environ.get("AZURE_SPEECH_REGION", "")
    todo = items()
    if "--list" in sys.argv:
        for text, letter in todo:
            print(("letter " if letter else "text   ") + text)
        print(f"{len(todo)} items")
        return 0
    if not key or not region:
        print("Missing AZURE_SPEECH_KEY or AZURE_SPEECH_REGION. Add both as repository secrets, then run again.")
        return 2
    os.makedirs(OUT, exist_ok=True)
    made, kept, failed = 0, 0, []
    manifest = {}
    for text, letter in todo:
        manifest[text] = {}
        voices = {LETTER_VOICE: VOICES[LETTER_VOICE]} if letter else VOICES
        for voice, voice_id in voices.items():
            name = clip_name(voice, text)
            path = os.path.join(OUT, name)
            if os.path.exists(path) and os.path.getsize(path) > 1000:
                kept += 1
                manifest[text][voice] = os.path.getsize(path)
                continue
            audio = None
            for attempt in range(4):
                try:
                    audio = synthesize(key, region, voice_id, text, letter)
                    break
                except urllib.error.HTTPError as error:
                    if error.code in (401, 403):
                        print(f"The speech service refused the key or region (HTTP {error.code}).")
                        return 3
                    wait = 20 if error.code == 429 else 5
                    print(f"  retry {attempt + 1} for {name}: HTTP {error.code}")
                    time.sleep(wait)
                except (urllib.error.URLError, TimeoutError) as error:
                    print(f"  retry {attempt + 1} for {name}: {type(error).__name__}")
                    time.sleep(5)
            if audio is None or len(audio) < 1000:
                failed.append(name)
                continue
            with open(path, "wb") as handle:
                handle.write(audio)
            manifest[text][voice] = len(audio)
            made += 1
            time.sleep(PAUSE)
    with open(os.path.join(OUT, "manifest.json"), "w", encoding="utf-8") as handle:
        json.dump(manifest, handle, ensure_ascii=False, indent=1, sort_keys=True)
        handle.write("\n")
    print(f"made {made}, kept {kept}, failed {len(failed)}")
    for name in failed:
        print(f"  failed: {name}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
