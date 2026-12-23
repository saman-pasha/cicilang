"""st.py ID=state:why ... -- sets items in status.json beside it"""
import json, os, sys
p = os.path.dirname(os.path.abspath(__file__)) + '/status.json'; d = json.load(open(p)) if os.path.isfile(p) else {}
for a in sys.argv[1:]:
    ids, r = a.split('=', 1); s, _, w = r.partition(':')
    for i in ids.split(','): d[i] = {'s': s, 'why': w}
json.dump(dict(sorted(d.items(), key=lambda x: int(x[0][1:]))), open(p, 'w'), indent=1)
from collections import Counter; print(Counter(v['s'] for v in d.values()))
