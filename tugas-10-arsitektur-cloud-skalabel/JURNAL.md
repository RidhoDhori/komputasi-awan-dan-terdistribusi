# Jurnal Proses — Tugas 10

## Setup Nginx & multi-instance
- Kendala saat konfigurasi upstream: -

## Hasil Load Test Horizontal (3 instance)
- Distribusi request per instance: app1 = 100, app2 = 100, app3 = 100, ERROR = 0
- Durasi total: 1,99 detik
- Bukti: `bukti/horizontal-3-instance.txt` dan screenshot `docker compose ps` (app1-app3 dan nginx berstatus Up)
- Catatan: Nginx memakai round-robin default, jadi distribusi diharapkan hampir merata (sekitar 100 per instance).

## Hasil Setelah Scale-up (4 instance)
- Distribusi request per instance: app1 = 75, app2 = 75, app3 = 75, app4 = 75, ERROR = 0
- Durasi total: 1,33 detik (dibanding 3 instance: 1,99 detik)
- Beban per instance turun dari 100 menjadi 75 request. Bukti: `bukti/horizontal-4-instance.txt`.

## Hasil Vertical Scaling (1 instance besar)
- Konfigurasi: 1 instance `app` dengan `deploy.resources.limits` (cpus: "2", memory: 1g); hanya `app1` di upstream.
- Hasil: app1 = 300 request, ERROR = 0, durasi total 1,68 detik (horizontal 3 instance: 1,99 detik, ERROR 0; horizontal 4 instance: 1,33 detik, ERROR 0).
- Pada beban uji ini (tiap request hanya `time.sleep(0.05)`), satu instance dengan 2 CPU dan 1 GB masih sanggup menangani 300 request tanpa gagal, sehingga belum terlihat kelemahan vertical dari sisi kecepatan. Bukti: `bukti/vertical-1-instance.txt`.


## Skenario Satu Instance Dimatikan Saat Load Test
- Cara: jalankan `python load_test.py`, lalu di terminal lain `docker compose stop app2` saat test berjalan.
## Kesimpulan Pengujian Failover Load Balancer

Berdasarkan hasil pengujian terhadap **1.500 request** dengan tingkat konkurensi **30** selama **6,17 detik**, diperoleh distribusi beban sebagai berikut:

| Instance | Jumlah Request | Persentase | Status |
| :--- | :---: | :---: | :--- |
| **app1** | 635 request | 42,33% | Aktif penuh |
| **app3** | 635 request | 42,33% | Aktif penuh |
| **app2** | 230 request | 15,33% | Dihentikan di tengah pengujian |
| **ERROR** | 0 request | 0% | - |

### Analisis Kejadian

1. **Sebelum `app2` dihentikan:**  
   Load balancer mendistribusikan *traffic* secara merata ke ketiga *instance* (`app1`, `app2`, dan `app3`), sehingga `app2` sempat menangani **230 request** sebelum dimatikan.

2. **Saat `app2` dihentikan (`docker compose stop app2`):**  
   *Instance* `app2` berhenti menerima *request* baru. Load balancer segera mendeteksi bahwa `app2` tidak aktif dan secara otomatis mengalihkan seluruh sisa *traffic* secara seimbang ke *instance* yang masih berjalan (`app1` dan `app3`), dengan masing-masing menangani **635 request**.

3. **High Availability Terbukti:**  
   Tidak terjadi kegagalan (**0 error**) selama proses perpindahan beban berlangsung. Hal ini membuktikan bahwa arsitektur *load balancing* mampu menjaga ketersediaan layanan (*high availability*) meskipun salah satu *server/instance* mengalami gangguan atau mati mendadak.


## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| NO AI | ... | ... | ... | ... |
