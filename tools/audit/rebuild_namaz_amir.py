import sys,json,shutil,re
sys.path.insert(0,"tools/audit")
src=open('tools/audit/addsec.py').read()
exec(src[:src.index('sp = json.load')])  # skel, cut
t=open('docs/audit/cache/erfan/23.txt',encoding='utf-8').read()
cur=t.find('پس‌ازاین')  # start
def C(a,b):
    global cur
    s,cur=cut(t,(a,b),cur); return s
new=[]
new.append({'arabic':'','translation':C('پس‌ازاین تسبیح','دعا کند و بگوید:')})
ar=C('يَا مَنْ عَفَا','أَمْ تَقُولُ لَا'); fa=C('ای آن‌که از بدی‌ها','یا می‌گویی نه'); new.append({'arabic':ar,'translation':fa})
ar=C('فَإنْ قُلْتَ','وَأَنَا الْمَرْحُومُ'); fa=C('اگر بگویی: نه','مورد رحمت قرار گرفتم'); new.append({'arabic':ar,'translation':fa})
ar=C('يَا مُتَرَحِّمُ يَا مُتَرَئِّفُ','بَيْنَ مَا رَجَوْتُ'); fa=C('ای خدای مهربان','جدایی مینداز'); new.append({'arabic':ar,'translation':fa})
arE=C('يَا مُتَرَحِّماً لِى','الْإِحَاطَةِ بِى'); arF=C('اللّٰهُمَّ بِمُحَمَّدٍ سَيِّدِى','عَلَىٰ كُلِّ شَىْءٍ قَدِيرٌ'); faE=C('ای مهرورز بر من','پناهم ده'); faF=C('خدایا! به‌حق محمّد','تو بر هر کاری توانایی')
new.append({'arabic':arE,'translation':faE}); new.append({'arabic':arF,'translation':faF})
new.append({'arabic':'','translation':C('پس‌ازآن، حضرت فرمود','اگر پس از نماز بگوید:')})
for x in new: print('AR:',x['arabic'][:60],'...',x['arabic'][-40:],'\nFA:',x['translation'][:50],'...',x['translation'][-40:],'\n')
if '--apply' in sys.argv:
    p='native/app/src/main/assets/data/duas.json'; items=json.load(open(p,encoding='utf-8'))
    it=[i for i in items if i['id']=='namaz_amir'][0]
    assert it['sections'][2]['arabic'].startswith('وَ أَنَا الْمَسْعُودُ')
    it['sections'][2:3]=new
    open(p,'w',encoding='utf-8').write(json.dumps(items,ensure_ascii=False,indent=2)+'\n'); shutil.copy(p,'lib/data/duas.json'); print('applied')
