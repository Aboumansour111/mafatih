from k50 import *
import sys
def lost(old_secs,S,th=0.5):
    B=bg(' '.join(s['arabic']+' '+s['translation'] for s in S))
    for k,s in enumerate(old_secs):
        b=bg((s.get('arabic') or '')+' '+(s.get('translation') or ''))
        if len(b)>=3 and len(b&B)/len(b)<th: print(f'  old[{k}] {len(b&B)/len(b):.2f} n={len(b)} | {(s.get("arabic") or "")[:60]} | {(s.get("translation") or "")[:160]}'.replace('\n',' / '))
