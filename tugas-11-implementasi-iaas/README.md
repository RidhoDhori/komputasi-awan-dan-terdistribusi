# Tugas 11 (Pekan 11) — Implementasi IaaS

**Materi terkait:** Infrastructure as a Service (IaaS).

## Studi Kasus

Sebuah perusahaan butuh **server Linux kustom** untuk menjalankan script otomasi internal (mis. backup rutin, pembersihan log, health check) dengan **biaya minimal**.

## Kenapa Docker, Bukan AWS/Azure Free Tier?

Materi IaaS biasanya diajarkan dengan provisioning VM sungguhan di AWS EC2/Azure Free Tier. Di kelas ini, kita **sengaja mengganti dengan Docker container** sebagai simulasi VM, supaya:
- Tidak ada risiko tidak sengaja kena biaya (VM cloud tetap bisa menagih walau "free tier" jika lupa dimatikan, kena data transfer, dsb).
- Tidak perlu kartu kredit/verifikasi identitas untuk daftar akun cloud.
- Semua bisa dikerjakan offline di laptop, kapan saja, tanpa kuota internet besar.

**Konsekuensi yang harus kalian sadari dan analisis** (bagian penting dari penilaian tugas ini): container Docker **bukan virtualisasi penuh** seperti VM sungguhan — container berbagi kernel dengan host, sedangkan VM (baik on-premise via VirtualBox maupun di cloud) punya kernel sendiri yang terisolasi penuh lewat hypervisor. Ini akan kalian bahas di bagian analisis.

## Tugas Kelompok

1. Buat `Dockerfile` yang mensimulasikan "VM Linux kustom" — mulai dari base image OS penuh (bukan `-slim`/`-alpine`), lalu install tools yang dibutuhkan skrip otomasi kalian (mis. `cron`, `rsync`, `curl`).
2. Tulis `provision.sh` — script Bash otomasi **perusahaan** yang benar-benar berguna, pilih salah satu skenario (atau buat versi kalian sendiri, jelaskan di README):
   - **Backup otomatis**: mem-backup sebuah folder ke folder lain terjadwal (pakai `cron`).
   - **Log rotation & cleanup**: menghapus/mengompres log lebih dari N hari.
   - **Health check**: mengecek periodik apakah sebuah service (mis. port tertentu) masih hidup, dan mencatat ke file log jika mati.
3. `Dockerfile` harus meng-copy `provision.sh` ke dalam image dan menjalankannya sebagai bagian dari startup container (simulasi: begitu "VM" menyala, otomasi langsung aktif — seperti *user data script* di EC2).
4. Buktikan otomasi benar-benar berjalan di dalam container (mis. tunjukkan file backup baru muncul, atau log rotation terjadi, atau health check mendeteksi service mati) — screenshot/log di `bukti/`.

## Cara Menjalankan

```bash
docker build -t foodgo-custom-vm .
docker run --rm -it foodgo-custom-vm
```

## Analisis yang Wajib Ditulis di `README.md`

1. Jelaskan mengapa skenario ini termasuk **IaaS** (bukan PaaS/SaaS) — kaitkan dengan siapa yang bertanggung jawab mengelola apa (OS, runtime, aplikasi) di model IaaS.
2. Jelaskan **perbedaan Docker container vs VM sungguhan** (isolasi kernel, overhead, use case mana yang lebih cocok untuk container vs VM) — dan kapan simulasi Docker ini **tidak cukup** merepresentasikan IaaS asli (mis. jika perusahaan butuh kernel Linux custom atau OS berbeda dari host).
3. Estimasi kasar: jika ini benar-benar di-deploy ke VM cloud (mis. AWS EC2 t2.micro Free Tier), instance seperti apa yang dibutuhkan dan berapa biayanya jika keluar dari batas free tier?


## Struktur Submission

```
tugas-11-implementasi-iaas/
├── README.md      # Analisis IaaS + perbedaan Docker vs VM
├── JURNAL.md
├── Dockerfile
├── provision.sh
└── bukti/          # Bukti otomasi berjalan (log, screenshot)
```

## Rubrik Penilaian (Tugas 11)

| Komponen | Bobot | Kriteria |
|---|---|---|
| `Dockerfile` valid & ter-build | 20% | Image berhasil dibangun dari base OS penuh |
| Script otomasi benar-benar berfungsi | 35% | Bukti nyata (log/screenshot) otomasi berjalan sesuai skenario dipilih |
| Analisis IaaS & keterbatasan simulasi Docker | 30% | Paham perbedaan container vs VM, bukan sekadar definisi |
| Proses & kontribusi kelompok | 15% | `JURNAL.md`, commit history |

## Batasan Penggunaan AI (Level 2)

Kebijakan **Level 2 (AI Assisted Idea Generation & Structuring)** berlaku — lihat [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Boleh bertanya opsi skenario otomasi apa saja yang umum dipakai; **tidak boleh** meminta AI menuliskan isi `provision.sh` atau `Dockerfile` secara lengkap. Catat pemakaian AI di "Log Penggunaan AI" pada `JURNAL.md`.

- `JURNAL.md` wajib menjelaskan fungsi tiap bagian `provision.sh` yang kalian tulis, termasuk apa yang terjadi jika salah satu baris dihapus (coba sendiri dan catat hasilnya).

## Analisis Implementasi IaaS

### 1. Mengapa Skenario Ini Termasuk IaaS (Bukan PaaS atau SaaS)

Skenario penyediaan server Linux kustom untuk menjalankan backup otomatis terjadwal termasuk dalam kategori **Infrastructure as a Service (IaaS)** berdasarkan pembagian tanggung jawab pengelolaan (*Shared Responsibility Model*) antara penyedia infrastruktur dan pengguna.

| Lapisan Sistem | Pengelola pada IaaS | Implementasi pada Tugas Ini |
| :--- | :--- | :--- |
| Perangkat keras fisik, jaringan, penyimpanan fisik, dan virtualisasi | Penyedia Cloud | Laptop host dan Docker Engine |
| Sistem Operasi (*Guest OS*) | Pengguna | Memilih base image `ubuntu:22.04` secara mandiri |
| Paket sistem, daemon, dan utilitas | Pengguna | Memperbarui repository dan memasang `cron` serta `rsync` via `apt-get` |
| Konfigurasi sistem & *provisioning* | Pengguna | Menulis `provision.sh`, mengatur izin `chmod`, dan mendaftarkan jadwal di `/etc/cron.d/company-backup` |
| Aplikasi & Data | Pengguna | Mengelola direktori `/data/penting`, `/data/backup`, serta script `backup_job.sh` |

Pada model **IaaS**, penyedia hanya menyerahkan sumber daya komputasi mentah, sementara seluruh konfigurasi dari level sistem operasi hingga data menjadi kendali dan tanggung jawab penuh perusahaan.

Skenario ini **bukan PaaS** (seperti Heroku, Railway, atau Google App Engine) karena pada PaaS sistem operasi, *runtime*, dan pembaruan paket dikelola sepenuhnya oleh penyedia; pengguna tidak memasang paket lewat `apt-get` ataupun menyalakan daemon `cron` secara manual. Skenario ini juga **bukan SaaS** (seperti Google Drive, Dropbox, atau AWS Backup sebagai layanan jadi) karena perusahaan tidak sekadar memakai fitur backup siap pakai lewat antarmuka web, melainkan merakit dan mengelola sendiri server Linux beserta skrip otomasinya dari awal.

---

### 2. Perbedaan Docker Container vs Virtual Machine (VM) Sungguhan

Meskipun Docker digunakan dalam tugas ini untuk mensimulasikan VM agar bebas biaya dan dapat dijalankan secara lokal, arsitektur keduanya berbeda secara mendasar.

| Aspek | Docker Container (Simulasi) | Virtual Machine / VM (IaaS Asli) |
| :--- | :--- | :--- |
| **Isolasi Kernel** | Berbagi satu kernel OS yang sama dengan host; isolasi hanya di level proses melalui *namespaces* dan *cgroups*. | Memiliki kernel dan *Guest OS* sendiri yang terisolasi penuh melalui *hypervisor* (seperti KVM, Nitro, atau VirtualBox). |
| **Overhead Resource** | Sangat ringan (hanya memakan RAM dan CPU sesuai proses aktif, mulai puluhan MB). | Lebih berat karena harus mengalokasikan RAM, vCPU, dan ruang disk khusus untuk menjalankan seluruh OS tamu. |
| **Waktu Booting** | Hitungan milidetik hingga beberapa detik. | Hitungan puluhan detik hingga beberapa menit karena harus melalui proses boot OS penuh. |
| **Ukuran & Portabilitas** | Image relatif kecil (ratusan MB) dan mudah dipindahkan antarmesin. | Image disk VM berukuran besar (umumnya beberapa GB hingga puluhan GB). |
| **Use Case yang Cocok** | *Microservices*, lingkungan pengembangan yang seragam, pipeline CI/CD, dan menjalankan aplikasi ringan dengan kepadatan tinggi. | Beban kerja *multi-tenant* dengan kebutuhan keamanan ketat, aplikasi *legacy* yang terikat OS tertentu, atau server yang membutuhkan kontrol penuh hingga level kernel. |

#### Kapan Simulasi Docker Tidak Cukup Merepresentasikan IaaS Asli

Simulasi menggunakan container memiliki keterbatasan nyata dan tidak dapat menggantikan VM IaaS sungguhan pada beberapa kondisi berikut:

- **Kebutuhan Kernel Linux Kustom atau Modul Kernel:** Perusahaan yang perlu mengompilasi kernel versi khusus, memuat *kernel module* (seperti *driver* perangkat khusus atau modul jaringan tertentu), atau mengubah parameter kernel tingkat sistem tidak dapat melakukannya secara bebas di dalam container karena kernel dipakai bersama dengan host.
- **Kebutuhan Sistem Operasi Berbeda dari Host:** Container Linux selalu bergantung pada kernel Linux. Jika perusahaan perlu menjalankan Windows Server secara *native* di atas server fisik Linux (atau menjalankan distribusi BSD seperti FreeBSD), dibutuhkan virtualisasi penuh berbasis VM.
- **Kebutuhan Isolasi Keamanan Tingkat Tinggi (*Multi-Tenancy*):** Karena seluruh container berbagi kernel yang sama, celah keamanan pada kernel (*kernel exploit*) di satu container berisiko menembus host dan berdampak pada container lain. Pada VM, lapisan *hypervisor* memberi batas isolasi perangkat keras yang jauh lebih kuat.
- **Operasional Server Penuh (`systemd`, Manajemen Disk, dan Jaringan Layer-2):** Pada simulasi tugas ini, daemon `cron` harus dijalankan secara manual dan container ditahan dengan `tail -f /dev/null` karena container standar tidak menjalankan *init system* penuh seperti `systemd`. Selain itu, VM sungguhan memiliki *block storage* terpisah (untuk partisi disk, enkripsi volume, atau LVM) serta antarmuka jaringan virtual tersendiri yang tidak direplikasi sepenuhnya oleh container standar.

---

### 3. Estimasi Deploy ke VM Cloud (AWS EC2)

Untuk menjalankan skrip backup berbasis `cron` dan `rsync` pada lingkungan produksi kecil dengan kebutuhan CPU dan memori yang rendah, spesifikasi yang sesuai pada AWS EC2 adalah sebagai berikut:

- **Tipe Instance:** **`t2.micro`** (1 vCPU, 1 GB RAM) atau generasi terbarunya **`t3.micro`** (2 vCPU, 1 GB RAM) dengan sistem operasi Ubuntu Server 22.04 LTS. Keduanya cukup memadai karena proses `cron` hanya aktif sesaat saat jadwal berjalan dan `rsync` bekerja efisien secara inkremental.
- **Penyimpanan (*Storage*):** **Amazon EBS `gp3` sebesar 20 GB** (sekitar 5–8 GB untuk sistem operasi dan log, sisanya untuk direktori data serta retensi folder hasil backup).
- **Cakupan Free Tier:** Pada akun baru AWS (12 bulan pertama), tersedia kuota gratis 750 jam/bulan untuk instance `t2.micro` atau `t3.micro` (cukup untuk 1 VM aktif 24/7 selama sebulan penuh) serta 30 GB penyimpanan EBS gratis. Selama beban tetap di bawah batas tersebut dan tidak ada transfer data keluar yang besar, biayanya **$0/bulan**.

#### Estimasi Biaya Setelah Keluar dari Free Tier

Dengan asumsi deployment dilakukan di region **Asia Pacific (Singapore / `ap-southeast-1`)** menggunakan skema tarif *On-Demand* (730 jam aktif per bulan):

| Komponen Biaya | Spesifikasi | Tarif Estimasi | Perkiraan Biaya / Bulan |
| :--- | :--- | :--- | :--- |
| **Compute (Pilihan A: `t2.micro`)** | 1 vCPU, 1 GB RAM | ~$0,0146 / jam × 730 jam | **~$10,66** |
| **Compute (Pilihan B: `t3.micro`)** | 2 vCPU, 1 GB RAM | ~$0,0132 / jam × 730 jam | **~$9,64** |
| **Storage (EBS `gp3`)** | 20 GB SSD | ~$0,096 / GB-bulan × 20 GB | **~$1,92** |
| **Public IPv4 Address** | 1 alamat IPv4 publik (jika VM diakses langsung dari internet) | ~$0,005 / jam × 730 jam | **~$3,65** |
| **Data Transfer Out** | 100 GB pertama gratis per bulan (backup lokal di disk VM tidak kena biaya) | $0 | **$0,00** |

Secara keseluruhan, biaya operasional per bulan setelah melewati masa Free Tier berkisar antara **$11,56 – $12,58/bulan** (sekitar Rp185.000 – Rp205.000/bulan) tanpa IPv4 publik permanen, atau sekitar **$15,21 – $16,23/bulan** (sekitar Rp245.000 – Rp265.000/bulan) jika menyertakan 1 alamat IPv4 publik. Untuk penggunaan jangka panjang di perusahaan, biaya *compute* tersebut masih dapat ditekan sekitar 30–40% menggunakan skema *Compute Savings Plans* atau *Reserved Instances* berdurasi 1 tahun, dan penyimpanan backup lama sebaiknya dipindahkan ke Amazon S3 agar kapasitas EBS tidak terus membengkak.