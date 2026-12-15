# Handoff Model 2 (Neo4j + Cypher) — Pasangan C

Dokumen ini adalah "kontrak kerja" antara model rule-based (SWI-Prolog, sudah selesai) dan model knowledge graph (Neo4j). Tujuannya supaya **Kedua Model mewakili domain yang sama** dan bisa **menjawab CQ1–CQ9 dengan hasil yang sebanding** untuk analisis perbandingan. Sumber kebenaran: `studio_kb.pl` (fakta) + `studio_rules.pl` (aturan) + `README.md` (query & expected output Prolog).

> **Jangan mengubah nama individu.** Semua CQ jawabannya harus cocok antar-model (dipakai untuk matriks CQ × Model). Nama individu Neo4j harus sama persis dengan konstanta Prolog (snake_case, mis. `gitar_elektrik`).

---

## 1. Status saat ini

| Item | Nilai |
|---|---|
| Individu (target ≥ 30) | **43** ✔ |
| Kelas (`:Class`) | **25** |
| Level hierarki | **3** ✔ (`entitas_studio` → `alat_musik`/`pengguna_studio`/… → `elektrofon`/`anggota_pemula`/…) |
| Tipe relationship (target ≥ 6) | **7** (lihat §4) ✔ |
| Query Cypher (target ≥ 6) | Ditangani model Neo4j (lihat §7) |
| Constraint keunikan nama | Wajib (lihat §3) |
| Skrip idempoten (MERGE) | Wajib (lihat §3) |

---

## 2. Pemetaan label (node classes)

Gunakan pola TM-09: satu label generik `:Class` untuk kelas, `:Individual` untuk individu, plus **sublabel** sesuai jenis agar query mudah. Nama disimpan di property `nama` (selalu pakai key yang sama).

| Label | Isi | Keterangan |
|---|---|---|
| `:Class` | 25 kelas, lihat §3 | relasi antar-kelas: `IS_A` |
| `:Individual:Alat` | 23 alat musik | lihat §5.1 |
| `:Individual:Perangkat` | 3 perangkat pendukung | lihat §5.2 |
| `:Individual:Pengguna` | 4 pengguna (3 anggota + 1 teknisi) | lihat §5.3 |
| `:Individual:CatatanKondisi` | 13 catatan (11 catatan_servis + 2 izin_khusus) | lihat §5.4 |
| `:Individual:Fungsi` | 3 fungsi musik (melodis, harmonis, ritmis) | dibutuhkan jika fungsi model sebagai node |

**Opsi fungsi:** fungsi musik bisa juga menjadi property `fungsi: 'harmonis'` di node alat (lebih ringkas). Jika dijadikan node, tambahkan label + relationship `MEMPUNYAI_FUNGSI` (total relationship menjadi 8). Pilih salah satu lalu konsisten, dan catat pilihan itu di laporan.

---

## 3. Kelas (`:Class`) dan hierarki `IS_A` — 25 kelas

```
(:Class {nama:'entitas_studio'})          ← root
 ├─ alat_musik
 │   ├─ idiofon, aerofon, kordofon, membranofon, elektrofon
 │   └─ alat_petik, alat_tiup, alat_gesek, alat_pukul, alat_tekan, alat_goyang
 ├─ perangkat_pendukung
 │   └─ amplifier, kabel_audio, adaptor_daya
 ├─ pengguna_studio
 │   └─ anggota_pemula, anggota_menengah, anggota_mahir, teknisi_studio
 └─ catatan_kondisi
     └─ catatan_servis, izin_khusus
```

Edge `(:Class)-[:IS_A]->(:Class)` — 25 edge, semuanya diperlukan untuk query `IS_A*0..`.

**Multiple inheritance:** setiap Alatberada di 2 kelas sekaligus (sumber bunyi + cara main), mis. `gitar_elektrik` adalah `elektrofon` dan sekaligus `alat_petik`. Ini padanan `instansi/2` di Prolog dan penting untuk kalimat analisis (inheritance di property graph = traversal jarak 0..n).

## 4. Pemetaan relationship (object properties)

| # | Relationship | Arah | Padanan Prolog | Catatan |
|---|---|---|---|---|
| 1 | `IS_A` | `(:Class)-[:IS_A]->(:Class)` | `subkelas/2` (+ transitive closure `turunan_dari/2`) | hierarki kelas, 25 edge |
| 2 | `INSTANCE_OF` | `(:Individual)-[:INSTANCE_OF]->(:Class)` | `instansi/2` | individu → kelas langsungnya |
| 3 | `MEMBUTUHKAN` | `(:Individual:Alat)-[:MEMBUTUHKAN]->(:Individual:Perangkat)` | `butuh_perangkat/2` | Prolog menemukannya lewat warisan kelas (`:IS_A*0..`) — di Neo4j sarankan edge eksplisit dari alat (hasil akhir sama) **atau** ditarik lewat `ALL (x IN (a)-[:INSTANCE_OF]->()-[c:IS_A*0..]->(k)-[:MEMBUTUHKAN]->(...)=false ...)`. Tentukan pendekatan di laporan. |
| 4 | `KOMPATIBEL_DENGAN` | `(:Individual:Alat)-[:KOMPATIBEL_DENGAN]-[:Individual:Alat]` | `kompatibel_bersama/2` (simetris) | 6 pasangan; simpan satu arah, query dua arah |
| 5 | `TINGKATAN_LANJUTAN` | `(:Individual:Alat)-[:TINGKATAN_LANJUTAN]->(:Individual:Alat)` | `tingkatan_lanjutan/2` (transitif) | edge dasar=4; hasil transitif lewat `*1..` (CQ4) |
| 6 | `MEMILIKI_CATATAN` | `(:Individual:Alat)-[:MEMILIKI_CATATAN]->(:Individual:CatatanKondisi)` | `memiliki_catatan_kondisi/2` | lihat §5.4 |
| 7 | `IZIN_BAWA_KELUAR` *(opsional jika fungsi node)* | `(:Individual:Pengguna)-[:MEMPUNYAI_FUNGSI]->(:Individual:Fungsi)` | `fungsi_musik/2` | sudah termasuk dalam opsi §2 |

Property (data property) — disimpan di node:

| Property | Tipe | Padanan Prolog | Lokasi |
|---|---|---|---|
| `fungsi` | string | `fungsi_musik/2` | `:Individual:Alat` (atau node `:Fungsi`) |
| `butuhDayaListrik` | `'ya'` / `'tidak'` | `butuh_daya_listrik/2` | `:Individual:Alat`, `:Individual:Perangkat` (tidak ada di KB Prolog, isi `'tidak'`) |
| `speakerInternal` | boolean | `speaker_internal/1` | `:Individual:Alat` — **hanya isi `true` pada `keyboard_digital`**; kosong = tidak ada/ tidak direkam (jangan isi `false` untuk semua, itu mengubah semantik "belum tercatat" jadi "pasti tidak") |
| `levelMinimal` | integer | `level_minimal/2` | `:Individual:Alat` |
| `izinBawaKeluar` | `'boleh'` / `'ditolak'` | `izin_bawa_keluar_tercatat/2` | `:Individual:Pengguna` (anggota saja; kosong = belum tercatat, beda CWA/OWA) |
| `jenis` | `'catatan_servis'` / `'izin_khusus'` | `catatan_kondisi/3` | `:Individual:CatatanKondisi` |
| `untuk` | string (id alat) | argumen 3 `catatan_kondisi/3` | `:Individual:CatatanKondisi` — alternatif edge `MEMILIKI_CATATAN` tetap disarankan |
| `masalahAktif` | boolean | `punya_masalah_kondisi/1` | `:Individual:Alat` — hanya `bass_elektrik` true |

---

## 5. Daftar individu (43)

Nama harus **sama persis** dengan Prolog. Format: `nama` — `jenis` — property utama.

### 5.1 Alat musik (23)

| nama | sumber bunyi | cara main | fungsi | butuhDayaListrik | levelMinimal | catatan |
|---|---|---|---|---|---|---|
| gitar_akustik | kordofon | petik | harmonis | tidak | 1 | |
| gitar_elektrik | elektrofon | petik | harmonis | tidak | 2 | |
| bass_elektrik | elektrofon | petik | harmonis | tidak | 2 | masalahAktif=true |
| keyboard_digital | elektrofon | tekan | harmonis | ya | 2 | speakerInternal=true |
| synthesizer_analog | elektrofon | tekan | melodis | ya | 3 | izin khusus |
| biola | kordofon | gesek | melodis | tidak | 2 | |
| cello | kordofon | gesek | harmonis | tidak | 3 | izin khusus |
| seruling_bambu | aerofon | tiup | melodis | tidak | 1 | |
| saksofon_alto | aerofon | tiup | melodis | tidak | 2 | |
| terompet | aerofon | tiup | melodis | tidak | 2 | |
| drum_akustik | membranofon | pukul | ritmis | tidak | 2 | |
| kendang_jawa | membranofon | pukul | ritmis | tidak | 2 | |
| rebana | membranofon | pukul | ritmis | tidak | 1 | |
| angklung_sunda | idiofon | goyang | melodis | tidak | 1 | |
| kolintang | idiofon | pukul | melodis | tidak | 2 | |
| marakas | idiofon | goyang | ritmis | tidak | 1 | |
| ukulele | kordofon | petik | harmonis | tidak | 1 | |
| piano_akustik | kordofon | tekan | harmonis | tidak | 2 | |
| harp | kordofon | petik | harmonis | tidak | 3 | |
| harmonika | aerofon | tiup | melodis | tidak | 1 | |
| recorder | aerofon | tiup | melodis | tidak | 1 | |
| trombon | aerofon | tiup | melodis | tidak | 2 | |
| cajon | idiofon | pukul | ritmis | tidak | 1 | |

`{nama` langsung = cek: setiap `:Individual:Alat` butuh 2 edge `INSTANCE_OF` (kelas sumber bunyi + kelas cara main).

Edge `MEMBUTUHKAN` (7 edge bila dibuat eksplisit): semua alat `elektrofon` (4) → `kabel_jack` (di Prolog diwarisi dari kelas `elektrofon`), plus `gitar_elektrik`, `bass_elektrik`, `synthesizer_analog` → `amplifier_studio`. `keyboard_digital` sengaja **tidak** butuh amplifier (siap pakai, CQ5).

### 5.2 Perangkat pendukung (3)

| nama | kelas | butuhDayaListrik |
|---|---|---|
| amplifier_studio | amplifier | tidak |
| kabel_jack | kabel_audio | tidak |
| adaptor_daya | adaptor_daya | tidak |

### 5.3 Pengguna (4)

| nama | kelas | peran | property pemicu CQ |
|---|---|---|---|
| budi | anggota_pemula | anggota, level 1 | izinBawaKeluar='ditolak' |
| siti | anggota_menengah | anggota, level 2 | izinBawaKeluar **kosong** (belum tercatat → CQ8) |
| raka | anggota_mahir | anggota, level 3 | izinBawaKeluar='boleh' |
| dewi | teknisi_studio | teknisi | tidak terlibat CQ peminjaman |

### 5.4 Catatan kondisi (13)

| nama | jenis | untuk |
|---|---|---|
| catatan_servis_gitar_akustik | catatan_servis | gitar_akustik |
| catatan_servis_gitar_elektrik | catatan_servis | gitar_elektrik |
| catatan_servis_keyboard_digital | catatan_servis | keyboard_digital |
| catatan_servis_drum_akustik | catatan_servis | drum_akustik |
| catatan_servis_angklung_sunda | catatan_servis | angklung_sunda |
| catatan_servis_biola | catatan_servis | biola |
| catatan_servis_bass_elektrik | catatan_servis | bass_elektrik |
| catatan_servis_kendang_jawa | catatan_servis | kendang_jawa |
| catatan_servis_ukulele | catatan_servis | ukulele |
| catatan_servis_piano_akustik | catatan_servis | piano_akustik |
| catatan_servis_cajon | catatan_servis | cajon |
| izin_khusus_synthesizer_analog | izin_khusus | synthesizer_analog |
| izin_khusus_cello | izin_khusus | cello |

Catatan tanpa `catatan_servis` untuk alat = **"servis belum tercatat"** (target CQ7): cello, synthesizer_analog, seruling_bambu, saksofon_alto, terompet, rebana, kolintang, marakas, harp, harmonika, recorder, trombon.

### 5.5 Pasangan kompatibilitas & rantai tingkatan

- `KOMPATIBEL_DENGAN` (6, simetris): drum_akustik–bass_elektrik, gitar_elektrik–keyboard_digital, angklung_sunda–kendang_jawa, biola–gitar_akustik, piano_akustik–cello, cajon–kendang_jawa.
- `TINGKATAN_LANJUTAN` (4 langsung): gitar_akustik→gitar_elektrik, gitar_elektrik→bass_elektrik, keyboard_digital→synthesizer_analog, biola→cello. Transitif: gitar_akustik→bass_elektrik (via gitar_elektrik).

---

## 6. Constraint & idempotensi (wajib)

```cypher
CREATE CONSTRAINT individual_nama IF NOT EXISTS FOR (n:Individual) REQUIRE n.nama IS UNIQUE;
CREATE CONSTRAINT class_nama      IF NOT EXISTS FOR (n:Class)      REQUIRE n.nama IS UNIQUE;
```

- Seluruh skrip import wajib `MERGE` (bukan `CREATE`) supaya **bisa dijalankan ulang tanpa duplikasi** — ini syarat luaran KT & demo modifikasi (TM-16 menambah 1 individu).
- Element `:Fungsi` juga `MERGE`.
- Node relasi property opsional boleh langsung `MERGE (a)-[:R {prop: ...}]->(b)`.

---

## 7. CQ mapping & syarat kuota kepatuhan

Target panduan model KG: **≥ 6 query Cypher** yang **secara keseluruhan** menunjukkan inheritance (`:IS_A*0..`), default & exception, transitivity, dan pencarian jalur. Saran peta:

| CQ | Di Neo4j ditunjukkan lewat | Hasil target (harus sama dengan Prolog, lihat README.md) |
|---|---|---|
| CQ1 | MATCH property `butuhDayaListrik` (alternatif: UNION) | 4 alat elektrofon |
| CQ2 | `WHERE a.fungsi IN ['harmonis','ritmis']` (atau node :Fungsi) | 13 alat |
| CQ3 | **Inheritance `:IS_A*0..`** dari kelas `elektrofon` ke `kabel_jack` (ide: `(a)-[:INSTANCE_OF]->()-[c:IS_A*0..]->(k)` lalu `(k)-[:MEMBUTUHKAN]->(p)`) | gitar_elektrik/bass_elektrik/keyboard_digital/synthesizer_analog → kabel_jack (+ 3 amplifier langsung) |
| CQ4 | **Variable-length path** `[:TINGKATAN_LANJUTAN*1..]` | 5 rantai (termasuk gitar_akustik→bass_elektrik) |
| CQ5 | **Default (tanpa amplifier) + exception** (`speakerInternal=true`) | 20 alat (keyboard_digital muncul tepat 1x) |
| CQ6 | **Exception** — `speakerInternal=true` OR node `izin_khusus` | keyboard_digital, synthesizer_analog, cello |
| CQ7 | **NOT EXISTS** `MEMILIKI_CATATAN` jenis `catatan_servis` (= analog CWA; beda OWA Prolog vs Neo4j = bahan analisis!) | 12 alat |
| CQ8 | **NOT EXISTS** property `izinBawaKeluar` pada `siti` | siti |
| CQ9 | Kombinasi path + filter level + NOT EXISTS + exception | 26 pasangan (lihat README.md) |

## 8. Checklist serahan model Neo4j

- [ ] Skema + import seluruh 43 individu/25 kelas/relasi (§5) dalam `.cypher` idempoten (MERGE) + constraint (§6)
- [ ] ≥ 6 query Cypher, mencakup inheritance, default+exception, transitivity variable-length, path search (§7)
- [ ] Hasil tiap CQ dicocokkan dengan expected output Prolog di `README.md`; selisih diberi catatan (bukan error — bisa jadi bahan analisis CWA/OWA)
- [ ] Screenshot hasil query (wajib untuk laporan §6 Panduan)
- [ ] Semua file masuk **satu repo Git bersama** (sarankan struktur: `prolog/`, `neo4j/`, `docs/`, `README.md` root berisi cara jalan keduanya + cara demo)
- [ ] Di laporan: tabel kontribusi aktual + penentuan pilihan "fungsi sebagai node vs property"

---

## 9. Hal yang harus diputuskan bersama (dengan model Prolog)

1. **Nama yang sama** sudah dikunci di §5 — jangan diubah sepihak.
2. **Fungsi** sebagai node atau property (§2 opsi).
3. **MEMBUTUHKAN**: edge eksplisit vs diturunkan lewat `IS_A*0..` (§4) — pilihan ini persis jadi bahan pembahasan "inheritance lewat rule rekursif vs traversal path" (pertanyaan inti Pasangan C).
4. **Perbedaan semantik "belum tercatat"**: Prolog memakai `\+` (CWA, jawaban tegas), Neo4j pakai `NOT EXISTS` (hanya "tidak ada data"). Ini bukan bug — ini **bahan analisis perbandingan**.