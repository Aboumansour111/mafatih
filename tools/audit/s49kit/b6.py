from k49 import *
L=load()
# azkar_masa: every translation field held the previous instruction paragraph (no real translations); title did not match (content = ERF 29 Friday-afternoon acts)
t,S=build(29); assert S[12]['translation'].startswith('و در ساعت آخر روز جمعه دعاى «سمات»')
f,it=L['azkar_masa']; backup('azkar_masa',it,'s49'); old=it['title']; on=len(it['sections'])
it['sections']=S[:12]+[note(S[12]['translation'].split('\n')[0])]; it['title']='اعمال عصر جمعه'
it['source_url']='https://erfan.ir/mafatih29/'; it['erfan_id']='29'; it.pop('note',None); it['status']='کامل — ترجمه انصاریان از عرفان'; it.pop('ترجمه_ماشینی',None)
mset('azkar_masa',title=it['title'],translation='present',addnote=f's49 task 2/3: no section had its real translation (each Persian field held the preceding instruction paragraph; older print with «بیست و هفتم:» book numbering); rebuilt verbatim from ERF 29 «{t}» up to «…دعاى «سمات»… بخواند.» ({on} → {len(it["sections"])} sections; the rest of ERF 29 is salawat_zarrab, boundary as in s5); title «{old}» → «{it["title"]}» (content is the Friday-afternoon acts, nothing about maghrib); placeholder note removed; backup docs/audit/replaced/azkar_masa.s49.json')
# ziyarat_sayyid_muhammad: ERF 308 + the Askariyyin farewell (ERF 981) glued on, translation of 308's Arabic missing
t1,S1=build(308); t2,S2=build(981)
f,it=L['ziyarat_sayyid_muhammad']; backup('ziyarat_sayyid_muhammad',it,'s49'); on=len(it['sections'])
it['sections']=S1; it['source_url']='https://erfan.ir/mafatih308/'; it['erfan_id']='308'; it.pop('note',None); it['status']='کامل — ترجمه انصاریان از عرفان'; it.pop('ترجمه_ماشینی',None)
mset('ziyarat_sayyid_muhammad',translation='present',addnote=f's49 task 1/2: the Arabic «هذا مرقد…» had no translation (field held the first line of the Askariyyin farewell) and the farewell itself (ERF 981, a different text) was glued on; rebuilt verbatim from ERF 308 «{t1}» ({on} → {len(S1)} sections); the farewell is now its own item ziyarat_wada_askariyain (ERF 981, verbatim); placeholder note removed; backup docs/audit/replaced/ziyarat_sayyid_muhammad.s49.json')
sub='ائمه'
i='ziyarat_wada_askariyain'; assert i not in L
L[i]=('ziyarat',{'id':i,'title':'زیارت وداع امامین عسکریین (ع)','category':'ziyarat','subcategory':sub,'source':'عرفان / ترجمه انصاریان (مفاتیح الجنان)','source_url':'https://erfan.ir/mafatih981/','erfan_id':'981','status':'کامل — ترجمه انصاریان از عرفان','sections':S2})
madd(['ziyarat',i,'زیارت وداع امامین عسکریین (ع)','ziyarat','ERF','https://erfan.ir/mafatih981/','100','ok','present','Hark s49',f's49: split out of ziyarat_sayyid_muhammad (where it was glued on after the Sayyid Muhammad text, with its first line in the wrong field); ERF 981 «{t2}» verbatim ({len(S2)} sections); not elsewhere in the app'])
save(L); print(len(L),sub)
