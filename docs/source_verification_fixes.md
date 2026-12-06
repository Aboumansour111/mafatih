# Source verification fixes (2026-12-06)

- dua_rizq: removed wrong telegram_link t.me/MAFATIH10313/70 (post text matches dua_afzayesh_rizq, not this item; item source is erfan).
- Flagged, not deleted: amal_eid_fitr is a truncated excerpt duplicating the start of amal_145 (erfan mafatih150, 25% coverage).
- Flagged: tg_MAFATIH10313_88 Arabic truncates mid-dua at «وَ» in both post and app while translation continues; needs completion from another source.
- Most major_diff telegram items are app compilations/full texts where the linked post is part 1 or an excerpt; content kept, link retained as origin.
- tg_MAFATIH10313_182: fixed «امهدی» -> «المهدي» per source post.
- Corrupted replacement characters reported in 5 posts were in fetched post rendering, not in app data (verified: no U+FFFD in app JSONs).
