# Laporan Audit Twelve-Factor App — `bad_app.py`

**Kelompok:** [nama kelompok]

## Factor I — Codebase

**Temuan:** Pada bad_app.py, nilai konfigurasi spesifik untuk lingkungan produksi (db.internal.foodgo.com, sk_live_...) dan mesin lokal developer tertentu (/Users/developer-a/...) ditulis langsung di dalam kode sumber. Akibatnya, satu codebase tidak dapat langsung di-deploy ke berbagai environment (development, staging, production) tanpa memodifikasi kode terlebih dahulu. Kondisi ini berisiko memicu pembuatan branch atau salinan kode terpisah untuk tiap server, yang melanggar prinsip one codebase tracked in revision control, many deploys.

**Perbaikan:** Memisahkan seluruh konfigurasi spesifik lingkungan dari kode sumber pada app/fixed_app.py. Dengan demikian, satu codebase yang sama di version control (Git) dapat langsung dijalankan di laptop developer mana pun maupun di server produksi hanya dengan mengubah nilai environment variable, tanpa perlu mengubah isi kode Python-nya.

## Factor II — Dependencies

**Temuan:** bad_app.py mengimpor library pihak ketiga requests (import requests), tetapi tidak mendeklarasikannya di file manifest dependency mana pun (tidak ada requirements.txt) dan tidak mengunci versinya. Aplikasi mengasumsikan package requests sudah terpasang secara global di sistem dengan versi yang kompatibel. Jika dijalankan di lingkungan baru atau server produksi, aplikasi akan gagal dengan ModuleNotFoundError atau mengalami perilaku tidak terduga jika versi requests berbeda.

**Perbaikan:** Membuat file app/requirements.txt untuk mendeklarasikan dependency secara eksplisit dengan versi yang terkunci (pinned version) agar instalasi di semua lingkungan bersifat deterministik dan konsisten:

```text
requests==2.32.3
```

## Factor III — Config

**Temuan 1:**
Kredensial sensitif dan endpoint layanan eksternal ditulis secara hardcoded di dalam kode:

1. DATABASE_URL = "postgresql://admin:SuperSecret123@db.internal.foodgo.com:5432/orders"
2. PAYMENT_API_KEY = "sk_live_4f9a8b2c1d3e4f5a6b7c8d9e0f1a2b3c"
3. URL endpoint payment gateway "https://api.paymentgateway.example.com/v1/notify" di dalam fungsi kirim_notifikasi_pembayaran.
4. Selain itu, baris print(f"Menghubungkan ke database: {DATABASE_URL}") mencetak kredensial database secara mentah ke stdout/log.

**Perbaikan 1:**
Memindahkan seluruh kredensial dan endpoint ke environment variable menggunakan os.getenv() di app/fixed_app.py:

1. DATABASE_URL dibaca dari os.getenv("DATABASE_URL").
2. PAYMENT_API_KEY dibaca dari os.getenv("PAYMENT_API_KEY").
3. PAYMENT_API_URL dibaca dari os.getenv("PAYMENT_API_URL", "https://api.paymentgateway.example.com/v1/notify").
4. Menambahkan fungsi validasi get_required_env(name) agar aplikasi berhenti dengan pesan error yang jelas (ValueError) jika variabel wajib belum diatur.
5. Menghapus pencetakan DATABASE_URL mentah ke stdout dan menggantinya dengan pesan aman: "Konfigurasi database berhasil dimuat dari environment variable.".

**Temuan 2:** 
Path file log ditulis secara hardcoded mengikuti struktur direktori lokal macOS milik satu developer:

1. LOG_PATH = "/Users/developer-a/foodgo/logs/app.log"

Path ini tidak akan ditemukan di mesin developer lain (misalnya Windows/Linux) maupun di server produksi, sehingga fungsi catat_log() akan gagal dengan FileNotFoundError.

**Perbaikan 2:** 
1. Mengubah LOG_PATH agar dibaca dari environment variable os.getenv("LOG_PATH", "app.log") dengan nilai default relatif yang aman lintas sistem operasi.
2. Menambahkan os.makedirs(log_dir, exist_ok=True) di dalam catat_log() agar direktori log otomatis dibuat jika belum ada, serta menyertakan encoding="utf-8".

**Mengapa Environment Variable Lebih Baik daripada Hardcoded Config?**
Menyimpan konfigurasi di environment variable memisahkan kode (yang sama di semua tempat) dari konfigurasi (yang berbeda antar environment). Keunggulannya:

1. Keamanan: Kredensial tidak tersimpan di riwayat Git (commit history), sehingga tidak ikut tersebar saat kode dibagikan.
2. Portabilitas: Aplikasi bisa langsung pindah dari laptop developer ke staging atau production tanpa edit kode.
3. Kemudahan Rotasi: Jika API key atau password database perlu diganti, cukup ubah environment variable di server lalu restart aplikasi, tanpa perlu rebuild atau commit kode baru.

**Skenario Konkret Kegagalan jika Dilanggar:**

1. Kebocoran Kredensial di Repo Publik: Jika bad_app.py di-push ke repositori GitHub publik (atau repositori internal yang bocor), bot otomatis dapat memindai PAYMENT_API_KEY (sk_live_...) dan DATABASE_URL dalam hitungan detik. Akibatnya, penyerang bisa mengakses database produksi atau menyalahgunakan payment gateway.
2. Crash Lintas Lingkungan ("Works on My Machine"): Ketika kode dijalankan di server Linux produksi atau laptop rekan tim yang memakai Windows, aplikasi langsung crash saat memanggil catat_log() karena direktori /Users/developer-a/foodgo/logs/ tidak pernah ada di sistem tersebut.
3. Kesalahan Target Environment: Saat developer melakukan pengujian lokal menggunakan bad_app.py, kode secara tidak sengaja terhubung langsung ke database dan API payment production (sk_live), sehingga data uji coba dapat merusak data transaksi asli pelanggan.

## Ringkasan Perubahan di `fixed_app.py`
1. Menambahkan modul os untuk membaca environment variable dan mengelola direktori file.
2. Menambahkan fungsi get_required_env(name) untuk memvalidasi bahwa environment variable wajib (DATABASE_URL, PAYMENT_API_KEY) sudah terisi sebelum digunakan.
3. Menghapus seluruh kredensial, URL, dan path hardcoded (DATABASE_URL, PAYMENT_API_KEY, PAYMENT_API_URL, LOG_PATH) dan menggantinya dengan os.getenv(...).
4. Menambahkan timeout=10 pada pemanggilan requests.post() agar request eksternal tidak menggantung tanpa batas waktu.
5. Memperbaiki fungsi catat_log() dengan pembuatan direktori otomatis (os.makedirs(..., exist_ok=True)) dan penentuan encoding="utf-8".
6. Menghapus kebocoran kredensial di stdout dengan tidak lagi mencetak isi DATABASE_URL pada blok if __name__ == "__main__":.
7. Menambahkan app/requirements.txt dengan versi terkunci (requests==2.32.3) untuk memenuhi Factor II (Dependencies).
