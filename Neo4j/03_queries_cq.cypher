// CQ1: Alat musik kategori Elektrofon beserta status kebutuhan daya listriknya
// (Expected: 4 alat)
MATCH (a:Alat)-[:INSTANCE_OF]->(:Class)-[:IS_A*0..]->(:Class {nama: 'elektrofon'})
RETURN a.nama AS alat, a.butuhDayaListrik AS butuhDayaListrik
ORDER BY alat;


// CQ2: Alat musik dengan fungsi Harmonis atau Ritmis
// (Expected: 13 alat berupa 8 harmonis, 5 ritmis)
MATCH (a:Alat)-[:MEMPUNYAI_FUNGSI]->(f:Fungsi)
WHERE f.nama IN ['harmonis', 'ritmis']
RETURN a.nama AS alat, f.nama AS fungsi
ORDER BY fungsi, alat;


// CQ3: Perangkat pendukung yang dibutuhkan secara langsung maupun diwariskan
// Menunjukkan INHERITANCE lewat traversal :IS_A*0..
// (Expected: 7 baris, 4 kabel_jack diwariskan dari elektrofon + 3 amplifier_studio langsung)
CALL {
  MATCH (a:Alat)-[:INSTANCE_OF]->(:Class)-[:IS_A*0..]->(k:Class)-[:MEMBUTUHKAN]->(p:Perangkat)
  RETURN a.nama AS alat, p.nama AS perangkat, 'diwariskan_dari_' + k.nama AS sumber
  UNION
  MATCH (a:Alat)-[:MEMBUTUHKAN]->(p:Perangkat)
  RETURN a.nama AS alat, p.nama AS perangkat, 'langsung' AS sumber
}
RETURN alat, perangkat, sumber
ORDER BY sumber, alat;


// CQ4: Rantai tingkatan lanjutan secara transitif dari alat musik dasar
// Menunjukkan TRANSITIVITY lewat variable-length path [:TINGKATAN_LANJUTAN*1..]
// (Expected: 5 baris, termasuk transitif gitar_akustik -> gitar_elektrik -> bass_elektrik)
MATCH path = (dasar:Alat)-[:TINGKATAN_LANJUTAN*1..]->(lanjutan:Alat)
RETURN dasar.nama AS alatDasar,
       lanjutan.nama AS alatLanjutan,
       length(path) AS jumlahLangkah,
       [n IN nodes(path) | n.nama] AS jalur
ORDER BY jumlahLangkah, alatDasar;


// CQ5: Alat musik siap pakai tanpa amplifier eksternal
// Menunjukkan DEFAULT (tidak membutuhkan amplifier_studio) + EXCEPTION (speakerInternal = true)
// (Expected: 20 alat; keyboard_digital muncul tepat 1 kali)
MATCH (a:Alat)
WHERE (
  NOT EXISTS {
    MATCH (a)-[:MEMBUTUHKAN]->(:Perangkat {nama: 'amplifier_studio'})
  }
  AND NOT EXISTS {
    MATCH (a)-[:INSTANCE_OF]->(:Class)-[:IS_A*0..]->(:Class)-[:MEMBUTUHKAN]->(:Perangkat {nama: 'amplifier_studio'})
  }
)
OR a.speakerInternal = true
RETURN DISTINCT a.nama AS alat,
       CASE
         WHEN a.speakerInternal = true THEN 'pengecualian_speaker_internal'
         ELSE 'default_tanpa_amplifier'
       END AS keterangan
ORDER BY alat;


// CQ6: Alat musik Elektrofon atau instrumen tertentu dengan pengecualian
// (speakerInternal ATAU izin_khusus)
// (Expected: 3 alat — keyboard_digital, cello, synthesizer_analog)
CALL {
  MATCH (a:Alat)-[:INSTANCE_OF]->(:Class)-[:IS_A*0..]->(:Class {nama: 'elektrofon'})
  WHERE a.speakerInternal = true
  RETURN a.nama AS alat, 'speaker_internal' AS alasan
  UNION
  MATCH (a:Alat)-[:MEMILIKI_CATATAN]->(:CatatanKondisi {jenis: 'izin_khusus'})
  RETURN a.nama AS alat, 'izin_khusus' AS alasan
}
RETURN alat, alasan
ORDER BY alasan, alat;



// CQ7: Alat musik yang belum dapat dipastikan kelayakan kondisinya
// karena data servis belum tercatat (NOT EXISTS — bahan analisis CWA vs property graph)
// (Expected: 12 alat)
MATCH (a:Alat)
WHERE NOT EXISTS {
  MATCH (a)-[:MEMILIKI_CATATAN]->(:CatatanKondisi {jenis: 'catatan_servis'})
}
RETURN a.nama AS alat
ORDER BY alat;


// CQ8: Pengguna (anggota) yang hak peminjaman luar studionya belum pasti
// karena property izinBawaKeluar belum tercatat (IS NULL)
// (Expected: 1 anggota — siti)
MATCH (p:Pengguna)
WHERE p.peran = 'anggota' AND p.izinBawaKeluar IS NULL
RETURN p.nama AS anggota;


// CQ9: Alat musik yang layak dipinjam anggota tertentu
// Menggabungkan level keahlian + (servis tercatat ATAU pengecualian) + tanpa masalah aktif
// (Expected: 26 pasangan — budi: 4, siti: 10, raka: 12; bass_elektrik tidak muncul)
MATCH (p:Pengguna), (a:Alat)
WHERE p.peran = 'anggota'
  AND p.level >= a.levelMinimal
  AND coalesce(a.masalahAktif, false) = false
  AND (
    EXISTS { MATCH (a)-[:MEMILIKI_CATATAN]->(:CatatanKondisi {jenis: 'catatan_servis'}) }
    OR a.speakerInternal = true
    OR EXISTS { MATCH (a)-[:MEMILIKI_CATATAN]->(:CatatanKondisi {jenis: 'izin_khusus'}) }
  )
RETURN p.nama AS anggota, a.nama AS alat
ORDER BY p.level, anggota, alat;



// QUERY VERIFIKASI TAMBAHAN & PENCARIAN JALUR
// V1. Cek jumlah node & relationship (uji cakupan minimum + idempotensi)
// Expected: totalClass=25, totalIndividual=43 (23 alat + 3 perangkat + 4 pengguna + 13 catatan), totalFungsi=3
MATCH (c:Class) WITH count(c) AS totalClass
MATCH (i:Individual) WITH totalClass, count(i) AS totalIndividual
MATCH (f:Fungsi) WITH totalClass, totalIndividual, count(f) AS totalFungsi
MATCH ()-[r]->()
RETURN totalClass, totalIndividual, totalFungsi, count(DISTINCT type(r)) AS jumlahTipeRelasi, collect(DISTINCT type(r)) AS tipeRelasi;


// V2. Verifikasi multiple inheritance & hierarki kelas (padanan semua_kelas(gitar_elektrik, K))
// Expected: ['alat_musik', 'alat_petik', 'elektrofon', 'entitas_studio']
MATCH (a:Alat {nama: 'gitar_elektrik'})-[:INSTANCE_OF]->(:Class)-[:IS_A*0..]->(k:Class)
RETURN a.nama AS individu, collect(DISTINCT k.nama) AS semuaKelas;


// V3. Verifikasi relasi simetris KOMPATIBEL_DENGAN (query 2 arah tanpa panah)
MATCH (a:Alat {nama: 'bass_elektrik'})-[:KOMPATIBEL_DENGAN]-(b:Alat)
RETURN a.nama AS alat, b.nama AS kompatibelDengan;


// V4. Pencarian jalur (shortestPath) antar alat lewat KOMPATIBEL_DENGAN atau TINGKATAN_LANJUTAN
// Contoh: jalur dari gitar_akustik ke drum_akustik
MATCH p = shortestPath(
  (awal:Alat {nama: 'gitar_akustik'})-[:TINGKATAN_LANJUTAN|KOMPATIBEL_DENGAN*]-(tujuan:Alat {nama: 'drum_akustik'})
)
RETURN [n IN nodes(p) | n.nama] AS jalurNode,
       [r IN relationships(p) | type(r)] AS jalurRelasi,
       length(p) AS panjangJalur;
