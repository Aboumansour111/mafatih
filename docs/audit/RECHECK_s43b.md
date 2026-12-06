# s43b — review of live rows with match 90–99% (2026-12-06)
Scope: the 308 live rows whose manifest match_percent was 90–99 before s43a (none overlapped the s42h <90 set).
Method: caches rebuilt (erfan 1004 pages, TG MAFATIH10313 3065 posts + MahdiMedia5 47083 posts, yamani 49, Sahifa 550 pages, rebuild/src snapshots);
4-gram coverage with plain and «و»-joined tokens; every uncovered segment re-checked space-insensitively (with 2 words of context) against the row's top sources.
Result (RECHECK_s43b.csv):
- 271 rows: fully explained by spacing / ZWNJ / joined «و»; 19 rows: 1–3 words of spelling variants (hamza, ی/ا) only.
- 17 rows checked by hand: bracketed variants, headings, translation lines, owner-approved notes, Sahifa PDF text layer, the MAFATIH10313/129 reply-preview cache quirk → no text difference.
- 1 real finding (owner decision): dua_ayat_baad_fariza sec 44 (صلاة الغنية) contains corrupted «ث对被» (= «ثُمَّ») and is an abridged summary
  (verse elided with «…», AI Persian) of MahdiMedia5/2000 (Arabic) / MAFATIH10313/3122 (Persian). A separate item dua_salat_ghaniya exists.
No content changed in this batch.
