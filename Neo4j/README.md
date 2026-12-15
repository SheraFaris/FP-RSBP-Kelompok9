# Implementasi Knowledge Graph dengan Neo4j

## Isi Folder

| File | Keterangan |
|---|---|
| `01_constraints.cypher` | Constraint `UNIQUE` untuk properti `nama` pada `:Class`, `:Individual`, dan `:Fungsi` |
| `02_seed_data.cypher` | Skrip idempoten (`MERGE`) untuk memuat 25 kelas, 43 individu, 3 fungsi, dan seluruh 7 tipe relasi |
| `03_queries_cq.cypher` | Query Cypher untuk CQ1–CQ9 + query verifikasi (jumlah node, multiple inheritance, simetris, `shortestPath`) |
