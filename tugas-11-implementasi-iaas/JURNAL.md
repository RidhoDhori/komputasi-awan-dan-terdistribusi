# Jurnal Proses — Tugas 11

## Pemilihan skenario otomasi
- **Skenario dipilih:** **Backup otomatis terjadwal** menggunakan `cron` dan `rsync` di dalam container Linux `ubuntu:22.04` (image `foodgo-custom-vm`, dijalankan pada container `vm-backup`).
- **Alasan pemilihan:**
  - Sesuai dengan studi kasus perusahaan yang membutuhkan server Linux kustom berbiaya minimal untuk menjalankan script otomasi internal secara rutin.
  - Skenario backup otomatis merepresentasikan tanggung jawab pengguna pada model **IaaS** (*Shared Responsibility Model* di `README.md`): memilih *Guest OS* (`ubuntu:22.04`), memasang utilitas sistem (`cron`, `rsync`), membuat skrip *provisioning* (`provision.sh`), mendaftarkan jadwal sistem (`/etc/cron.d/company-backup`), serta mengelola direktori data perusahaan (`/data/penting` dan `/data/backup`).
  - Penggunaan `rsync -a` yang dijadwalkan setiap 1 menit (`* * * * *`) ke subdirektori bertimestamp (`backup-YYYYMMDD-HHMMSS`) memudahkan verifikasi hasil penyalinan file secara bertahap dan terukur.

## Kendala saat build/run
- **Salah direktori kerja saat `docker build` pertama (`bukti/docker_build.png`):**
  - Perintah `docker build -t foodgo-custom-vm .` sempat dijalankan dari direktori root repositori (`D:\komputasi-awan-dan-terdistribusi>`), sehingga gagal dalam 0,1 detik dengan galat `ERROR: failed to build: failed to solve: failed to read dockerfile: open Dockerfile: no such file or directory`.
  - **Solusi:** Berpindah ke direktori tugas (`cd tugas-11-implementasi-iaas`) terlebih dahulu, lalu menjalankan ulang `docker build -t foodgo-custom-vm .`. Build berhasil (10/10 langkah) dalam 35,8 detik.
- **Penyesuaian daemon `cron` agar container tetap berjalan (`provision.sh` & `README.md`):**
  - Karena container Docker standar tidak menjalankan *init system* penuh seperti `systemd`, proses `cron` berjalan di latar belakang dan tidak menahan proses utama (PID 1).
  - **Solusi:** Menambahkan `tail -f /dev/null` di akhir `provision.sh` agar container tetap hidup setelah provisioning awal selesai, serta mendefinisikan `PATH` secara eksplisit dan mengatur izin `chmod 0644` pada `/etc/cron.d/company-backup` agar jadwal cron dieksekusi dengan benar.

## Bukti otomasi berjalan
- **Build image (`bukti/docker_build.png`):** Setelah berpindah ke `tugas-11-implementasi-iaas`, image `foodgo-custom-vm` berhasil dibangun dari `ubuntu:22.04` (install `cron` dan `rsync`, copy & `chmod +x provision.sh`) dalam 35,8 detik.
- **Log eksekusi provisioning & cron (`bukti/provision.log` dan `bukti/log_backup.png`):**
  - Pada `2026-12-05 15:39:38`, container (`vm-backup`) memulai provisioning, membuat data simulasi di `/data/penting`, dan melakukan backup awal 2 file ke `/data/backup/backup-20261205-153938`, lalu mengaktifkan layanan `cron` pada `15:39:39`.
  - Selanjutnya `cron` menjalankan `/opt/provision/backup_job.sh` otomatis setiap 1 menit (terlihat di screenshot `bukti/log_backup.png` sampai `15:42:01`, dan tercatat lengkap di `bukti/provision.log` hingga `15:44:01`):
    - `2026-12-05 15:40:01` → `/data/backup/backup-20261205-154001` (2 file)
    - `2026-12-05 15:41:01` → `/data/backup/backup-20261205-154101` (2 file)
    - `2026-12-05 15:42:01` → `/data/backup/backup-20261205-154201` (2 file)
    - `2026-12-05 15:43:01` → `/data/backup/backup-20261205-154301` (2 file)
    - `2026-12-05 15:44:01` → `/data/backup/backup-20261205-154401` (2 file)
  - Total tercatat **6 folder backup** (1 backup awal saat startup + 5 backup otomatis oleh `cron`).
- **Verifikasi isi direktori backup (`bukti/verifikasi_folder_backup.png`):**
  - Hasil `ls -la /data/backup` dan `find /data/backup` pada pukul `15:42` menunjukkan seluruh folder backup (`backup-20261205-153938`, `backup-20261205-154001`, `backup-20261205-154101`, dan `backup-20261205-154201`) benar-benar terbuat dan masing-masing berisi dua file utuh: `data_pelanggan.csv` dan `laporan_keuangan.txt`.

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 2026-12-06 | Gemini | Bagaimana cara dockernya bisa berjalan dan bagaimana cara agar buktinya bisa terkumpul? | Menjelaskan alur membangun dan menjalankan container dari `Dockerfile` (`docker build` dan `docker run`) dengan memasang package pendukung, menjadikan `provision.sh` sebagai *entrypoint* agar otomasi aktif saat container menyala, serta opsi mengumpulkan bukti eksekusi ke `bukti/` (misalnya menyalin `/opt/provision/provision.log` via `docker cp` atau *bind mount* `-v`, disertai tangkapan layar/output terminal proses otomasi). | Saran alur tersebut dipakai sebagai panduan langkah kerja untuk melengkapi `Dockerfile` dan `provision.sh` secara mandiri, menjalankan container di lokal, serta mengumpulkan output log (`/opt/provision/provision.log`) dan tangkapan layar eksekusi ke folder `bukti/`. |
