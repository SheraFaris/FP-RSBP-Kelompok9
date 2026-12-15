# Implementasi Rule-Based dengan SWI-Prolog

Model rule-based domain Klasifikasi Alat Musik & Aturan Peminjaman Studio Musik (Kelompok 9 Pasangan C). Jalankan dari folder ini dengan `swipl studio_rules.pl`. Tangkapan layar hasil simpan di folder `output/`.

## Isi Folder

| File | Keterangan |
|---|---|
| `studio_kb.pl` | Basis pengetahuan: 188 fakta (taksonomi, fungsi, relasi, kelas) + aturan hierarki kelas (`kelas/1`, `subkelas/2`, `turunan_dari/2`) |
| `studio_rules.pl` | 31 aturan inferensi (simetris, invers, rekursif, pengecualian, negation-as-failure) + predikat query CQ1–CQ9 |
| `README.md` | Dokumen ini |

---

## Mekanisme Prolog dan Output Setiap CQ

| CQ | Mekanisme Prolog | Hasil |
|---|---|---|
| **CQ1** | `alat_musik/3` + `butuh_daya_listrik/2` via `cq1/2` | <img src="output/cq1.png" alt="Output CQ1"> |
| **CQ2** | `fungsi_musik/2` + disjungsi `harmonis`/`ritmis` via `cq2/2` | <img src="output/cq2.png" alt="Output CQ2"> |
| **CQ3** | Inheritance via hierarki kelas: `termasuk_kelas/2` (memakai `turunan_dari/2` rekursif) + `butuh_perangkat/2` | <img src="output/cq3.png" alt="Output CQ3"> |
| **CQ4** | Rule rekursif `tingkatan_lanjutan/2` (transitif) | <img src="output/cq4.png" alt="Output CQ4"> |
| **CQ5** | Defined class `siap_pakai_tanpa_amp_eksternal/1` (tanpa amplifier) + exception `speaker_internal/1` | <img src="output/cq5.png" alt="Output CQ5"> |
| **CQ6** | Pengecualian `punya_pengecualian_penggunaan/1`: `speaker_internal/1` ∪ `izin_khusus/1` | <img src="output/cq6.png" alt="Output CQ6"> |
| **CQ7** | Negation-as-failure: `\+ catatan_servis_tercatat/1` pada `servis_belum_tercatat/1` | <img src="output/cq7.png" alt="Output CQ7"> |
| **CQ8** | Negation-as-failure: `\+ izin_bawa_keluar_tercatat(_,_)` | <img src="output/cq8.png" alt="Output CQ8"> |
| **CQ9** | `layak_pinjam_studio/2`: `level ≥ level_minimal` + syarat kondisi (servis tercatat **atau** pengecualian) + `\+ punya_masalah_kondisi/1` | <img src="output/cq9-1.png">  <img src="output/cq9-2.png">|

---

## Query Verifikasi Tambahan (V1–V3)

Selain CQ1–CQ9, 3 query verifikasi membuktikan pemenuhan cakupan minimum rubrik: jumlah fakta/rule/individu, hierarki kelas/multiple inheritance, dan relasi simetris.

### V1 - Verifikasi Jumlah Fakta, Rule & Individu
Kepatuhan `≥ 20` fakta, `≥ 8` rule, serta `≥ 30` individu antarmodel.

![Output V1](output/v1.png)

**Cara menjalankan.** Di REPL (`swipl studio_rules.pl`), cara paling mudah adalah menghitung tiap kelompok dengan `aggregate_all`:

```prolog
?- aggregate_all(count, alat_musik(_,_,_), NAlat).
```

penjelasan singkat: `aggregate_all(count, Goal, N)` menjalankan `Goal` sebanyak-banyaknya dan mengembalikan **jumlah solusi** ke `N`. Jadi query di atas menghitung: "berapa fakta `alat_musik/3` yang ada?" — hasilnya `NAlat = 23`. Ulangi untuk grup lain:

```prolog
?- aggregate_all(count, alat_musik(_,_,_), NAlat).        % NAlat = 23
?- aggregate_all(count, perangkat_pendukung(_,_), NPerangkat).  % NPerangkat = 3
?- aggregate_all(count, anggota(_,_), NAnggota).          % NAnggota = 3
?- aggregate_all(count, teknisi_studio(_), NTeknisi).     % NTeknisi = 1
?- aggregate_all(count, catatan_kondisi(_,_,_), NCatatan). % NCatatan = 13
?- Total is 23 + 3 + 3 + 1 + 13.                          % Total = 43
```

Atau sekali jalan tanpa REPL (hasil langsung tercetak):

```powershell
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "findall(A,alat_musik(A,_,_),LA),length(LA,NA),findall(P,perangkat_pendukung(P,_),LP),length(LP,NP),findall(M,anggota(M,_),LM),length(LM,NM),findall(T,teknisi_studio(T),LT),length(LT,NT),findall(C,catatan_kondisi(C,_,_),LC),length(LC,NC),Total is NA+NP+NM+NT+NC,format('alat=~w perangkat=~w anggota=~w teknisi=~w catatan=~w TOTAL=~w~n',[NA,NP,NM,NT,NC,Total])" -t halt
```
```
alat=23 perangkat=3 anggota=3 teknisi=1 catatan=13 TOTAL=43
```

### V2 - Verifikasi Hierarki Kelas & Multiple Inheritance (`turunan_dari/2` rekursif + `semua_kelas/2`)
Satu individu (`gitar_elektrik`) termasuk dua cabang kelas langsung (sumber bunyi + cara main) hingga ke kelas akar.

![Output V2](output/v2.png)

**Cara menjalankan:**

```prolog
% REPL
?- semua_kelas(gitar_elektrik, K).
```

```powershell
# non-interaktif
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "semua_kelas(gitar_elektrik,K),write(K),nl" -t halt
```
```
[alat_musik,alat_petik,elektrofon,entitas_studio]
```

### V3 - Verifikasi Relasi Simetris (`kompatibel_bersama/2`)
Fakta disimpan satu arah (`kompatibel_bersama_fakta/2`), rule membuatnya simetris dua arah.

![Output V3](output/v3.png)

**Cara menjalankan:**

```prolog
% REPL — dua arah, keduanya harus true
?- kompatibel_bersama(drum_akustik, bass_elektrik).
?- kompatibel_bersama(bass_elektrik, drum_akustik).
```

```powershell
# non-interaktif
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "(kompatibel_bersama(drum_akustik,bass_elektrik)->write(dir1_ok),nl;write(dir1_GAGAL),nl),(kompatibel_bersama(bass_elektrik,drum_akustik)->write(dir2_ok),nl;write(dir2_GAGAL),nl)" -t halt
```
```
dir1_ok
dir2_ok
```

---

## Cara Menjalankan (reproduksi)

```powershell
# mode non-interaktif (replika semua output di atas)
& "C:\Program Files\swipl\bin\swipl.exe" -q -s studio_rules.pl -g "cq1(A,D),write(cq1:A-D),nl,fail; true" -t halt

# atau interaktif (REPL)
& "C:\Program Files\swipl\bin\swipl.exe" studio_rules.pl
?- cq1(Alat, Daya).
```

Arti bagian perintah di atas (supaya mudah dimodifikasi sendiri):

| Bagian | Fungsi |
|---|---|
| `& "…swipl.exe"` | menjalankan SWI-Prolog (tanda `&` permulaan cara PowerShell memanggil program) |
| `-q` | mode senyap (tanpa banner selamat datang) |
| `-s studio_rules.pl` | memuat file aturan (yang otomatis ikut memuat `studio_kb.pl`) |
| `-g "…"` | goal yang dijalankan sekali program dimuat |
| `write(...), nl` | cetak satu jawaban, lalu pindah baris |
| `fail` | paksa SWI-Prolog mencari solusi berikutnya (jadi semua jawaban tercetak) |
| `; true` | jika sudah tidak ada solusi, tutup dengan sukses supaya program keluar rapi |
| `-t halt` | keluar setelah goal selesai |

Catatan: jawaban `false` setelah jawaban terakhir di REPL hanya berarti "tidak ada solusi lagi" (semua `\+`/CWA melihat fakta yang ada di `studio_kb.pl`).