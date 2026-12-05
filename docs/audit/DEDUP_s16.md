# Duplicate removal — session s16 (Hark s16, owner rules of 2026-12-05)

Owner rules: delete X in favour of keeper K only if (1) same text/title, (2) normalized Arabic of X == K or K ⊇ X, (3) X has no
translation/intro/section K lacks (else merge verbatim or mark review), (4) keeper = ok/fixed with real source_url, fuller text,
better translation; protected items never deleted. Identical text under different unrelated titles = mislabeled → rebuild from
the correct source, not delete. Near-duplicates: delete only if differences are diacritics/spacing/ZWNJ/punctuation.
Protected (untouched): dua_kumayl, ziyarat_ashura, amal_ruz_jome, amal_shab_jome, dua_jome_mafatih, dua_jome,
dua_jome_ghadah_rida, dua_tasbih_jome, dua_tasbih_panjshanbe, ziyarat_wareth, ziyarat_warith_full, ziyarat_sajjad_baqir_sadiq,
ziyarat_sajjad_baqir_sadiq_seshanbe.

## Batch 1 — munajat fix (mislabeled-identical group, cluster 1 of DUPLICATES_s15)

The five items below all held the same 8007-char text (the miscellaneous munajat compilation of ERF 514 «ادعیه و مناجات‌های
الوسائل الی المسائل»: مناجات سفر، طلب روزی، استعاذه، توبه، حج، کشف ظلم، شکر، حوائج، احجبهٔ ائمه…), i.e. none of them had the
munajat its title names. Each was rebuilt verbatim (Arabic + Ansarian translation, whole page incl. heading and basmala) from
its own Munajat Khamsa Ashar page on erfan.ir; status fixed; old item saved in docs/audit/replaced/<id>.json.

| id | title | source | sections |
|---|---|---|---|
| dua_munajat_shakin | مناجات الشاکین | https://erfan.ir/mafatih67/ (المناجاة الثانية) | 5 |
| dua_munajat_raghibin | مناجات الراغبین | https://erfan.ir/mafatih70/ (المناجاة الخامسة) | 5 |
| munajat_mutawassilin | مناجات متوسلین | https://erfan.ir/mafatih75/ (المناجاة العاشرة) | 3 |
| dua_munajat_muftaqirin | مناجات المفتقرین | https://erfan.ir/mafatih76/ (المناجاة الحادية عشرة) | 6 |
| dua_munajat_mutasim | مناجات المعتصمین | https://erfan.ir/mafatih79/ (المناجاة الرابعة عشرة) | 4 |

Checks: erfspec skeleton coverage 1.000, chk.py --whole (nothing skipped at page head/tail), manifest 1960×11, diff only these rows.
Note for the owner: 13 of the 30 sections of the replaced 8007-char text (مناجات طلب حج، کشف ظلم (part 2)، طلب حوائج،
«دعای پرده نگهدار»، احجبهٔ امام صادق/کاظم/جواد، fragment «بیستم: از کتاب تعبیر الرؤیا…») exist in no other item; they are kept
only in docs/audit/replaced/*.json. They can be added back as a correctly titled item (ERF 514 and the following pages) on request.
Each rebuilt item now repeats an existing correctly sourced item (e.g. munajat_raghebin ERF 70, munajat_motavasselin ERF 75,
munajat_moftagherin ERF 76) — candidates for a later dedup decision.
