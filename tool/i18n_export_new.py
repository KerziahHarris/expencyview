"""Writes every key in lib/strings.dart that has no Spanish yet (not in
strings_en.txt and not in lib/strings_es.dart) to strings_en_new.txt."""
import re, sys, os
root = sys.argv[1]
src = open(os.path.join(root, 'lib/strings.dart')).read()
old = set(re.findall(r'^(\w+) = ', open(os.path.join(root, 'strings_en.txt')).read(), re.M))
old |= set(re.findall(r"^  '(\w+)': ", open(os.path.join(root, 'lib/strings_es.dart')).read(), re.M))
LIT = r"'((?:[^'\\]|\\.)*)'"
out = ['# ExpencyView UI text added after the first file (English). Format: key = text',
       '# Translate only the text after "=". Keep {placeholders} as they are.',
       '# "\\n" means a line break.',
       '# Target: simple Mexican Spanish (es-MX), plain everyday words.',
       '# Return the same file with the text translated: same keys, same order.', '']
for m in re.finditer(r"(?:// ---- (.+?) ----)|_[tf]\(\s*'(\w+)',\s*" + LIT, src):
    if m.group(1):
        out.append(f'\n## {m.group(1)}')
    elif m.group(2) not in old:
        t = m.group(3).replace("\\'", "'").replace('\\$', '$')
        out.append(f'{m.group(2)} = {t}')
# drop empty sections
text = '\n'.join(out) + '\n'
while True:
    t2 = re.sub(r'\n\n## [^\n]+\n(?=\n## |\Z)', '\n', text)
    if t2 == text: break
    text = t2
text = re.sub(r'\n{3,}', '\n\n', text)
open(os.path.join(root, 'strings_en_new.txt'), 'w').write(text)
print(sum(1 for l in text.splitlines() if ' = ' in l and not l.startswith('#')), 'new keys')
