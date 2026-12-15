:- consult(studio_kb).

% --- ATURAN RELASI DASAR, SIMETRIS, KEBALIKAN & REKURSIF ---

% 1. Relasi simetris: kompatibel_bersama(X, Y)
kompatibel_bersama(X, Y) :-
    kompatibel_bersama_fakta(X, Y).
kompatibel_bersama(X, Y) :-
    kompatibel_bersama_fakta(Y, X),
    X \= Y.

% 2. Relasi kebalikan (inverse): dibutuhkan_oleh(Perangkat, AlatOrKategori)
%    Memakai butuh_perangkat agar invers mencakup kebutuhan yang diwariskan (bukan hanya langsung)
dibutuhkan_oleh(Perangkat, Target) :-
    butuh_perangkat(Target, Perangkat).

% 3. Rule rekursif (transitif): tingkatan_lanjutan(Lanjutan, Dasar)
tingkatan_lanjutan(Lanjutan, Dasar) :-
    tingkatan_lanjutan_langsung(Lanjutan, Dasar).
tingkatan_lanjutan(Lanjutan, Dasar) :-
    tingkatan_lanjutan_langsung(Lanjutan, Antara),
    tingkatan_lanjutan(Antara, Dasar).

% 4. Pewarisan kebutuhan perangkat dari kategori/kelas (lewat hierarki kelas)
butuh_perangkat(Alat, Perangkat) :-
    termasuk_kelas(Alat, Kategori),
    butuh_perangkat_langsung(Kategori, Perangkat).
butuh_perangkat(Alat, Perangkat) :-
    alat_musik(Alat, _, _),
    butuh_perangkat_langsung(Alat, Perangkat).

% 5. Siap pakai tanpa amplifier eksternal (defined class / aturan)
%    Klausa 2 hanya berlaku bila alat SECARA LANGSUNG butuh amp namun punya speaker internal,
%    sehingga tidak duplikat dengan klausa 1.
siap_pakai_tanpa_amp_eksternal(Alat) :-
    alat_musik(Alat, _, _),
    \+ butuh_perangkat(Alat, amplifier_studio).
siap_pakai_tanpa_amp_eksternal(Alat) :-
    alat_musik(Alat, elektrofon, _),
    speaker_internal(Alat),
    butuh_perangkat(Alat, amplifier_studio).

% 6. Pengecualian penggunaan/peminjaman (speaker internal ATAU izin khusus)
punya_pengecualian_penggunaan(Alat) :-
    alat_musik(Alat, elektrofon, _),
    speaker_internal(Alat).
punya_pengecualian_penggunaan(Alat) :-
    alat_musik(Alat, _, _),
    izin_khusus(Alat).

% 7. Status pencatatan servis & syarat peminjaman (CWA + negation-as-failure \+)
servis_belum_tercatat(Alat) :-
    alat_musik(Alat, _, _),
    \+ catatan_servis_tercatat(Alat).

izin_luar_belum_tercatat(Anggota) :-
    anggota(Anggota, _),
    \+ izin_bawa_keluar_tercatat(Anggota, _).

% 8. Kelayakan peminjaman di studio oleh anggota
%    Syarat kondisi terpenuhi bila servis tercatat ATAU ada pengecualian (speaker internal / izin khusus)
syarat_kondisi_terpenuhi(Alat) :-
    (   catatan_servis_tercatat(Alat)
    ->  true
    ;   punya_pengecualian_penggunaan(Alat)
    ).

layak_pinjam_studio(Anggota, Alat) :-
    anggota(Anggota, LevelAnggota),
    alat_musik(Alat, _, _),
    level_minimal(Alat, LevelMin),
    LevelAnggota >= LevelMin,
    syarat_kondisi_terpenuhi(Alat),
    \+ punya_masalah_kondisi(Alat).

% --- PREDIKAT QUERY UNTUK CQ1 - CQ9 ---

% CQ1: Alat musik kategori elektrofon beserta status kebutuhan daya listriknya
cq1(Alat, Daya) :-
    alat_musik(Alat, elektrofon, _),
    butuh_daya_listrik(Alat, Daya).

% CQ2: Alat musik dengan fungsi harmonis atau ritmis
cq2(Alat, Fungsi) :-
    fungsi_musik(Alat, Fungsi),
    (Fungsi = harmonis ; Fungsi = ritmis).

% CQ3: Perangkat pendukung yang dibutuhkan secara langsung maupun diwariskan
cq3(Alat, Perangkat) :-
    butuh_perangkat(Alat, Perangkat).

% CQ4: Rantai tingkatan lanjutan secara rekursif_transitif dari alat dasar
cq4(Dasar, Lanjutan) :-
    tingkatan_lanjutan(Lanjutan, Dasar).

% CQ5: Alat musik siap pakai tanpa amplifier eksternal
cq5(Alat) :-
    siap_pakai_tanpa_amp_eksternal(Alat).

% CQ6: Alat musik yang memiliki pengecualian (speaker internal ATAU izin khusus)
cq6(Alat, alasan(speaker_internal)) :-
    alat_musik(Alat, elektrofon, _),
    speaker_internal(Alat).
cq6(Alat, alasan(izin_khusus)) :-
    izin_khusus(Alat).

% CQ7: Alat musik yang kelayakan kondisinya belum pasti karena servis belum tercatat
cq7(Alat) :-
    servis_belum_tercatat(Alat).

% CQ8: Pengguna yang hak peminjaman luar studionya belum pasti karena izin belum tercatat
cq8(Anggota) :-
    izin_luar_belum_tercatat(Anggota).

% CQ9: Alat musik yang layak dipinjam anggota tertentu (level, tanpa masalah, servis tercatat)
cq9(Anggota, Alat) :-
    layak_pinjam_studio(Anggota, Alat).
