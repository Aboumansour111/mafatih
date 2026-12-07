"""s52 batch 2 — QUESTIONS_s50 Q3 = الف (owner 2026-12-07 12:53): khawas_surahs rebuilt verbatim as the erfan chapter (ERF 534–577) in book order with page titles as heading lines, like ziyarat_kazemain.
Book order (the chapter's «چهل امر» ordinals in the old copy): the six chapter pages erfan numbers outside 534–577 (735 ششم, 736 بندهٔ فراری, 737 چهاردهم, 738 پانزدهم, 598 هفدهم, 600 سی‌وهفتم) sit at their book places, as 969/971/972 did in ziyarat_kazemain; none of them has an item of its own, so leaving them out would drop text found nowhere else in the app."""
import sys; sys.path.insert(0,'/workspace/work/mafatih-audit/tools/audit/s50kit')
from k50 import *
from lost import lost
P=[534,535,536,537,735,538,539,540,541,736,542,543,544,737,738,545,598]+list(range(546,573))+[600]+list(range(573,578))
L=load(); old=[dict(s) for s in L['khawas_surahs'][1]['sections']]
S,info,keep=rebuild_chapter(L,'khawas_surahs',P,'older print of the whole erfan «خواص بعضی سوره و آیات و غیره» chapter (only 0.64 of its text on erfan; wording/ordinal headings of the old print)',tag='s52')
L['khawas_surahs'][1]['source']='عرفان / ترجمه انصاریان (مفاتیح الجنان)'
mset('khawas_surahs',addnote='s52: owner answer to QUESTIONS_s50 Q3 = الف (2026-12-07 12:53); the 6 chapter pages erfan numbers outside 534–577 (735, 736, 737, 738, 598, 600) are placed at their book positions (no separate items exist for them); separate per-page items (sub-items) kept unchanged')
print(len(S),round(keep,2),check(S)); lost(old,S)
save(L)
