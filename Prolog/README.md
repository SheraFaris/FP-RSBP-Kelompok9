# Cara Menjalankan Query — Studi Kasus Klasifikasi Alat Musik & Peminjaman Studio (Pasangan C, Rule-based / SWI-Prolog)

Project ini berisi model rule-based untuk domain klasifikasi alat musik dan aturan peminjaman studio musik, sesuai proposal "Proposal Final Project RSBP 2026 — Kelompok 9".

## Isi Files

| File | Keterangan |
|---|---|
| `studio_kb.pl` | Basis pengetahuan: taksonomi alat musik, fungsi, daya listrik, speaker internal, relasi, hierarki kelas (`kelas/1`, `subkelas/2`, `turunan_dari/2`), pengguna, catatan kondisi (entitas), izin khusus |
| `studio_rules.pl` | Aturan/inference rules (termasuk `tingkatan_lanjutan/2` rekursif) + predikat query CQ1–CQ9. File ini sudah men-`consult` `studio_kb.pl` |
| `README.md` | Dokumen ini |

## Prasyarat

- **SWI-Prolog** terinstal. Di komputer ini lokasinya:
  `C:\Program Files\swipl\bin\swipl.exe`
- Jika `swipl` tidak dikenali di terminal (`swipl is not recognized`), pakai **path lengkap** seperti contoh di bawah, atau tambahkan folder `bin`-nya ke PATH.

## Cara Menjalankan

### Opsi A — Mode interaktif (REPL)

```powershell
cd C:\Users\Lenovo\Documents\Prolog
& "C:\Program Files\swipl\bin\swipl.exe" studio_rules.pl
```

Lalu ketik query di prompt `?-`, misalnya:

```prolog
?- cq1(Alat, Daya).
```

Tekan `;` untuk jawaban berikutnya, `.` untuk berhenti. Keluar dengan `halt.`

### Opsi B — One-liner non-interaktif (Windows / PowerShell)

Pola umum (`fail` memaksa backtracking mencetak semua jawaban):

```powershell
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "cq1(A,D),write(cq1:A-D),nl,fail; true" -t halt
```

> Contoh di bawah memakai path lengkap. Jika `swipl` sudah ada di PATH, cukup tulis `swipl`.

---

## Query & Expected Output (CQ1–CQ9)

### CQ1 — Alat musik kategori Elektrofon beserta status kebutuhan daya listriknya

```powershell
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "cq1(A,D),write(cq1:A-D),nl,fail; true" -t halt
```

Query interaktif: `?- cq1(Alat, Daya).`

Expected output:
```
cq1:gitar_elektrik-tidak
cq1:bass_elektrik-tidak
cq1:keyboard_digital-ya
cq1:synthesizer_analog-ya
```

### CQ2 — Alat musik dengan fungsi Harmonis atau Ritmis

```powershell
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "cq2(A,F),write(cq2:A-F),nl,fail; true" -t halt
```

Query interaktif: `?- cq2(Alat, Fungsi).`

Expected output:
```
cq2:gitar_elektrik-harmonis
cq2:bass_elektrik-harmonis
cq2:keyboard_digital-harmonis
cq2:gitar_akustik-harmonis
cq2:cello-harmonis
cq2:drum_akustik-ritmis
cq2:kendang_jawa-ritmis
cq2:rebana-ritmis
cq2:marakas-ritmis
cq2:ukulele-harmonis
cq2:piano_akustik-harmonis
cq2:harp-harmonis
cq2:cajon-ritmis
```

### CQ3 — Perangkat pendukung yang diwariskan / langsung dibutuhkan alat musik

```powershell
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "cq3(A,P),write(cq3:A-P),nl,fail; true" -t halt
```

Query interaktif: `?- cq3(Alat, Perangkat).`

Expected output:
```
cq3:gitar_elektrik-kabel_jack       % diwariskan dari kategori elektrofon
cq3:bass_elektrik-kabel_jack
cq3:keyboard_digital-kabel_jack
cq3:synthesizer_analog-kabel_jack
cq3:gitar_elektrik-amplifier_studio % langsung (fakta)
cq3:bass_elektrik-amplifier_studio
cq3:synthesizer_analog-amplifier_studio
```

### CQ4 — Rantai tingkatan lanjutan secara transitif dari alat dasar

```powershell
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "cq4(D,L),write(cq4:D-L),nl,fail; true" -t halt
```

Query interaktif: `?- cq4(Dasar, Lanjutan).`

Expected output:
```
cq4:gitar_akustik-gitar_elektrik
cq4:gitar_elektrik-bass_elektrik
cq4:keyboard_digital-synthesizer_analog
cq4:biola-cello
cq4:gitar_akustik-bass_elektrik     % transitif: akustik -> elektrik -> bass
```

### CQ5 — Alat musik siap pakai tanpa amplifier eksternal (defined class)

```powershell
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "cq5(A),write(cq5:A),nl,fail; true" -t halt
```

Query interaktif: `?- cq5(Alat).`

Expected output:
```
cq5:keyboard_digital       % speaker internal (pengecualian)
cq5:gitar_akustik
cq5:biola
cq5:cello
cq5:seruling_bambu
cq5:saksofon_alto
cq5:terompet
cq5:drum_akustik
cq5:kendang_jawa
cq5:rebana
cq5:angklung_sunda
cq5:kolintang
cq5:marakas
cq5:ukulele
cq5:piano_akustik
cq5:harp
cq5:harmonika
cq5:recorder
cq5:trombon
cq5:cajon
```

> Catatan: `keyboard_digital` hanya muncul sekali (duplikat sudah diperbaiki).

### CQ6 — Alat dengan pengecualian (speaker internal ATAU izin khusus)

```powershell
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "cq6(A,alasan(R)),write(cq6:A-R),nl,fail; true" -t halt
```

Query interaktif: `?- cq6(Alat, Alasan).`

Expected output:
```
cq6:keyboard_digital-speaker_internal
cq6:synthesizer_analog-izin_khusus
cq6:cello-izin_khusus
```

### CQ7 — Alat yang kelayakan kondisinya belum pasti (servis belum tercatat)

```powershell
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "cq7(A),write(cq7:A),nl,fail; true" -t halt
```

Query interaktif: `?- cq7(Alat).`

Expected output:
```
cq7:synthesizer_analog
cq7:cello
cq7:seruling_bambu
cq7:saksofon_alto
cq7:terompet
cq7:rebana
cq7:kolintang
cq7:marakas
cq7:harp
cq7:harmonika
cq7:recorder
cq7:trombon
```

> CQ7 memakai negation-as-failure (CWA): alat tanpa fakta `catatan_servis` (di `catatan_kondisi/3`) dianggap "belum tercatat".

### CQ8 — Pengguna dengan hak peminjaman luar studio belum pasti (izin belum tercatat)

```powershell
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "cq8(A),write(cq8:A),nl,fail; true" -t halt
```

Query interaktif: `?- cq8(Anggota).`

Expected output:
```
cq8:siti
```

> `raka` tercatat `boleh`, `budi` tercatat `ditolak`, `siti` tidak punya fakta → "belum tercatat".

### CQ9 — Alat yang layak dipinjam anggota tertentu (level + pengecualian + tanpa catatan masalah)

```powershell
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "cq9(G,A),write(cq9:G-A),nl,fail; true" -t halt
```

Query interaktif: `?- cq9(Anggota, Alat).`

Expected output:
```
cq9:budi-gitar_akustik
cq9:budi-angklung_sunda
cq9:budi-ukulele
cq9:budi-cajon
cq9:siti-gitar_elektrik
cq9:siti-keyboard_digital
cq9:siti-gitar_akustik
cq9:siti-biola
cq9:siti-drum_akustik
cq9:siti-kendang_jawa
cq9:siti-angklung_sunda
cq9:siti-ukulele
cq9:siti-piano_akustik
cq9:siti-cajon
cq9:raka-gitar_elektrik
cq9:raka-keyboard_digital
cq9:raka-synthesizer_analog
cq9:raka-gitar_akustik
cq9:raka-biola
cq9:raka-cello
cq9:raka-drum_akustik
cq9:raka-kendang_jawa
cq9:raka-angklung_sunda
cq9:raka-ukulele
cq9:raka-piano_akustik
cq9:raka-cajon
```

> `synthesizer_analog` & `cello` bisa dipinjam `raka` lewat pengecualian `izin_khusus` meski servis belum tercatat. `bass_elektrik` tidak pernah muncul karena punya catatan masalah aktif (`punya_masalah_kondisi/1`).

---

## Hierarki kelas (padanan `IS_A*0..` di Neo4j)

Model rule-based ini memodelkan hierarki kelas secara eksplisit sebagai fakta `subkelas/2` + rule rekursif `turunan_dari/2` (25 kelas, 3 level: `entitas_studio` → kategori → subkelas; cabang cara main sejajar dengan kategori sumber bunyi).

Predikat yang tersedia:

| Predikat | Arti |
|---|---|
| `kelas(K)` | daftar kelas yang dikenal |
| `subkelas(Sub, Sup)` | fakta relasi subkelas langsung |
| `turunan_dari(X, Y)` | X adalah subkelas Y, langsung maupun transitif (rekursif) |
| `instansi(Ind, Kelas)` | individu → kelas langsungnya (diturunkan dari fakta yang ada, bukan diduplikasi) |
| `termasuk_kelas(Ind, Kelas)` | individu termasuk kelas atau leluhurnya; bisa ganda bila jalur ganda |
| `semua_kelas(Ind, Daftar)` | seperti di atas tapi unik & terurut (via `setof`) |

Contoh query:

```powershell
# Kelas leluhur dari elektrofon (transitif)
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "turunan_dari(elektrofon,X),write(turunan_elektrofon:X),nl,fail; true" -t halt
```
Expected:
```
turunan_elektrofon:alat_musik
turunan_elektrofon:entitas_studio
```

```powershell
# Semua kelas (langsung + leluhur) untuk gitar_elektrik (unik)
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "semua_kelas(gitar_elektrik,K),write(K),nl" -t halt
```
Expected:
```
[alat_musik,alat_petik,elektrofon,entitas_studio]
```

```powershell
# Semua anggota kelas alat_musik (perhatikan jawaban bisa muncul 2x karena multiple inheritance)
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "termasuk_kelas(A,alat_musik),write(A),nl,fail; true" -t halt
```

> Hierarki inilah yang menjadi padanan `:Class` + `:IS_A*0..` pada model Neo4j; `turunan_dari/2` berkorespondensi dengan variable-length path Cypher. Warisan properti (mis. `butuh_perangkat`) memakai `termasuk_kelas/2`, sehingga kebutuhan perangkat diwariskan dari kategori maupun kelas cara main.

## Query verifikasi tambahan

### Reverse relation (inverse) — butuh_perangkat vs dibutuhkan_oleh

```powershell
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "(butuh_perangkat(gitar_elektrik,kabel_jack)->write(butuh_ok),nl;write(butuh_GAGAL),nl),(dibutuhkan_oleh(kabel_jack,gitar_elektrik)->write(inverse_ok),nl;write(inverse_GAGAL),nl),(dibutuhkan_oleh(amplifier_studio,gitar_elektrik)->write(amp_inverse_ok),nl;write(amp_GAGAL),nl)" -t halt
```

Expected output:
```
butuh_ok
inverse_ok
amp_inverse_ok
```

### Kompatibilitas simetris

```powershell
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "(kompatibel_bersama(drum_akustik,bass_elektrik)->write(sym1_ok),nl;write(sym1_GAGAL),nl),(kompatibel_bersama(bass_elektrik,drum_akustik)->write(sym2_ok),nl;write(sym2_GAGAL),nl)" -t halt
```

Expected output:
```
sym1_ok
sym2_ok
```

### Jumlah individu dalam KB (harus ≥ 30)

```powershell
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "findall(A,alat_musik(A,_,_),LA),length(LA,NA),findall(P,perangkat_pendukung(P,_),LP),length(LP,NP),findall(M,anggota(M,_),LM),length(LM,NM),findall(T,teknisi_studio(T),LT),length(LT,NT),findall(C,catatan_kondisi(C,_,_),LC),length(LC,NC),Total is NA+NP+NM+NT+NC,format('alat=~w perangkat=~w anggota=~w teknisi=~w catatan=~w TOTAL=~w~n',[NA,NP,NM,NT,NC,Total])" -t halt
```

Expected output:
```
alat=23 perangkat=3 anggota=3 teknisi=1 catatan=13 TOTAL=43
```

### Semua catatan kondisi beserta subjeknya

```powershell
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "catatan_kondisi(Id,Jenis,Subjek),write(Id-Jenis-Subjek),nl,fail; true" -t halt
```

Expected output:
```
catatan_servis_gitar_akustik-catatan_servis-gitar_akustik
catatan_servis_gitar_elektrik-catatan_servis-gitar_elektrik
catatan_servis_keyboard_digital-catatan_servis-keyboard_digital
catatan_servis_drum_akustik-catatan_servis-drum_akustik
catatan_servis_angklung_sunda-catatan_servis-angklung_sunda
catatan_servis_biola-catatan_servis-biola
catatan_servis_bass_elektrik-catatan_servis-bass_elektrik
catatan_servis_kendang_jawa-catatan_servis-kendang_jawa
catatan_servis_ukulele-catatan_servis-ukulele
catatan_servis_piano_akustik-catatan_servis-piano_akustik
catatan_servis_cajon-catatan_servis-cajon
izin_khusus_synthesizer_analog-izin_khusus-synthesizer_analog
izin_khusus_cello-izin_khusus-cello
```

## Catatan semantik

- **Negation-as-failure / Closed World Assumption**: `\+` dipakai di CQ7 (`servis_belum_tercatat`) dan CQ8 (`izin_luar_belum_tercatat`). "Tidak ada fakta" diartikan "belum tercatat", bukan "pasti tidak boleh".
- **Pengecualian (CQ6/CQ9)**: `speaker_internal` (elektrofon dengan speaker bawaan, mis. `keyboard_digital`) dan `izin_khusus` (catatan kondisi jenis `izin_khusus`, mis. `synthesizer_analog`, `cello`).
- **CQ9** mensyaratkan: level anggota ≥ level minimal alat, **dan** (servis tercatat **atau** ada pengecualian), **dan** tidak ada catatan masalah aktif.
- Kompatibilitas (`kompatibel_bersama/2`) bersifat simetris; tingkatan lanjutan (`tingkatan_lanjutan/2`) dan hierarki kelas (`turunan_dari/2`) bersifat transitif/rekursif; `dibutuhkan_oleh/2` adalah invers penuh dari `butuh_perangkat/2` (termasuk kebutuhan yang diwariskan dari kategori sumber bunyi).
- **Hierarki kelas** dimodelkan eksplisit (`kelas/1`, `subkelas/2`, `turunan_dari/2` rekursif). Individu dapat termasuk beberapa kelas (multiple inheritance, mis. `gitar_elektrik` ∈ `elektrofon` dan `alat_petik`), karena itu `termasuk_kelas/2` bisa menghasilkan jawaban ganda; gunakan `semua_kelas/2` untuk daftar unik.

## Troubleshooting

| Masalah | Solusi |
|---|---|
| `swipl : The term 'swipl' is not recognized` | Gunakan path lengkap `& "C:\Program Files\swipl\bin\swipl.exe" ...` atau tambahkan `C:\Program Files\swipl\bin` ke PATH |
| `source_sink 'studio_kb.pl' does not exist` | Jalankan dari folder `C:\Users\Lenovo\Documents\Prolog` (atau pakai `-g "['C:/Users/Lenovo/Documents/Prolog/studio_rules.pl'], ..."`) |
| Output kosong / langsung `true` | Typo nama predikat; cek ejaan (mis. `cq5` bukan `cq05`) |
