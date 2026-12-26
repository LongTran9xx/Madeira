#!/usr/bin/env python3
"""Nạp tools/vi/vi.json (English -> Tiếng Việt) vào Localizable.xcstrings, ghi phần còn lại ra remaining.json."""
import json, os, re
here = os.path.dirname(os.path.abspath(__file__))
cat = os.path.join(here, '../../app/Madeira/Localizable.xcstrings')
data = json.load(open(cat, encoding='utf-8'))
vi = json.load(open(os.path.join(here, 'vi.json'), encoding='utf-8'))
spec = re.compile(r'%(?:\d+\$)?(?:lld|ld|d|@|f|\.\d+f)')
kinds = lambda s: sorted(re.sub(r'\d+\$', '', x) for x in spec.findall(s))
for key, text in vi.items():
    data['strings'].setdefault(key, {})  # thêm key còn thiếu (chữ hiển thị qua LocalizedStringKey)
    if kinds(key) != kinds(text): print('sai tham số:', key); continue
    data['strings'][key].setdefault('localizations', {})['vi'] = {'stringUnit': {'state': 'translated', 'value': text}}
json.dump(data, open(cat, 'w', encoding='utf-8'), ensure_ascii=False, indent=2, separators=(',', ': '))
rest = {k: '' for k, v in data['strings'].items() if 'vi' not in v.get('localizations', {})}
json.dump(rest, open(os.path.join(here, 'remaining.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('đã dịch', len(data['strings']) - len(rest), '/', len(data['strings']))
