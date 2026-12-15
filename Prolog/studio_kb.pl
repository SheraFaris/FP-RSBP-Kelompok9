% --- 1. TAKSONOMI ALAT MUSIK & PERANGKAT PENDUKUNG ---
% alat_musik(NamaEntitas, KategoriSumberBunyi, CaraMain)
alat_musik(gitar_elektrik, elektrofon, petik).
alat_musik(bass_elektrik, elektrofon, petik).
alat_musik(keyboard_digital, elektrofon, tekan).
alat_musik(synthesizer_analog, elektrofon, tekan).
alat_musik(gitar_akustik, kordofon, petik).
alat_musik(biola, kordofon, gesek).
alat_musik(cello, kordofon, gesek).
alat_musik(seruling_bambu, aerofon, tiup).
alat_musik(saksofon_alto, aerofon, tiup).
alat_musik(terompet, aerofon, tiup).
alat_musik(drum_akustik, membranofon, pukul).
alat_musik(kendang_jawa, membranofon, pukul).
alat_musik(rebana, membranofon, pukul).
alat_musik(angklung_sunda, idiofon, goyang).
alat_musik(kolintang, idiofon, pukul).
alat_musik(marakas, idiofon, goyang).
% --- tambahan data sampel sintetis ---
alat_musik(ukulele, kordofon, petik).
alat_musik(piano_akustik, kordofon, tekan).
alat_musik(harp, kordofon, petik).
alat_musik(harmonika, aerofon, tiup).
alat_musik(recorder, aerofon, tiup).
alat_musik(trombon, aerofon, tiup).
alat_musik(cajon, idiofon, pukul).

% perangkat_pendukung(NamaPerangkat, JenisPerangkat)
perangkat_pendukung(amplifier_studio, amplifier).
perangkat_pendukung(kabel_jack, kabel_audio).
perangkat_pendukung(adaptor_daya, adaptor_daya).

% --- 1B. HIERARKI KELAS (gaya rule-based: fakta subkelas + rule rekursif) ---
% kelas(NamaKelas)
kelas(entitas_studio).
kelas(alat_musik).
kelas(idiofon).
kelas(aerofon).
kelas(kordofon).
kelas(membranofon).
kelas(elektrofon).
kelas(alat_petik).
kelas(alat_tiup).
kelas(alat_gesek).
kelas(alat_pukul).
kelas(alat_tekan).
kelas(alat_goyang).
kelas(perangkat_pendukung).
kelas(amplifier).
kelas(kabel_audio).
kelas(adaptor_daya).
kelas(pengguna_studio).
kelas(anggota_pemula).
kelas(anggota_menengah).
kelas(anggota_mahir).
kelas(teknisi_studio).
kelas(catatan_kondisi).
kelas(catatan_servis).
kelas(izin_khusus).

% subkelas(Subkelas, Superkelas)
subkelas(alat_musik, entitas_studio).
subkelas(idiofon, alat_musik).
subkelas(aerofon, alat_musik).
subkelas(kordofon, alat_musik).
subkelas(membranofon, alat_musik).
subkelas(elektrofon, alat_musik).
subkelas(alat_petik, alat_musik).
subkelas(alat_tiup, alat_musik).
subkelas(alat_gesek, alat_musik).
subkelas(alat_pukul, alat_musik).
subkelas(alat_tekan, alat_musik).
subkelas(alat_goyang, alat_musik).
subkelas(perangkat_pendukung, entitas_studio).
subkelas(amplifier, perangkat_pendukung).
subkelas(kabel_audio, perangkat_pendukung).
subkelas(adaptor_daya, perangkat_pendukung).
subkelas(pengguna_studio, entitas_studio).
subkelas(anggota_pemula, pengguna_studio).
subkelas(anggota_menengah, pengguna_studio).
subkelas(anggota_mahir, pengguna_studio).
subkelas(teknisi_studio, pengguna_studio).
subkelas(catatan_kondisi, entitas_studio).
subkelas(catatan_servis, catatan_kondisi).
subkelas(izin_khusus, catatan_kondisi).

% instansi(Individu, KelasLangsung) -> diturunkan dari fakta, bukan diduplikasi
instansi(Alat, Kategori) :-
    alat_musik(Alat, Kategori, _).
instansi(Alat, KelasCaraMain) :-
    alat_musik(Alat, _, Cara),
    kelas_cara_main(Cara, KelasCaraMain).
instansi(Perangkat, Jenis) :-
    perangkat_pendukung(Perangkat, Jenis).
instansi(Nama, KelasLevel) :-
    anggota(Nama, Level),
    kelas_level_anggota(Level, KelasLevel).
instansi(Nama, teknisi_studio) :-
    teknisi_studio(Nama).
instansi(Catatan, Jenis) :-
    catatan_kondisi(Catatan, Jenis, _).

% pemetaan cara main -> kelas cara main
kelas_cara_main(petik, alat_petik).
kelas_cara_main(tiup, alat_tiup).
kelas_cara_main(gesek, alat_gesek).
kelas_cara_main(pukul, alat_pukul).
kelas_cara_main(tekan, alat_tekan).
kelas_cara_main(goyang, alat_goyang).

% pemetaan level -> kelas anggota
kelas_level_anggota(1, anggota_pemula).
kelas_level_anggota(2, anggota_menengah).
kelas_level_anggota(3, anggota_mahir).

% turunan_dari(KelasTurunan, KelasLeluhur) -> transitif (padanan IS_A*0.. di Neo4j)
turunan_dari(X, Y) :- subkelas(X, Y).
turunan_dari(X, Y) :- subkelas(X, Z), turunan_dari(Z, Y).

% termasuk_kelas(Individu, Kelas) -> individu termasuk kelas ybs. atau leluhurnya
% Catatan: bisa memberi jawaban ganda bila ada >1 jalur (multiple inheritance);
% pakai semua_kelas/2 untuk daftar yang unik.
termasuk_kelas(X, Kelas) :-
    instansi(X, Kelas).
termasuk_kelas(X, Kelas) :-
    instansi(X, Sub),
    turunan_dari(Sub, Kelas).

% semua_kelas(Individu, DaftarKelasUnik) -> semua kelas (langsung + leluhur), terurut & unik
semua_kelas(X, KelasUnik) :-
    setof(K, termasuk_kelas(X, K), KelasUnik).

% --- 2. FUNGSI MUSIKAL, KEBUTUHAN DAYA & SPEAKER INTERNAL ---
% fungsi_musik(Entitas, Fungsi) -> melodis, harmonis, ritmis
fungsi_musik(gitar_elektrik, harmonis).
fungsi_musik(bass_elektrik, harmonis).
fungsi_musik(keyboard_digital, harmonis).
fungsi_musik(synthesizer_analog, melodis).
fungsi_musik(gitar_akustik, harmonis).
fungsi_musik(biola, melodis).
fungsi_musik(cello, harmonis).
fungsi_musik(seruling_bambu, melodis).
fungsi_musik(saksofon_alto, melodis).
fungsi_musik(terompet, melodis).
fungsi_musik(drum_akustik, ritmis).
fungsi_musik(kendang_jawa, ritmis).
fungsi_musik(rebana, ritmis).
fungsi_musik(angklung_sunda, melodis).
fungsi_musik(kolintang, melodis).
fungsi_musik(marakas, ritmis).
fungsi_musik(ukulele, harmonis).
fungsi_musik(piano_akustik, harmonis).
fungsi_musik(harp, harmonis).
fungsi_musik(harmonika, melodis).
fungsi_musik(recorder, melodis).
fungsi_musik(trombon, melodis).
fungsi_musik(cajon, ritmis).

% butuh_daya_listrik(Entitas, Status) -> ya / tidak
butuh_daya_listrik(gitar_elektrik, tidak).
butuh_daya_listrik(bass_elektrik, tidak).
butuh_daya_listrik(keyboard_digital, ya).
butuh_daya_listrik(synthesizer_analog, ya).
butuh_daya_listrik(gitar_akustik, tidak).
butuh_daya_listrik(biola, tidak).
butuh_daya_listrik(cello, tidak).
butuh_daya_listrik(seruling_bambu, tidak).
butuh_daya_listrik(saksofon_alto, tidak).
butuh_daya_listrik(terompet, tidak).
butuh_daya_listrik(drum_akustik, tidak).
butuh_daya_listrik(kendang_jawa, tidak).
butuh_daya_listrik(rebana, tidak).
butuh_daya_listrik(angklung_sunda, tidak).
butuh_daya_listrik(kolintang, tidak).
butuh_daya_listrik(marakas, tidak).
butuh_daya_listrik(ukulele, tidak).
butuh_daya_listrik(piano_akustik, tidak).
butuh_daya_listrik(harp, tidak).
butuh_daya_listrik(harmonika, tidak).
butuh_daya_listrik(recorder, tidak).
butuh_daya_listrik(trombon, tidak).
butuh_daya_listrik(cajon, tidak).

% speaker_internal(Entitas) -> memiliki speaker bawaan
speaker_internal(keyboard_digital).

% --- 3. RELASI KEBUTUHAN, KOMPATIBILITAS & TINGKATAN ---
% butuh_perangkat_langsung(AlatOrKategori, Perangkat)
butuh_perangkat_langsung(elektrofon, kabel_jack).
butuh_perangkat_langsung(gitar_elektrik, amplifier_studio).
butuh_perangkat_langsung(bass_elektrik, amplifier_studio).
butuh_perangkat_langsung(synthesizer_analog, amplifier_studio).

% kompatibel_bersama_fakta(EntitasA, EntitasB) -> akan dibuat simetris lewat rule
kompatibel_bersama_fakta(drum_akustik, bass_elektrik).
kompatibel_bersama_fakta(gitar_elektrik, keyboard_digital).
kompatibel_bersama_fakta(angklung_sunda, kendang_jawa).
kompatibel_bersama_fakta(biola, gitar_akustik).
kompatibel_bersama_fakta(piano_akustik, cello).
kompatibel_bersama_fakta(cajon, kendang_jawa).

% tingkatan_lanjutan_langsung(AlatLanjutan, AlatDasar) -> akan dibuat rekursif_transitif
tingkatan_lanjutan_langsung(gitar_elektrik, gitar_akustik).
tingkatan_lanjutan_langsung(bass_elektrik, gitar_elektrik).
tingkatan_lanjutan_langsung(synthesizer_analog, keyboard_digital).
tingkatan_lanjutan_langsung(cello, biola).

% --- 4. PENGGUNA, LEVEL KEAHLIAN, KONDISI & IZIN ---
% anggota(Nama, Level) -> 1: pemula, 2: menengah, 3: mahir
anggota(budi, 1).
anggota(siti, 2).
anggota(raka, 3).

% teknisi_studio(Nama) -> pengguna dengan peran teknisi studio
teknisi_studio(dewi).

% pengguna_studio(Nama) -> seluruh pengguna studio (anggota + teknisi)
pengguna_studio(Nama) :- anggota(Nama, _).
pengguna_studio(Nama) :- teknisi_studio(Nama).

% level_minimal(AlatMusik, LevelMinimal)
level_minimal(gitar_akustik, 1).
level_minimal(angklung_sunda, 1).
level_minimal(rebana, 1).
level_minimal(gitar_elektrik, 2).
level_minimal(keyboard_digital, 2).
level_minimal(kendang_jawa, 2).
level_minimal(bass_elektrik, 2).
level_minimal(biola, 2).
level_minimal(saksofon_alto, 2).
level_minimal(terompet, 2).
level_minimal(drum_akustik, 2).
level_minimal(kolintang, 2).
level_minimal(marakas, 1).
level_minimal(seruling_bambu, 1).
level_minimal(cello, 3).
level_minimal(synthesizer_analog, 3).
level_minimal(ukulele, 1).
level_minimal(harmonika, 1).
level_minimal(recorder, 1).
level_minimal(cajon, 1).
level_minimal(piano_akustik, 2).
level_minimal(trombon, 2).
level_minimal(harp, 3).

% --- 5. CATATAN KONDISI (ENTITAS) ---
% catatan_kondisi(IdCatatan, Jenis, Subjek) -> jenis: catatan_servis | izin_khusus
catatan_kondisi(catatan_servis_gitar_akustik, catatan_servis, gitar_akustik).
catatan_kondisi(catatan_servis_gitar_elektrik, catatan_servis, gitar_elektrik).
catatan_kondisi(catatan_servis_keyboard_digital, catatan_servis, keyboard_digital).
catatan_kondisi(catatan_servis_drum_akustik, catatan_servis, drum_akustik).
catatan_kondisi(catatan_servis_angklung_sunda, catatan_servis, angklung_sunda).
catatan_kondisi(catatan_servis_biola, catatan_servis, biola).
catatan_kondisi(catatan_servis_bass_elektrik, catatan_servis, bass_elektrik).
catatan_kondisi(catatan_servis_kendang_jawa, catatan_servis, kendang_jawa).
catatan_kondisi(catatan_servis_ukulele, catatan_servis, ukulele).
catatan_kondisi(catatan_servis_piano_akustik, catatan_servis, piano_akustik).
catatan_kondisi(catatan_servis_cajon, catatan_servis, cajon).
catatan_kondisi(izin_khusus_synthesizer_analog, izin_khusus, synthesizer_analog).
catatan_kondisi(izin_khusus_cello, izin_khusus, cello).

% memiliki_catatan_kondisi(Subjek, IdCatatan) -> relasi alat/pengguna memiliki catatan kondisi
memiliki_catatan_kondisi(Subjek, Catatan) :-
    catatan_kondisi(Catatan, _, Subjek).

% izin_khusus(Subjek) -> ada izin khusus tercatat untuk subjek (pengecualian pemakaian)
izin_khusus(Subjek) :-
    catatan_kondisi(_, izin_khusus, Subjek).

% catatan_servis_tercatat(AlatMusik) -> diturunkan dari entitas catatan_kondisi jenis catatan_servis
catatan_servis_tercatat(Alat) :-
    catatan_kondisi(_, catatan_servis, Alat).

% punya_masalah_kondisi(AlatMusik) -> ada kerusakan/kendala aktif
punya_masalah_kondisi(bass_elektrik).

% izin_bawa_keluar_tercatat(Anggota, Status) -> boleh / ditolak (jika tidak ada fakta = belum tercatat)
izin_bawa_keluar_tercatat(raka, boleh).
izin_bawa_keluar_tercatat(budi, ditolak).
% siti sengaja tidak diberi fakta izin_bawa_keluar_tercatat agar menguji info tidak lengkap
