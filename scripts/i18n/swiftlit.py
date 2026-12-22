"""Minimal Swift source scanner: string literals (with \\( ) interpolation) and call arguments."""
import re

ARABIC = re.compile(r'[\u0600-\u06FF]')


def read_literal(s, i):
    """s[i] == '"'. Returns (source_text_inside_quotes, end_index_after_closing_quote).
    Handles escapes and nested interpolation. Multi-line literals are not supported."""
    assert s[i] == '"'
    if s.startswith('"""', i):
        raise ValueError('multi-line literal at %d' % i)
    j = i + 1
    out = []
    while j < len(s):
        c = s[j]
        if c == '\\':
            if s[j + 1] == '(':
                # interpolation: copy until matching paren, honoring nested literals
                depth = 0
                k = j + 1
                while True:
                    ch = s[k]
                    if ch == '(':
                        depth += 1
                    elif ch == ')':
                        depth -= 1
                        if depth == 0:
                            break
                    elif ch == '"':
                        _, k2 = read_literal(s, k)
                        k = k2 - 1
                    k += 1
                out.append(s[j:k + 1])
                j = k + 1
                continue
            out.append(s[j:j + 2])
            j += 2
            continue
        if c == '"':
            return ''.join(out), j + 1
        if c == '\n':
            raise ValueError('newline in literal at %d' % i)
        out.append(c)
        j += 1
    raise ValueError('unterminated literal at %d' % i)


def skip_ws(s, i):
    while i < len(s) and s[i] in ' \t\r\n':
        i += 1
    return i


def call_args(s, i):
    """s[i] == '('. Returns (list of (label or None, raw_arg_source), end index after ')')."""
    assert s[i] == '('
    args = []
    depth = 0
    start = i + 1
    j = i
    while j < len(s):
        c = s[j]
        if c == '"':
            _, j = read_literal(s, j)
            continue
        if c in '([{':
            depth += 1
        elif c in ')]}':
            depth -= 1
            if depth == 0:
                args.append(s[start:j])
                break
        elif c == ',' and depth == 1:
            args.append(s[start:j])
            start = j + 1
        elif s.startswith('//', j):
            j = s.index('\n', j)
            continue
        j += 1
    parsed = []
    for a in args:
        a = a.strip()
        m = re.match(r'^([A-Za-z_][A-Za-z0-9_]*)\s*:\s*(.*)$', a, re.S)
        if m and not a.startswith('"'):
            parsed.append((m.group(1), m.group(2).strip()))
        else:
            parsed.append((None, a))
    return parsed, j + 1


def literal_value(arg):
    """If arg is exactly one string literal, return its inner source, else None."""
    arg = arg.strip()
    if not arg.startswith('"'):
        return None
    try:
        text, end = read_literal(arg, 0)
    except ValueError:
        return None
    return text if arg[end:].strip() == '' else None
