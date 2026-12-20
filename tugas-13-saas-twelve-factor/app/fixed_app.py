"""
Tugas 13 - Contoh Aplikasi "Sesudah" Perbaikan Twelve-Factor App

Perbaikan dari bad_app.py dengan menerapkan:
- Factor I (Codebase): Satu codebase untuk semua environment tanpa nilai spesifik mesin/env.
- Factor II (Dependencies): Dependency eksternal dideklarasikan dengan versi terkunci di requirements.txt.
- Factor III (Config): Kredensial, endpoint, dan path log dibaca dari environment variable.
"""

import os
import requests


def get_required_env(name):
    """Ambil environment variable wajib; hentikan dengan pesan jelas jika belum diatur."""
    value = os.getenv(name)
    if not value:
        raise ValueError(f"Environment variable '{name}' belum diatur.")
    return value


DATABASE_URL = os.getenv("DATABASE_URL")
PAYMENT_API_KEY = os.getenv("PAYMENT_API_KEY")
PAYMENT_API_URL = os.getenv(
    "PAYMENT_API_URL", "https://api.paymentgateway.example.com/v1/notify"
)
LOG_PATH = os.getenv("LOG_PATH", "app.log")


def kirim_notifikasi_pembayaran(user_id, jumlah):
    """Kirim notifikasi ke payment gateway eksternal menggunakan konfigurasi dari env var."""
    api_key = PAYMENT_API_KEY or get_required_env("PAYMENT_API_KEY")
    response = requests.post(
        PAYMENT_API_URL,
        headers={"Authorization": f"Bearer {api_key}"},
        json={"user_id": user_id, "jumlah": jumlah},
        timeout=10,
    )
    return response.status_code


def catat_log(pesan):
    """Catat log ke file yang ditentukan melalui environment variable LOG_PATH."""
    log_dir = os.path.dirname(LOG_PATH)
    if log_dir:
        os.makedirs(log_dir, exist_ok=True)
    with open(LOG_PATH, "a", encoding="utf-8") as f:
        f.write(pesan + "\n")


if __name__ == "__main__":
    _ = DATABASE_URL or get_required_env("DATABASE_URL")
    print("Konfigurasi database berhasil dimuat dari environment variable.")
    catat_log("Aplikasi dimulai")
