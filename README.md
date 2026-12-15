# Laporan Analisa Klasifikasi Alat Musik dan Aturan Peminjaman Studio Musik

| Nama | NRP |
|---|---|
|Ananda Faris Ghazi Ramadhan|5025231280|
|Muhammad Zahran Rizki Primanda|5025241107|
|Rafly Al Fahrezi|5025241131


**Contact Person Kelompok: 087723873537**
---

**Pasangan Model**
• Pasangan C : Rule-based (SWI-Prolog) dan Knowledge Graph (Neo4j + Cypher)

**Deskripsi Domain**
Domain Klasifikasi Alat Musik dan Aturan Peminjaman Studio Musik memodelkan pengelompokan
alat musik berdasarkan sumber bunyi, cara memainkan, dan fungsi musikalnya, beserta kebutuhan
perangkat pendukung, kelayakan peminjaman, dan status kondisi unit di lingkungan studio
musik. Ruang lingkup mencakup taksonomi instrumen (idiofon, aerofon, kordofon, membranofon,
elektrofon serta cara memainkannya), peran fungsi (melodis, harmonis, ritmis), rantai tingkatan/
kompatibilitas, aturan pengecualian (alat elektrofon dengan speaker internal dan izin peminjaman
luar), serta penanganan kasus saat data servis/kalibrasi atau syarat belum tercatat. Domain ini
tidak memodelkan industri rekaman komersial (album, label, royalti, genre musik), jadwal reservasi
ruangan per jam, maupun transaksi pembayaran sewa studio.

---

**Matrik CQ Sementara**

| CQ | Pertanyaan | Model 1 | Model 2 | Catatan |
|---|---|---|---|---|
|01|Alat musik apa saja yang termasuk kategori Elektrofon beserta status kebutuhan daya listriknya?|Penuh|Penuh|Hasilnya sama, beda cara pencarian|
|02|Alat musik apa saja yang memiliki fungsi Harmonis atau Ritmis?|Penuh|Penuh|Hasilnya sama, beda cara pencarian|
|03|Perangkat pendukung apa saja yang dibutuhkan secara langsung maupun diwariskan oleh suatu alat musik/subkelas?|Penuh|Penuh|Hasilnya sama, beda cara pencarian|
|04|Rantai tingkatan lanjutan apa saja yang muncul secara transitif/rekursif dari suatu alat musik dasar?|Penuh|Penuh|Hasilnya sama, beda cara pencarian|
|05|Alat musik apa saja yang tergolong siap pakai tanpa amplifier eksternal berdasarkan definisi/aturan kelas?|Penuh|Penuh|Hasilnya sama, beda cara pencarian|
|06|Apakah suatu alat musik Elektrofon atau instrumen tertentu tetap dapat dipakai/dipinjam karena memiliki pengecualian(speakerInternal atau IzinKhusus)?|Penuh|Penuh|Hasilnya sama, beda cara pencarian|
|07|Alat musik mana saja yang belum dapat dipastikan kelayakan kondisinya karena data servis/pemeriksaan belum tercatat?|Penuh|Penuh|Hasilnya sama, beda cara pencarian|
|08|Pengguna mana saja yang belum dapat dipastikan hak peminjaman lanjutan/luar studio karena data syarat atau izin belum tercatat?|Penuh|Penuh|Hasilnya sama, beda cara pencarian|
|09|Alat musik mana saja yang layak dipinjam oleh anggota tertentu setelah menggabungkan aturan tingkat keahlian, pengecualian, dan ketiadaan catatan masalah?|Penuh|Penuh|Hasilnya sama, beda cara pencarian|
