"""Build the self-contained review page from the Swift sources, without generating audio.

    python3 scripts/reading_review/build.py          # refresh after changing Swift catalog or local MP3s
    python3 scripts/reading_review/build.py --check  # detect stale output without writing

Open the offline page at the priority pronunciation checks. URL fragments:
    #p13s1        first question (same as #p13s1/first)
    #p13s1/again  second question
    #p16s3/reply  practice replying (sessions 3 and 7 only)
    #p13s1/review editorial controls
    #u3s0/review  start the full editorial pass at lesson 7
    #listen       start the priority pronunciation queue
    #p10s4/listen compare both voices for one priority passage
"""
import argparse
import base64
import hashlib
import json
from pathlib import Path
import re
import runpy

HERE = Path(__file__).resolve().parent
APP = HERE.parents[1]
KIT = APP / "PashmakKit/Sources/PashmakKit"
AUDIO = APP / "Pashmak/Audio"
TARGET = HERE / "Pashmak-Ses-Kontrolu.html"
VOICES = ("dilara", "farid")
SETS = 16
ORDER = (1, 4, 2, 5, 3, 6, 7)


def listening_checks(groups):
    """Editorial prompts only. Never change playback keys or saved review fingerprints."""
    checks = [
        (("p10s1", "p10s4"), "spoken", "گلو", "golo",
         "Çiçek anlamındaki gol ile nesne eki -o birlikte golo diye duyuluyor mu?",
         "Do you hear golo (flower + object marker), rather than golu (throat)?"),
        (("p10s3",), "spoken", "کتابو", "ketābo",
         "Kitap anlamındaki ketāb ile nesne eki birleşince son ses kısa bir -o mu?",
         "Check that the object ending in ketābo sounds like a short o."),
        (("p06s4",), "spoken", "عکسو", "akso",
         "Fotoğraf anlamındaki aks ile nesne eki akso diye birleşiyor mu?",
         "Does aks with the object marker sound like akso?"),
        (("p13s5",), "spoken", "سیبو", "sibo",
         "Başta sibo, sonda ise “taneyle” anlamında dune-i duyuluyor mu?",
         "Listen for sibo at the start, then dune-i (by the piece) at the end."),
        (("p15s2",), "spoken", "شیرو", "shiro",
         "İkinci cümlede süt anlamındaki shir ile nesne eki shiro diye birleşiyor mu?",
         "Listen for shiro (milk + object marker) in the second sentence."),
        (("p05s3",), "spoken", "خونه‌ی عمه", "khune-ye amme",
         "Halanın evinden söz ederken konuşmada khune ile amme arasında -ye duyuluyor mu? Yazı biçimiyle karşılaştır.",
         "Check the linking -ye in khune-ye amme (aunt’s house) against the written version."),
        (("p05s6",), "spoken", "خونه‌ی ما", "khune-ye mā",
         "“Evimiz” derken konuşmada khune ile mā arasında -ye duyuluyor mu? Yazı biçimiyle karşılaştır.",
         "Check the linking -ye in khune-ye mā (our house) against the written version."),
        (("p05s2", "p05s7", "p08s5"), "text", "منتظر ماست", "montazer-e māst",
         "“Bizi bekliyor” ifadesinde montazer ile māst arasındaki -e duyuluyor mu?",
         "Can you hear the linking -e in montazer-e māst (“is waiting for us”)?"),
        (("p16s4",), "text", "در بسته", "dar baste",
         "İlk iki sözcük “pakette” anlamını veriyor mu? Dar ile baste arasında -e olmamalı.",
         "Listen for dar baste (“in the package”), without a linking -e after dar."),
    ]
    by_id = {g["id"]: g for g in groups}
    queue = {}
    for identities, kind, quote, latin, tr, en in checks:
        for identity in identities:
            entry = by_id[identity]
            form = next(f for f in entry["forms"] if f["id"] == identity + "." + kind)
            assert identity not in queue and len(entry["forms"]) == 2
            assert quote in form["text"] and latin in form["latin"], identity
            queue[identity] = dict(target=form["id"], quote=quote, latin=latin, tr=tr, en=en)
    return queue


def read(path):
    return path.read_text(encoding="utf-8")


def reading_focus(groups):
    swift = read(KIT / "ReadingCuesContent.swift")
    pairs = re.findall(r'"(p\d{2}s\d)":\s*ReadingFocus\((.*?)\n\s*\)', swift, re.S)
    fields = {"quote", "note", "noteTR", "replayPrompt", "replayPromptTR"}
    focus = {}
    for identity, body in pairs:
        cue = {k: json.loads(v) for k, v in re.findall(r'(\w+):\s*("(?:[^"\\]|\\.)*")', body)}
        assert set(cue) == fields and all(x.strip() for x in cue.values()), identity
        focus[identity] = cue
    assert len(pairs) == len(focus) == SETS * len(ORDER)
    for group in groups[1:]:
        cue = focus[group["id"]]
        assert cue["quote"] in group["forms"][0]["text"]
        for language in ("", "TR"):
            question = cue["replayPrompt" + language]
            assert question.endswith("?") and question != group["prompt" + language]
    return focus


def reading_replies(groups):
    # Separate from the editorial records and MP3 keys. A sample reply is
    # only meaningful for the exact Persian message it was written for.
    swift = read(KIT / "ReadingReplies.swift")
    pairs = re.findall(r'"(p\d{2}s\d)":\s*ReadingReply\((.*?)\n\s*\)', swift, re.S)
    fields = {"source", "prompt", "promptTR", "text", "latin", "meaning", "meaningTR"}
    replies = {}
    for identity, body in pairs:
        reply = {k: json.loads(v) for k, v in re.findall(r'(\w+):\s*("(?:[^"\\]|\\.)*")', body)}
        assert set(reply) == fields and all(value.strip() for value in reply.values()), identity
        replies[identity] = reply
    eligible = [g for g in groups if g["session"] in (3, 7)]
    assert len(pairs) == len(replies) == len(eligible) == SETS * 2
    for group in eligible:
        identity = group["id"]
        assert replies[identity]["source"] == group["forms"][0]["text"], identity
    return replies


def practice_phrases():
    # Only literal, written examples. They aren't part of the audio target
    # list or the approval digests of the post-course sets.
    source = read(KIT / "PracticePhrases.swift")
    examples = []
    for line in source.splitlines():
        if not line.strip().startswith('PracticePhrase("'):
            continue
        body = re.fullmatch(r'\s*PracticePhrase\((.*)\),?\s*(?://.*)?', line)
        assert body, line
        fields = json.loads("[" + body.group(1) + "]")
        assert len(fields) == 4 and all(value.strip() for value in fields), line
        examples.append(dict(zip(("fa", "latin", "en", "tr"), fields)))
    assert examples and len({example["fa"] for example in examples}) == len(examples)
    return examples


def digest(content):
    return hashlib.sha256(json.dumps(content, sort_keys=True).encode()).hexdigest()


def build_data():
    source = read(KIT / "ReadingCatalog.swift")
    preview = read(KIT / "CoursePrompts.swift")
    title_pairs = re.findall(r'case (\d+): return turkish \? "([^"]+)" : "([^"]+)"', source)
    sets = ["Ders 7"] + [tr for _, tr, _ in title_pairs]
    assert [n for n, _, _ in title_pairs] == list(map(str, range(1, SETS + 1)))
    text, meaning, tr = re.search(r'preview = Line\("([^"]+)", "([^"]+)", tr: "([^"]+)"\)', preview).groups()
    latin = re.search(r'previewLatin = "([^"]+)"', preview).group(1)
    groups = [dict(id="u3s0", set=0, session=0, meaningTR=tr, meaning=meaning,
                   forms=[dict(id="u3s0.text", text=text, latin=latin)])]
    for block in re.findall(r'ReadingPassage\((.*?)\n        \),', source, re.S):
        item = {k: json.loads(v) for k, v in re.findall(r'(\w+): ("(?:[^"\\]|\\.)*"|\d+)', block)}
        forms = [dict(id=item["id"] + "." + f, text=item.pop(f), latin=item.pop(l))
                 for f, l in [("text", "latin"), ("spoken", "spokenLatin")]]
        groups.append(dict(item, forms=forms))
    assert [g["id"] for g in groups[1:]] == [f"p{i:02}s{j}" for i in range(1, SETS + 1)
                                             for j in ORDER]
    forms = [form for g in groups for form in g["forms"]]
    assert len(forms) == len({f["text"] for f in forms}) == 1 + 2 * SETS * len(ORDER)

    # This loads only the definitions. Do not call the speech client's main or synthesize.
    gen = runpy.run_path(str(APP / "scripts/generate_audio.py"))
    assert tuple(gen["VOICES"]) == VOICES
    generated = {s for s, is_letter in gen["items"]() if not is_letter}
    manifest = json.loads(read(AUDIO / "manifest.json"))
    media, names = {}, set()
    for form in forms:
        key = form["text"]
        assert key in generated
        form["clips"] = {}
        for voice in VOICES:
            name = voice + "_" + "-".join(format(ord(c), "x") for c in key) + ".mp3"
            assert name == gen["clip_name"](voice, key) and len(name.encode()) <= 255
            names.add(name)
            expected = manifest.get(key, {}).get(voice)
            path = AUDIO / name
            if path.exists():
                data = path.read_bytes()
                if len(data) == expected and expected > 1000:
                    media[name] = base64.b64encode(data).decode("ascii")
            form["clips"][voice] = name
    assert len(names) == len(VOICES) * len(forms)
    info = dict(sets=sets, groups=groups)
    # Link notes to exact text/translation revisions, independent of changes to MP3 availability.
    fingerprint = digest(info)
    focus = reading_focus(groups)
    # Recompute each archived version from the exact current text. If a
    # message or cue changes, its old file must no longer authorize that set.
    def archived(through):
        subset = dict(sets=sets[:through + 1], groups=[g for g in groups if g["set"] <= through])
        cues = {g["id"]: focus[g["id"]] for g in subset["groups"][1:]}
        assert len(subset["groups"]) == 1 + through * 7 and len(cues) == through * 7
        return dict(fingerprint=digest(subset), focusFingerprint=digest(cues))

    view = read(APP / "Pashmak/Features/SessionView.swift")
    en, tr = re.search(r'prompt: preview \? L\.t\("([^"]+)", "([^"]+)"\)', view).groups()
    return dict(info, fingerprint=fingerprint, media=media, focus=focus, focusFingerprint=digest(focus),
                original=archived(4), previous=archived(8), v7Archive=archived(12),
                replies=reading_replies(groups), listening=listening_checks(groups),
                preview=dict(prompt=en, promptTR=tr), examples=practice_phrases())


def render():
    data = build_data()
    page = read(HERE / "view.tmpl")
    fonts = APP / "Pashmak/Fonts"
    for name in ("DMSerifDisplay-Regular", "NotoNaskhArabic"):
        encoded = base64.b64encode((fonts / f"{name}.ttf").read_bytes()).decode("ascii")
        license_text = read(fonts / ("OFL-" + name.split("-")[0] + ".txt"))
        assert "*/" not in license_text
        page = page.replace("@@" + name + "@@", encoded).replace("@@license-" + name + "@@", license_text)
    catalog = json.dumps(data, ensure_ascii=False, separators=(",", ":")).replace("<", "\\u003c")
    page = page.replace("@@catalog@@", catalog)
    assert "@@" not in page and "connect-src 'none'" in page
    count = sum(len(group["forms"]) for group in data["groups"])
    print(f"Review sheet: {len(data['groups'])} entries, {count} forms, "
          f"{len(data['focus'])} reading cues, {len(data['replies'])} replies, "
          f"{len(data['media'])}/{len(VOICES) * count} matching local audio files, {len(data['examples'])} written examples.")
    return page


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    output = render()
    if args.check:
        if read(TARGET) != output:
            raise SystemExit("Stale review page. Run python3 scripts/reading_review/build.py")
    else:
        TARGET.write_text(output, encoding="utf-8")
