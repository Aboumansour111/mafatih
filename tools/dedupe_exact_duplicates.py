#!/usr/bin/env python3
"""Remove exact-duplicate content items (same normalized arabic+translation).

The id list below was produced by a full duplicate audit on 2026-12-06:
165 extra copies across 115 groups. Kept items and favorite migration
aliases live in lib/data/duplicate_aliases.dart. Idempotent: safe to re-run.
"""
import json
import pathlib

REMOVE = {'amals.json': ['adab_wudu_mulhaq', 'amal_007', 'amal_017', 'amal_018', 'amal_020', 'amal_022', 'amal_039', 'amal_049', 'amal_057', 'amal_066', 'amal_075', 'amal_077', 'amal_088', 'amal_089', 'amal_099', 'amal_122', 'amal_133', 'amal_142', 'amal_143', 'amal_149', 'amal_150', 'amal_162', 'amal_172', 'amal_189', 'amal_191', 'amal_199', 'amal_207', 'amal_213', 'amal_216', 'amal_adeya_baad_salat_layl', 'amal_arafah', 'amal_arbaeen_amal', 'amal_arbaein_safar', 'amal_ch_271', 'amal_ch_282', 'amal_ch_290', 'amal_ch_292', 'amal_ch_297', 'amal_ch_334', 'amal_rajab_mabath', 'amal_ramadan_shab1', 'amal_um_dawood', 'amal_um_dawud', 'dua_alam', 'dua_shifa_marad', 'ghusl_jome', 'mulhaq_ar_dua_hazin', 'mulhaq_b499', 'mulhaq_b505', 'mulhaq_b535', 'mulhaq_b563', 'mulhaq_b587', 'mulhaq_b591', 'mulhaq_b601', 'mulhaq_c560', 'mulhaq_c566', 'mulhaq_c578', 'mulhaq_c638', 'mulhaq_c648', 'mulhaq_c656', 'mulhaq_c658', 'mulhaq_c660', 'mulhaq_c666', 'mulhaq_c668', 'mulhaq_c672', 'mulhaq_c676', 'mulhaq_ch_hirz_jin', 'mulhaq_d658', 'mulhaq_d664', 'mulhaq_d670', 'mulhaq_dua_wada_ramadan', 'mulhaq_hadith_kisa', 'mulhaq_hirz_shuroor', 'mulhaq_namaz_hajat_other', 'mulhaq_namaz_usr', 'mulhaq_raf_faramoshi', 'mulhaq_ruqya_hajat_water', 'mulhaq_salawat_zarrab', 'mulhaq_taawidh_head', 'mulhaq_three_sleep', 'salawat_shaban', 'tg_MAFATIH10313_2113', 'tg_MAFATIH10313_661', 'tg_MahdiMedia5_14571', 'tg_MahdiMedia5_32731', 'tg_MahdiMedia5_36366', 'tg_MahdiMedia5_4914', 'tg_MahdiMedia5_4949', 'tg_MahdiMedia5_4986', 'tg_MahdiMedia5_5022', 'amal_076'], 'duas.json': ['amal_ruz_jome', 'amal_shab_jome', 'azkar_hifz_yamani', 'dua_arafa_hussein', 'dua_arafeh', 'dua_arbia_amir', 'dua_awza_chaharshanbe', 'dua_awza_doshanbe', 'dua_awza_panjshanbe', 'dua_awza_seshanbe', 'dua_awza_shanbe', 'dua_ch_002', 'dua_ch_019', 'dua_ch_020', 'dua_ch_024', 'dua_ch_029', 'dua_ch_031', 'dua_ch_035', 'dua_hifz_2', 'dua_jawshan_kabir', 'dua_jawshan_saghir', 'dua_jome', 'dua_jome_ghadah_rida', 'dua_mubin', 'dua_munajat_muftaqirin', 'dua_munajat_mutasim', 'dua_munajat_raghibin', 'dua_munajat_shabaniya', 'dua_munajat_zahideen', 'dua_salawat_fulk', 'dua_salawat_sajjad_seshanbe', 'dua_seshanbe_amir', 'dua_shanbe_amir', 'dua_shanbe_mafatih', 'dua_tasbih_seshanbe', 'dua_tasbih_shanbe', 'dua_tasbih_yekshanbe', 'dua_tulu_ghurub', 'dua_yekshanbe_amir', 'dua_zahra_arbia', 'dua_zahra_doshanbe', 'dua_zahra_seshanbe', 'dua_zikr_akhir_panjshanbe', 'munajat_khaifin', 'munajat_motasemin', 'munajat_muftaqirin', 'munajat_muridin', 'munajat_mutasimin', 'munajat_mutawassilin', 'munajat_mutiin', 'munajat_raghibin', 'munajat_shabaniyya', 'munajat_shakin', 'munajat_shakirin', 'munajat_taibin', 'munajat_zahidin', 'tasbihat_zahra', 'tg_MAFATIH10313_24', 'tg_MAFATIH10313_637', 'tg_MahdiMedia5_223', 'tg_MahdiMedia5_32787', 'tg_MahdiMedia5_32819', 'zekr_afzayesh_rizq_2', 'dua_qamus_sayfi'], 'ziyarat.json': ['dua_nadba_ziy', 'tg_MahdiMedia5_42757', 'ziyarat_ch_004', 'ziyarat_ch_010', 'ziyarat_ch_013', 'ziyarat_fatima_yekshanbe', 'ziyarat_rasul', 'ziyarat_sahib_zaman', 'ziyarat_sajjad_baqir_sadiq', 'ziyarat_warith_full']}

root = pathlib.Path(__file__).resolve().parent.parent
for fname, ids in REMOVE.items():
    path = root / "lib" / "data" / fname
    data = json.loads(path.read_text(encoding="utf-8"))
    kept = [x for x in data if x.get("id") not in set(ids)]
    if len(kept) != len(data):
        path.write_text(json.dumps(kept, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(fname, len(data), "->", len(kept))
    else:
        print(fname, "already clean", len(data))
