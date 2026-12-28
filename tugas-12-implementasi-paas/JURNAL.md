# Jurnal Proses — Tugas 12

## Platform PaaS dipilih
- Nama platform & alasan: ...
- Jawaban: Render. Ada free tier Web Service tanpa kartu kredit, terhubung ke repo GitHub, dan HTTPS otomatis.

## Kendala saat deploy
- Error build/start yang ditemui dan cara mengatasinya: ...

### Langkah konfigurasi di dashboard (centang setelah dilakukan)
- [ ] Daftar Render dengan akun GitHub
- [ ] New > Web Service, pilih repo
- [ ] Root Directory: `tugas-12-implementasi-paas/app`
- [ ] Build Command: `pip install -r requirements.txt`
- [ ] Start Command: `gunicorn app:app`
- [ ] Instance Type: Free
- [ ] Environment Variable: `NAMA_KELOMPOK`
- [ ] Deploy, lalu cek log build dan `/health`

## Link aplikasi aktif
- ...

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |