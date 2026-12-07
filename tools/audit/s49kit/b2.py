from k49 import *
L=load()
B=[('mulhaq_taawidh_ear',457),('azkar_baad_namaz',353),('ziyarat_jamie_saghira',317),('dua_salawat_wali_amr',676),('dua_aliya_mazamin',335),('dua_ism_azam_amir',51),('dua_yastashir',45),('mulhaq_c608',472),('ziyarat_niyabat',339),('munajat_moftagherin',76),('ziyarat_muslim_aqil',241),('ziyarat_masjid_boratha',287),('dua_samat',43),('ziyarat_ch_012',274),('munajat_mohebbin',74),('munajat_moridin',73),('ziyarat_baqi',201),('munajat_motieen',72),('dua_shanbe',11),('ziyarat_sar_hussein_najaf',217)]
for i,n in B:
    assert i not in('dua_kumayl','ziyarat_ashura')
    t,S=rebuild(L,i,n); print(i,n,len(S))
save(L)
