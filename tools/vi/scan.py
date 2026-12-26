import re,json,glob,collections
import os; os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../app/Madeira'))
cat=json.load(open('Localizable.xcstrings'))['strings']
S=r'"((?:[^"\\\n]|\\.)*)"'
direct=re.compile(r'\b(?:Text|Button|Label|Toggle|Section|Picker|TextField|SecureField|Menu|NavigationLink|LabeledContent|ProgressView|Link|DisclosureGroup|Stepper|\.navigationTitle|\.alert|\.confirmationDialog|\.accessibilityLabel)\(\s*'+S)
indirect=re.compile(r'\b(title|subtitle|detail|message|label|footer|header|caption|blurb|note|help|text|name|summary|hint)\s*(?::|=|\+=)\s*'+S)
ret=re.compile(r'(?:return|case [^:\n]+:|\?)\s*'+S)
def eng(s):return re.search(r'[A-Za-z]{2,}',s) and (' ' in s or s[0].isupper()) and not re.match(r'^[a-z0-9_.\-/]+$',s)
res={k:collections.OrderedDict() for k in ('direct','indirect','ret')}
per=collections.Counter()
for f in sorted(glob.glob('*.swift')):
    if 'Test' in f or 'generated' in f: continue
    for line in open(f):
        if line.lstrip().startswith('//') or re.search(r'\b(log|print|NSLog|LogStore)\b',line,re.I): continue
        for name,rx in (('direct',direct),('indirect',indirect),('ret',ret)):
            for m in rx.finditer(line):
                s=m.groups()[-1]
                if eng(s) and s not in cat and s not in res[name]: res[name][s]=f; per[name,f]+=1
for k,v in res.items():
    print(k,len(v),'nội suy:',sum('\\(' in s for s in v))
json.dump(res,open('../../tools/vi/scan.json','w'),ensure_ascii=False)
