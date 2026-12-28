"""
Tugas 12 - Aplikasi Flask sederhana untuk dideploy ke platform PaaS.
"""

import os
import datetime
from flask import Flask, jsonify

app = Flask(__name__)

NAMA_KELOMPOK = "Kelompok-7-JosJis"

# Tambahan: nama kelompok bisa diatur lewat environment variable di dashboard PaaS.
NAMA_KELOMPOK = os.environ.get("NAMA_KELOMPOK", "Kelompok-7-JosJis")

# Tambahan: server PaaS umumnya memakai UTC, jadi waktu ditampilkan dalam WIB (UTC+7).
WIB = datetime.timezone(datetime.timedelta(hours=7), "WIB")


@app.route("/")
def index():
    # TODO 1: kembalikan response yang menampilkan NAMA_KELOMPOK dan
    # waktu server saat ini (datetime.datetime.now()).
    waktu = datetime.datetime.now(WIB).strftime("%d-%m-%Y %H:%M:%S %Z")
    return (
        "<h1>FoodGo - Tugas 12 PaaS</h1>"
        f"<p>Kelompok: {NAMA_KELOMPOK}</p>"
        f"<p>Waktu server: {waktu}</p>"
        '<p><a href="/health">Cek status aplikasi</a></p>'
    )
    return f"TODO: tampilkan info kelompok - {NAMA_KELOMPOK}"


@app.route("/health")
def health():
    # TODO 2: kembalikan JSON status sehat, mis. {"status": "ok", "timestamp": ...}
    return jsonify({"status": "ok", "timestamp": datetime.datetime.now(WIB).isoformat()})
    return jsonify({"status": "TODO"})


if __name__ == "__main__":
    # Platform PaaS umumnya menyediakan PORT lewat environment variable.
    port = int(os.environ.get("PORT", 5000))
    app.run(host="0.0.0.0", port=port)