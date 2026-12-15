# Implementasi Knowledge Graph dengan Neo4j

## Isi Folder

| File | Keterangan |
|---|---|
| `01_constraints.cypher` | Constraint `UNIQUE` untuk properti `nama` pada `:Class`, `:Individual`, dan `:Fungsi` |
| `02_seed_data.cypher` | Skrip idempoten (`MERGE`) untuk memuat 25 kelas, 43 individu, 3 fungsi, dan seluruh 7 tipe relasi |
| `03_queries_cq.cypher` | Query Cypher untuk CQ1–CQ9 + query verifikasi (jumlah node, multiple inheritance, simetris, `shortestPath`) |

---

## Output Setiap CQ

| CQ | Mekanisme Cypher | Jumlah Hasil | Cocok dengan Prolog? |
|---|---|---|---|
| **CQ1** | `MATCH` `:IS_A*0..` ke `elektrofon` + properti `butuhDayaListrik` | **4** alat (`bass_elektrik`, `gitar_elektrik`, `keyboard_digital`, `synthesizer_analog`) | Cocok 100% |
| **CQ2** | `MATCH` `:MEMPUNYAI_FUNGSI` + `WHERE f.nama IN ['harmonis', 'ritmis']` | **13** alat (8 harmonis, 5 ritmis) | Cocok 100% |
| **CQ3** | Inheritance `:IS_A*0..` + `UNION` relasi langsung `:MEMBUTUHKAN` | **7** baris (4 `kabel_jack` warisan + 3 `amplifier_studio` langsung) | Cocok 100% |
| **CQ4** | Variable-length path `[:TINGKATAN_LANJUTAN*1..]` | **5** rantai (4 langsung + 1 transitif `gitar_akustik → gitar_elektrik → bass_elektrik`) | Cocok 100% |
| **CQ5** | Default (`NOT EXISTS` amplifier) + Exception (`speakerInternal = true`) | **20** alat (`keyboard_digital` muncul tepat 1 kali) | Cocok 100% |
| **CQ6** | `UNION` pengecualian `speakerInternal = true` & catatan `izin_khusus` | **3** alat (`keyboard_digital`, `cello`, `synthesizer_analog`) | Cocok 100% |
| **CQ7** | `NOT EXISTS` relasi `MEMILIKI_CATATAN` jenis `catatan_servis` | **12** alat | Cocok 100% |
| **CQ8** | `WHERE p.peran = 'anggota' AND p.izinBawaKeluar IS NULL` | **1** anggota (`siti`) | Cocok 100% |
| **CQ9** | Gabungan filter `level >= levelMinimal`, `coalesce(masalahAktif, false) = false`, `EXISTS` servis/pengecualian | **26** pasangan (`budi`: 4, `siti`: 10, `raka`: 12) | Cocok 100% |
