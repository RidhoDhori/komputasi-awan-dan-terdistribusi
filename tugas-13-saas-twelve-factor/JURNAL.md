# Jurnal Proses — Tugas 13

## Proses audit
- **Pelanggaran yang ditemukan pertama kali:**
  - **Factor III (Config):** Kredensial sensitif yang ditulis langsung (*hardcoded*) di `bad_app.py`, yaitu `DATABASE_URL` (berisi username, password `SuperSecret123`, dan host produksi `db.internal.foodgo.com`) serta `PAYMENT_API_KEY` (`sk_live_...`).
  - **Factor III (Config):** Path file log lokal yang spesifik ke mesin macOS milik satu developer (`LOG_PATH = "/Users/developer-a/foodgo/logs/app.log"`), yang akan memicu `FileNotFoundError` di sistem operasi atau server lain.
  - **Factor II (Dependencies):** Library eksternal `requests` diimpor pada `bad_app.py`, tetapi belum ada file `requirements.txt` untuk mendeklarasikan maupun mengunci versinya.
- **Pelanggaran yang baru ketemu setelah diskusi ulang:**
  - **Factor III (Config — Endpoint & Kebocoran Log):** URL endpoint payment gateway (`https://api.paymentgateway.example.com/v1/notify`) di dalam `kirim_notifikasi_pembayaran()` ternyata juga *hardcoded* sehingga menyulitkan perpindahan antar environment (misalnya sandbox/staging ke produksi). Selain itu, baris `print(f"Menghubungkan ke database: {DATABASE_URL}")` pada blok `if __name__ == "__main__":` membocorkan kredensial database secara mentah ke stdout/log.
  - **Factor I (Codebase):** Awalnya nilai *hardcoded* hanya dipandang sebagai pelanggaran Factor III. Setelah diskusi ulang mengenai prinsip *one codebase tracked in revision control, many deploys*, disadari bahwa tercampurnya konfigurasi spesifik produksi dan path lokal developer di dalam kode sumber membuat satu codebase tidak dapat langsung di-deploy lintas environment tanpa memodifikasi kode atau membuat branch/salinan terpisah per server.
  - **Detail ketahanan kode tambahan:** Pemanggilan `requests.post()` belum dilengkapi parameter `timeout`, dan `catat_log()` belum memastikan direktori tujuan tersedia maupun menetapkan `encoding="utf-8"`.

## Proses perbaikan
- **Kendala saat membuat `fixed_app.py`:**
  - **Validasi environment variable wajib tanpa mengganggu import modul:** Awalnya pembacaan konfigurasi hanya memakai `os.getenv(...)`, yang akan mengembalikan `None` jika variabel belum diset dan berisiko memicu error tidak jelas saat runtime (misalnya header `Authorization: Bearer None`). Solusinya adalah membuat fungsi helper `get_required_env(name)` yang melempar `ValueError` dengan pesan jelas, lalu memanggil validasinya saat nilai benar-benar digunakan (di `kirim_notifikasi_pembayaran()` dan blok `__main__`) agar modul tetap aman saat di-import.
  - **Penanganan `LOG_PATH` relatif lintas sistem operasi:** Ketika `LOG_PATH` diberi nilai default relatif `"app.log"` tanpa folder, `os.path.dirname(LOG_PATH)` menghasilkan string kosong `""` sehingga memanggil `os.makedirs("", exist_ok=True)` akan error. Kendala ini diatasi dengan menambahkan pengecekan `if log_dir:` sebelum `os.makedirs(log_dir, exist_ok=True)` serta menambahkan `encoding="utf-8"` pada `open()`.
  - **Memisahkan konfigurasi wajib dan konfigurasi dengan default:** Perlu menentukan secara tegas variabel mana yang wajib diisi melalui environment variable (`DATABASE_URL`, `PAYMENT_API_KEY`) dan mana yang aman memiliki nilai default fallback sambil tetap dapat di-override (`PAYMENT_API_URL`, `LOG_PATH`).
  - **Mencegah kebocoran kredensial di stdout dan request menggantung:** Mengganti output cetak `DATABASE_URL` mentah dengan pesan status aman (`"Konfigurasi database berhasil dimuat dari environment variable."`), serta menambahkan `timeout=10` pada `requests.post()`.

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |
