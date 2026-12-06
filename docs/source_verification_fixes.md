# Source verification fixes (2026-12-06)

- dua_rizq: removed wrong telegram_link t.me/MAFATIH10313/70 (post text matches dua_afzayesh_rizq, not this item; item source is erfan).
- Flagged, not deleted: amal_eid_fitr is a truncated excerpt duplicating the start of amal_145 (erfan mafatih150, 25% coverage).
- Flagged: tg_MAFATIH10313_88 Arabic truncates mid-dua at «وَ» in both post and app while translation continues; needs completion from another source.
- Most major_diff telegram items are app compilations/full texts where the linked post is part 1 or an excerpt; content kept, link retained as origin.
- tg_MAFATIH10313_182: fixed «امهدی» -> «المهدي» per source post.
- Corrupted replacement characters reported in 5 posts were in fetched post rendering, not in app data (verified: no U+FFFD in app JSONs).

## Final pass (2026-12-07)

- Telegram major/minor diffs (93) re-fetched and resolved: 70 resolved_verified
  (continuation posts / canonical sources), 22 fixed in data, dua_musa spliced
  sections replaced, dua_tahsin_ahmad verified verbatim vs yamani13 tahasant.
- tg_MAFATIH10313_88 (Arafah supplement) completed from source post.
- amal_eid_fitr deleted (byte-identical prefix of amal_145); alias
  amal:amal_eid_fitr -> amal:amal_145 added for favorites migration.
- erfan: all 501 URL-linked items fetched (incl. retry of 429 failures);
  only amal_102 (mafatih126) still returns no body text. Concrete fixes
  applied (titles, insertions, appends, word fixes); remaining major_diff
  are mostly excerpts/windows of longer erfan pages or compilations, logged
  per item in the verification CSV.
- yamani13 retries (zekr/tahasant/noor) fetched: minor_diff (app additions).
- No-link/channel-only items (284) checked vs book OCR + web: 32 verified,
  57 minor, 110 major (mostly chapter-slice composites / title mismatches /
  empty-Arabic placeholders), 85 unverified_no_source. Generic split/hide
  recommendations NOT applied pending owner decision.
- Final report: mafatih-source-verification.csv (1,686 rows after deletion).
