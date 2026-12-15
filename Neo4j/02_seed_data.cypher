// 1. HIERARKI KELAS (:Class) — 25 kelas, 3 level, 24 edge :IS_A
UNWIND [
  'entitas_studio',
  'alat_musik', 'perangkat_pendukung', 'pengguna_studio', 'catatan_kondisi',
  'idiofon', 'aerofon', 'kordofon', 'membranofon', 'elektrofon',
  'alat_petik', 'alat_tiup', 'alat_gesek', 'alat_pukul', 'alat_tekan', 'alat_goyang',
  'amplifier', 'kabel_audio', 'adaptor_daya',
  'anggota_pemula', 'anggota_menengah', 'anggota_mahir', 'teknisi_studio',
  'catatan_servis', 'izin_khusus'
] AS namaKelas
MERGE (:Class {nama: namaKelas})

WITH count(*) AS _
UNWIND [
  ['alat_musik', 'entitas_studio'],
  ['perangkat_pendukung', 'entitas_studio'],
  ['pengguna_studio', 'entitas_studio'],
  ['catatan_kondisi', 'entitas_studio'],
  ['idiofon', 'alat_musik'],
  ['aerofon', 'alat_musik'],
  ['kordofon', 'alat_musik'],
  ['membranofon', 'alat_musik'],
  ['elektrofon', 'alat_musik'],
  ['alat_petik', 'alat_musik'],
  ['alat_tiup', 'alat_musik'],
  ['alat_gesek', 'alat_musik'],
  ['alat_pukul', 'alat_musik'],
  ['alat_tekan', 'alat_musik'],
  ['alat_goyang', 'alat_musik'],
  ['amplifier', 'perangkat_pendukung'],
  ['kabel_audio', 'perangkat_pendukung'],
  ['adaptor_daya', 'perangkat_pendukung'],
  ['anggota_pemula', 'pengguna_studio'],
  ['anggota_menengah', 'pengguna_studio'],
  ['anggota_mahir', 'pengguna_studio'],
  ['teknisi_studio', 'pengguna_studio'],
  ['catatan_servis', 'catatan_kondisi'],
  ['izin_khusus', 'catatan_kondisi']
] AS rel
MATCH (sub:Class {nama: rel[0]}), (sup:Class {nama: rel[1]})
MERGE (sub)-[:IS_A]->(sup)

// 2. NODE FUNGSI MUSIK (:Fungsi) - 3 fungsi
WITH count(*) AS _
UNWIND ['melodis', 'harmonis', 'ritmis'] AS namaFungsi
MERGE (:Fungsi {nama: namaFungsi})

// 3. ALAT MUSIK (:Individual:Alat) - 23 individu
// Multiple inheritance: tiap alat terhubung ke 2 kelas (sumber bunyi + cara main)
// Property opsional: speakerInternal (hanya keyboard_digital), masalahAktif (hanya bass_elektrik)
WITH count(*) AS _
UNWIND [
  {nama: 'gitar_elektrik',     sumber: 'elektrofon',  cara: 'alat_petik',  fungsi: 'harmonis', daya: 'tidak', level: 2, speaker: null, masalah: null},
  {nama: 'bass_elektrik',      sumber: 'elektrofon',  cara: 'alat_petik',  fungsi: 'harmonis', daya: 'tidak', level: 2, speaker: null, masalah: true},
  {nama: 'keyboard_digital',   sumber: 'elektrofon',  cara: 'alat_tekan',  fungsi: 'harmonis', daya: 'ya',    level: 2, speaker: true, masalah: null},
  {nama: 'synthesizer_analog', sumber: 'elektrofon',  cara: 'alat_tekan',  fungsi: 'melodis',  daya: 'ya',    level: 3, speaker: null, masalah: null},
  {nama: 'gitar_akustik',      sumber: 'kordofon',    cara: 'alat_petik',  fungsi: 'harmonis', daya: 'tidak', level: 1, speaker: null, masalah: null},
  {nama: 'biola',              sumber: 'kordofon',    cara: 'alat_gesek',  fungsi: 'melodis',  daya: 'tidak', level: 2, speaker: null, masalah: null},
  {nama: 'cello',              sumber: 'kordofon',    cara: 'alat_gesek',  fungsi: 'harmonis', daya: 'tidak', level: 3, speaker: null, masalah: null},
  {nama: 'seruling_bambu',     sumber: 'aerofon',     cara: 'alat_tiup',   fungsi: 'melodis',  daya: 'tidak', level: 1, speaker: null, masalah: null},
  {nama: 'saksofon_alto',      sumber: 'aerofon',     cara: 'alat_tiup',   fungsi: 'melodis',  daya: 'tidak', level: 2, speaker: null, masalah: null},
  {nama: 'terompet',           sumber: 'aerofon',     cara: 'alat_tiup',   fungsi: 'melodis',  daya: 'tidak', level: 2, speaker: null, masalah: null},
  {nama: 'drum_akustik',       sumber: 'membranofon', cara: 'alat_pukul',  fungsi: 'ritmis',   daya: 'tidak', level: 2, speaker: null, masalah: null},
  {nama: 'kendang_jawa',       sumber: 'membranofon', cara: 'alat_pukul',  fungsi: 'ritmis',   daya: 'tidak', level: 2, speaker: null, masalah: null},
  {nama: 'rebana',             sumber: 'membranofon', cara: 'alat_pukul',  fungsi: 'ritmis',   daya: 'tidak', level: 1, speaker: null, masalah: null},
  {nama: 'angklung_sunda',     sumber: 'idiofon',     cara: 'alat_goyang', fungsi: 'melodis',  daya: 'tidak', level: 1, speaker: null, masalah: null},
  {nama: 'kolintang',          sumber: 'idiofon',     cara: 'alat_pukul',  fungsi: 'melodis',  daya: 'tidak', level: 2, speaker: null, masalah: null},
  {nama: 'marakas',            sumber: 'idiofon',     cara: 'alat_goyang', fungsi: 'ritmis',   daya: 'tidak', level: 1, speaker: null, masalah: null},
  {nama: 'ukulele',            sumber: 'kordofon',    cara: 'alat_petik',  fungsi: 'harmonis', daya: 'tidak', level: 1, speaker: null, masalah: null},
  {nama: 'piano_akustik',      sumber: 'kordofon',    cara: 'alat_tekan',  fungsi: 'harmonis', daya: 'tidak', level: 2, speaker: null, masalah: null},
  {nama: 'harp',               sumber: 'kordofon',    cara: 'alat_petik',  fungsi: 'harmonis', daya: 'tidak', level: 3, speaker: null, masalah: null},
  {nama: 'harmonika',          sumber: 'aerofon',     cara: 'alat_tiup',   fungsi: 'melodis',  daya: 'tidak', level: 1, speaker: null, masalah: null},
  {nama: 'recorder',           sumber: 'aerofon',     cara: 'alat_tiup',   fungsi: 'melodis',  daya: 'tidak', level: 1, speaker: null, masalah: null},
  {nama: 'trombon',            sumber: 'aerofon',     cara: 'alat_tiup',   fungsi: 'melodis',  daya: 'tidak', level: 2, speaker: null, masalah: null},
  {nama: 'cajon',              sumber: 'idiofon',     cara: 'alat_pukul',  fungsi: 'ritmis',   daya: 'tidak', level: 1, speaker: null, masalah: null}
] AS d
MERGE (a:Individual {nama: d.nama})
SET a:Alat,
    a.butuhDayaListrik = d.daya,
    a.levelMinimal = d.level
FOREACH (_ IN CASE WHEN d.speaker IS NOT NULL THEN [1] ELSE [] END |
  SET a.speakerInternal = d.speaker
)
FOREACH (_ IN CASE WHEN d.masalah IS NOT NULL THEN [1] ELSE [] END |
  SET a.masalahAktif = d.masalah
)
WITH a, d
MATCH (kSumber:Class {nama: d.sumber}),
      (kCara:Class {nama: d.cara}),
      (f:Fungsi {nama: d.fungsi})
MERGE (a)-[:INSTANCE_OF]->(kSumber)
MERGE (a)-[:INSTANCE_OF]->(kCara)
MERGE (a)-[:MEMPUNYAI_FUNGSI]->(f)

// 4. PERANGKAT PENDUKUNG (:Individual:Perangkat) - 3 individu
WITH count(*) AS _
UNWIND [
  {nama: 'amplifier_studio', kelas: 'amplifier',    daya: 'tidak'},
  {nama: 'kabel_jack',       kelas: 'kabel_audio',  daya: 'tidak'},
  {nama: 'adaptor_daya',     kelas: 'adaptor_daya', daya: 'tidak'}
] AS p
MERGE (node:Individual {nama: p.nama})
SET node:Perangkat,
    node.butuhDayaListrik = p.daya
WITH node, p
MATCH (k:Class {nama: p.kelas})
MERGE (node)-[:INSTANCE_OF]->(k)


// 5. PENGGUNA STUDIO (:Individual:Pengguna) - 4 individu (3 anggota + 1 teknisi)
WITH count(*) AS _
UNWIND [
  {nama: 'budi', kelas: 'anggota_pemula',   peran: 'anggota', level: 1,    izin: 'ditolak'},
  {nama: 'siti', kelas: 'anggota_menengah', peran: 'anggota', level: 2,    izin: null},
  {nama: 'raka', kelas: 'anggota_mahir',    peran: 'anggota', level: 3,    izin: 'boleh'},
  {nama: 'dewi', kelas: 'teknisi_studio',   peran: 'teknisi', level: null, izin: null}
] AS u
MERGE (node:Individual {nama: u.nama})
SET node:Pengguna,
    node.peran = u.peran
FOREACH (_ IN CASE WHEN u.level IS NOT NULL THEN [1] ELSE [] END |
  SET node.level = u.level
)
FOREACH (_ IN CASE WHEN u.izin IS NOT NULL THEN [1] ELSE [] END |
  SET node.izinBawaKeluar = u.izin
)
WITH node, u
MATCH (k:Class {nama: u.kelas})
MERGE (node)-[:INSTANCE_OF]->(k)


// 6. CATATAN KONDISI (:Individual:CatatanKondisi) — 13 individu (11 servis + 2 izin khusus)
WITH count(*) AS _
UNWIND [
  {nama: 'catatan_servis_gitar_akustik',    jenis: 'catatan_servis', untuk: 'gitar_akustik'},
  {nama: 'catatan_servis_gitar_elektrik',   jenis: 'catatan_servis', untuk: 'gitar_elektrik'},
  {nama: 'catatan_servis_keyboard_digital', jenis: 'catatan_servis', untuk: 'keyboard_digital'},
  {nama: 'catatan_servis_drum_akustik',     jenis: 'catatan_servis', untuk: 'drum_akustik'},
  {nama: 'catatan_servis_angklung_sunda',   jenis: 'catatan_servis', untuk: 'angklung_sunda'},
  {nama: 'catatan_servis_biola',            jenis: 'catatan_servis', untuk: 'biola'},
  {nama: 'catatan_servis_bass_elektrik',    jenis: 'catatan_servis', untuk: 'bass_elektrik'},
  {nama: 'catatan_servis_kendang_jawa',     jenis: 'catatan_servis', untuk: 'kendang_jawa'},
  {nama: 'catatan_servis_ukulele',          jenis: 'catatan_servis', untuk: 'ukulele'},
  {nama: 'catatan_servis_piano_akustik',    jenis: 'catatan_servis', untuk: 'piano_akustik'},
  {nama: 'catatan_servis_cajon',            jenis: 'catatan_servis', untuk: 'cajon'},
  {nama: 'izin_khusus_synthesizer_analog',  jenis: 'izin_khusus',    untuk: 'synthesizer_analog'},
  {nama: 'izin_khusus_cello',               jenis: 'izin_khusus',    untuk: 'cello'}
] AS c
MERGE (node:Individual {nama: c.nama})
SET node:CatatanKondisi,
    node.jenis = c.jenis,
    node.untuk = c.untuk
WITH node, c
MATCH (k:Class {nama: c.jenis}), (a:Alat {nama: c.untuk})
MERGE (node)-[:INSTANCE_OF]->(k)
MERGE (a)-[:MEMILIKI_CATATAN]->(node)


// 7. RELASI MEMBUTUHKAN (inheritance dari kelas elektrofon + langsung dari alat)
// Kelas elektrofon membutuhkan kabel_jack -> diwariskan ke 4 alat elektrofon lewat :IS_A*0..
// 3 alat langsung membutuhkan amplifier_studio (keyboard_digital sengaja tidak)
WITH count(*) AS _
MATCH (kElektrofon:Class {nama: 'elektrofon'}), (kabel:Perangkat {nama: 'kabel_jack'})
MERGE (kElektrofon)-[:MEMBUTUHKAN]->(kabel)

WITH count(*) AS _
UNWIND ['gitar_elektrik', 'bass_elektrik', 'synthesizer_analog'] AS namaAlat
MATCH (a:Alat {nama: namaAlat}), (amp:Perangkat {nama: 'amplifier_studio'})
MERGE (a)-[:MEMBUTUHKAN]->(amp)


// 8. RELASI KOMPATIBEL_DENGAN - 6 pasangan (simpan 1 arah, query 2 arah)
WITH count(*) AS _
UNWIND [
  ['drum_akustik',   'bass_elektrik'],
  ['gitar_elektrik', 'keyboard_digital'],
  ['angklung_sunda', 'kendang_jawa'],
  ['biola',          'gitar_akustik'],
  ['piano_akustik',  'cello'],
  ['cajon',          'kendang_jawa']
] AS pair
MATCH (a:Alat {nama: pair[0]}), (b:Alat {nama: pair[1]})
MERGE (a)-[:KOMPATIBEL_DENGAN]->(b)


// 9. RELASI TINGKATAN_LANJUTAN - 4 edge langsung (dasar -> lanjutan; transitif lewat *1..)
WITH count(*) AS _
UNWIND [
  ['gitar_akustik',    'gitar_elektrik'],
  ['gitar_elektrik',   'bass_elektrik'],
  ['keyboard_digital', 'synthesizer_analog'],
  ['biola',            'cello']
] AS chain
MATCH (dasar:Alat {nama: chain[0]}), (lanjutan:Alat {nama: chain[1]})
MERGE (dasar)-[:TINGKATAN_LANJUTAN]->(lanjutan)

WITH count(*) AS _
RETURN 'Seed data selesai (idempoten)' AS status;
