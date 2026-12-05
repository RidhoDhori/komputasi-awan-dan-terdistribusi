#!/bin/bash
# Tugas 11 - Script Otomasi Perusahaan
#
# Pilih SATU skenario di bawah (atau buat versi kalian sendiri, jelaskan di README.md):
#   1. Backup otomatis terjadwal
#   2. Log rotation & cleanup
#   3. Health check periodik
#
# Skeleton ini memberi kerangka umum. Isi TODO sesuai skenario pilihan kelompok.

set -euo pipefail

LOG_FILE="/opt/provision/provision.log"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

log "Provisioning dimulai - simulasi VM baru menyala"

# TODO 1: implementasikan skenario otomasi yang kalian pilih di sini.
# Contoh skenario Backup:
#   SOURCE_DIR="/data/penting"
#   BACKUP_DIR="/data/backup"
#   mkdir -p "$SOURCE_DIR" "$BACKUP_DIR"
#   cp -r "$SOURCE_DIR"/* "$BACKUP_DIR/backup-$(date +%Y%m%d-%H%M%S)/" 2>/dev/null || true
#   log "Backup selesai ke $BACKUP_DIR"
#
# Contoh skenario Log Rotation:
#   LOG_DIR="/var/log/aplikasi"
#   find "$LOG_DIR" -type f -mtime +7 -exec rm {} \;
#   log "Log lebih dari 7 hari dibersihkan"
#
# Contoh skenario Health Check:
#   while true; do
#     if ! curl -sf http://localhost:8000/health > /dev/null; then
#       log "PERINGATAN: service tidak merespons!"
#     else
#       log "Service sehat"
#     fi
#     sleep 30
#   done

SOURCE_DIR="/data/penting"
BACKUP_DIR="/data/backup"
BACKUP_SCRIPT="/opt/provision/backup_job.sh"

mkdir -p "$SOURCE_DIR" "$BACKUP_DIR"

if [ -z "$(ls -A "$SOURCE_DIR")" ]; then
    echo "Laporan Transaksi Harian - $(date '+%Y-%m-%d %H:%M:%S')" > "$SOURCE_DIR/laporan_keuangan.txt"
    printf "id,nama_klien,status\n1,PT Nusantara Digital,Aktif\n2,CV Maju Bersama,Aktif\n" > "$SOURCE_DIR/data_pelanggan.csv"
    log "Data simulasi dibuat di $SOURCE_DIR"
fi

cat << 'EOF' > "$BACKUP_SCRIPT"
#!/bin/bash
set -euo pipefail
export PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin

SOURCE_DIR="/data/penting"
BACKUP_DIR="/data/backup"
LOG_FILE="/opt/provision/provision.log"
TARGET_DIR="$BACKUP_DIR/backup-$(date '+%Y%m%d-%H%M%S')"

mkdir -p "$TARGET_DIR"
rsync -a "$SOURCE_DIR/" "$TARGET_DIR/"
FILE_COUNT=$(find "$TARGET_DIR" -type f | wc -l)

echo "$(date '+%Y-%m-%d %H:%M:%S') - [BACKUP] Berhasil menyalin $FILE_COUNT file ke $TARGET_DIR" >> "$LOG_FILE"
EOF

chmod +x "$BACKUP_SCRIPT"
"$BACKUP_SCRIPT"
log "Backup awal selesai ke $BACKUP_DIR"

cat << EOF > /etc/cron.d/company-backup
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
* * * * * root $BACKUP_SCRIPT
EOF
chmod 0644 /etc/cron.d/company-backup

cron
log "Layanan cron aktif - backup otomatis dijadwalkan setiap 1 menit"

log "Provisioning selesai"

# Jaga container tetap hidup agar bisa diamati (hapus baris ini jika skenario
# kalian memang dimaksudkan untuk exit setelah selesai, mis. one-shot backup).
tail -f /dev/null