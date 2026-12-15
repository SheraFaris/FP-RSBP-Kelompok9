# Implementasi Knowledge Graph dengan Neo4j

## Isi Folder

| File | Keterangan |
|---|---|
| `01_constraints.cypher` | Constraint `UNIQUE` untuk properti `nama` pada `:Class`, `:Individual`, dan `:Fungsi` |
| `02_seed_data.cypher` | Skrip idempoten (`MERGE`) untuk memuat 25 kelas, 43 individu, 3 fungsi, dan seluruh 7 tipe relasi |
| `03_queries_cq.cypher` | Query Cypher untuk CQ1–CQ9 + query verifikasi (jumlah node, multiple inheritance, simetris, `shortestPath`) |

---

## Mekanisme Cypher dan Output Setiap CQ

| CQ | Mekanisme Cypher | Output |
|---|---|---|
| **CQ1** | `MATCH` `:IS_A*0..` ke `elektrofon` + properti `butuhDayaListrik` | <img src="output/cq1.png" alt="Output CQ1" width="1900"> |
| **CQ2** | `MATCH` `:MEMPUNYAI_FUNGSI` + `WHERE f.nama IN ['harmonis', 'ritmis']` | <img src="output/cq2.png" alt="Output CQ2" width="1900"> |
| **CQ3** | Inheritance `:IS_A*0..` + `UNION` relasi langsung `:MEMBUTUHKAN` | <img src="output/cq3.png" alt="Output CQ3" width="1900"> |
| **CQ4** | Variable-length path `[:TINGKATAN_LANJUTAN*1..]` | <img src="output/cq4.png" alt="Output CQ4" width="1900"> |
| **CQ5** | Default (`NOT EXISTS` amplifier) + Exception (`speakerInternal = true`) | <img src="output/cq5.png" alt="Output CQ5" width="1900"> |
| **CQ6** | `UNION` pengecualian `speakerInternal = true` & catatan `izin_khusus` | <img src="output/cq6.png" alt="Output CQ6" width="1900"> |
| **CQ7** | `NOT EXISTS` relasi `MEMILIKI_CATATAN` jenis `catatan_servis` | <img src="output/cq7.png" alt="Output CQ7" width="1900"> |
| **CQ8** | `WHERE p.peran = 'anggota' AND p.izinBawaKeluar IS NULL` | <img src="output/cq8.png" alt="Output CQ8" width="1900"> |
| **CQ9** | Gabungan filter `level >= levelMinimal`, `coalesce(masalahAktif, false) = false`, `EXISTS` servis/pengecualian | <img src="output/cq9.png" alt="Output CQ9" width="1900"> |


---

## Query Verifikasi Tambahan & Pencarian Jalur (V1–V4)

Selain CQ1–CQ9, dilakukan 4 query verifikasi tambahan (dari `03_queries_cq.cypher`) untuk membuktikan pemenuhan cakupan minimum rubrik: idempotensi, multiple inheritance, relasi simetris, dan pencarian jalur (`shortestPath`).

### V1 — Verifikasi Jumlah Node, Tipe Relasi & Idempotensi
Membuktikan cakupan minimum terpenuhi (`≥ 30` individu, `≥ 6` tipe relasi) dan `02_seed_data.cypher` aman dijalankan ulang tanpa duplikasi.
- **Expected Output:** `totalClass = 25`, `totalIndividual = 43` (23 alat + 3 perangkat + 4 pengguna + 13 catatan), `totalFungsi = 3`, `jumlahTipeRelasi = 7` (`IS_A`, `INSTANCE_OF`, `MEMBUTUHKAN`, `KOMPATIBEL_DENGAN`, `TINGKATAN_LANJUTAN`, `MEMILIKI_CATATAN`, `MEMPUNYAI_FUNGSI`).

![Output V1](output/v1.png)

### V2 — Verifikasi Multiple Inheritance & Hierarki Kelas (`IS_A*0..`)
Membuktikan satu individu (`gitar_elektrik`) mewarisi dua cabang kelas sekaligus (sumber bunyi + cara main) hingga ke kelas akar (`entitas_studio`), sepadan dengan `semua_kelas(gitar_elektrik, K)` di Prolog.
- **Expected Output:** `individu = "gitar_elektrik"`, `semuaKelas = ["elektrofon", "alat_musik", "entitas_studio", "alat_petik"]`.

![Output V2](output/v2.png)

### V3 — Verifikasi Relasi Simetris (`KOMPATIBEL_DENGAN`)
Membuktikan relasi `KOMPATIBEL_DENGAN` yang disimpan satu arah (`drum_akustik -> bass_elektrik`) tetap dapat di-query dua arah menggunakan pola tanpa panah `-[:KOMPATIBEL_DENGAN]-`.
- **Expected Output:** `alat = "bass_elektrik"`, `kompatibelDengan = "drum_akustik"`.

![Output V3](output/v3.png)

### V4 — Pencarian Jalur Terpendek (`shortestPath`)
Membuktikan kapabilitas pencarian jalur (*path search*) Neo4j antar alat musik melalui kombinasi relasi `TINGKATAN_LANJUTAN` dan `KOMPATIBEL_DENGAN` dari `gitar_akustik` menuju `drum_akustik`.
- **Expected Output:**
  - `jalurNode`: `["gitar_akustik", "gitar_elektrik", "bass_elektrik", "drum_akustik"]`
  - `jalurRelasi`: `["TINGKATAN_LANJUTAN", "TINGKATAN_LANJUTAN", "KOMPATIBEL_DENGAN"]`
  - `panjangJalur`: `3`

![Output V4](output/v4.png)
