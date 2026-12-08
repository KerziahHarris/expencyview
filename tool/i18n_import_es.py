"""Merges translated key = text files into lib/strings_es.dart."""
import re, sys, os
root = sys.argv[1]; files = sys.argv[2:]
src = open(os.path.join(root, 'lib/strings.dart')).read()
LIT = r"'((?:[^'\\]|\\.)*)'"
en = {m.group(1): m.group(2) for m in re.finditer(r"_[tf]\(\s*'(\w+)',\s*" + LIT, src)}
es_path = os.path.join(root, 'lib/strings_es.dart')
existing = dict(re.findall(r"^  '(\w+)': " + LIT + ",$", open(es_path).read(), re.M)) if os.path.exists(es_path) else {}
es = dict(existing)
problems = []
for f in files:
    for line in open(f, encoding='utf-8').read().split('\n'):
        if not line.strip() or line.startswith('#') or ' = ' not in line:
            continue
        key, text = line.split(' = ', 1)
        key = key.strip()
        if key.startswith('learn'):
            continue  # Learn is hidden in Spanish
        if key not in en:
            problems.append(f'unknown key {key}'); continue
        ph_en = sorted(set(re.findall(r'\{(\w+)\}', en[key])))
        ph_es = sorted(set(re.findall(r'\{(\w+)\}', text)))
        if ph_en != ph_es:
            problems.append(f'placeholders differ {key}: {ph_en} vs {ph_es}'); continue
        # File text: "\n" means newline; store as Dart source escapes.
        t = text.replace('\\', '\\\\').replace('\\\\n', '\\n').replace("'", "\\'").replace('$', '\\$')
        es[key] = t
order = list(en)
lines = ['/// Mexican Spanish, keyed by the names in strings.dart.',
         '/// Values with {placeholders} must keep them unchanged. Missing keys',
         '/// fall back to English.', 'library;', '', 'const esStrings = <String, String>{']
for k in order:
    if k in es:
        lines.append(f"  '{k}': '{es[k]}',")
lines.append('};')
open(es_path, 'w').write('\n'.join(lines) + '\n')
missing = [k for k in order if k not in es and not k.startswith('learn')]
print(len(es), 'translated;', len(missing), 'still English (non-Learn)')
print('\n'.join(problems) or 'no problems')
print('missing sample:', missing[:8])
