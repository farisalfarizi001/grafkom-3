#!/usr/bin/env bash
# Module 3 -- jalankan seluruh pipeline sekali jalan, lalu buka viewer di browser.
# Pemakaian (dari folder Module3):  bash jalankan.sh
set -euo pipefail
cd "$(dirname "$0")"

# 1) Siapkan venv + dependensi (aman diulang; tidak perlu `source activate`)
if [ ! -x .venv/bin/python ]; then
  python3 -m venv .venv
fi
.venv/bin/python -m pip install -q -r requirements.txt

# 2) Jalankan semua bagian project
.venv/bin/python make_model.py
.venv/bin/python tests.py
.venv/bin/python worked_example.py
.venv/bin/python raster3d.py --model data/pusaka_model.obj --w 512 --h 512
.venv/bin/python raytrace.py --model data/pusaka_model.obj --w 512 --h 512
.venv/bin/python compare.py out/temple_raster.ppm out/temple_rt.ppm
.venv/bin/python broken_scene.py --all

# 3) Nyalakan HTTP server lokal + buka viewer di browser
PORT=8000
while lsof -nP -iTCP:"$PORT" -sTCP:LISTEN >/dev/null 2>&1; do
  PORT=$((PORT + 1))
done

.venv/bin/python -m http.server "$PORT" >/dev/null 2>&1 &
SERVER_PID=$!
sleep 1

URL="http://localhost:$PORT/web/"
echo
echo "Viewer terbuka di browser: $URL"
echo "Tekan Ctrl+C di terminal ini untuk menghentikan server."
if command -v open >/dev/null 2>&1; then
  open "$URL"
elif command -v xdg-open >/dev/null 2>&1; then
  xdg-open "$URL"
fi

# Tetap di sini sampai Ctrl+C (server ikut berhenti)
trap 'kill "$SERVER_PID" 2>/dev/null || true' INT TERM EXIT
wait "$SERVER_PID"
