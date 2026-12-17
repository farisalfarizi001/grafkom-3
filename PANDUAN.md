# Panduan Menjalankan Project Module 3

Panduan **copy-paste** untuk menjalankan project Grafika Komputer — Module 3
(transformasi 3D, proyeksi, rasterizer z-buffer, ray tracer, viewer Three.js).

> **Sebelum mulai:** pastikan terminal sedang berada di folder root project ini
> (`Module3/`). Kalau belum:
> ```bash
> cd "/Users/hersanda/SEMESTER 5/GRAFIKA KOMPUTER/Module3"
> ```
> Semua perintah di panduan ini memakai `.venv/bin/python`, jadi bisa langsung
> di-copy-paste **tanpa perlu `source ... activate`** dan aman di macOS
> (di macOS tidak ada perintah `python` global, hanya `python3`).

---

## 1. Cara Paling Cepat — Satu Perintah, Langsung Buka Browser

Copy **satu baris** ini, tempel di terminal (dari folder root `Module3/`),
tekan Enter:

```bash
bash jalankan.sh
```

Yang terjadi otomatis, berurutan:

1. Bikin/cek `.venv` + install dependensi (`numpy`, `pillow`)
2. Generate model + tekstur → `make_model.py`
3. Jalankan `tests.py` (harus `ALL CHECKS PASSED`) + `worked_example.py`
4. Render rasterizer → `out/temple_raster.ppm` + `out/temple_depth.ppm`
5. Render ray tracer → `out/temple_rt.ppm`
6. `compare.py` (harus `SSIM: 1.000`)
7. `broken_scene.py --all` → `out/bug_*.ppm`
8. Nyalakan HTTP server lokal lalu **buka viewer langsung di browser**
   (`http://localhost:8000/web/`, otomatis pindah ke port berikutnya kalau
   8000 sedang dipakai)

Setelah browser terbuka, terminal akan tetap dipakai server. Untuk
menghentikan: tekan **`Ctrl+C`** di terminal itu (server ikut mati). Kalau
browser tidak terbuka otomatis, buka manual URL yang tercetak di terminal.

### Kalau mau copy-paste manual (tanpa script)

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python make_model.py
.venv/bin/python tests.py
.venv/bin/python worked_example.py
.venv/bin/python raster3d.py --model data/pusaka_model.obj --w 512 --h 512
.venv/bin/python raytrace.py --model data/pusaka_model.obj --w 512 --h 512
.venv/bin/python compare.py out/temple_raster.ppm out/temple_rt.ppm
.venv/bin/python broken_scene.py --all

# nyalakan server + buka browser otomatis (macOS)
.venv/bin/python -m http.server 8000 >/dev/null 2>&1 &
sleep 1
open http://localhost:8000/web/
```

Mau mematikan server dari blok manual: `kill %1` atau tutup terminalnya.
Kalau langkah `tests.py` menampilkan `ALL CHECKS PASSED` dan `compare.py`
menampilkan `SSIM: 1.000`, berarti semuanya jalan normal.

---

## 2. Viewer Web (Three.js) — Menyalakan Manual

Kalau server dari `bash jalankan.sh` sudah jalan, cukup buka URL yang
tercetak. Kalau mau menyalakan sendiri dari awal:

Viewer **tidak bisa** dibuka dengan double-click (`file://`) karena butuh HTTP
server untuk memuat model, tekstur, dan ES module.

**Opsi A — pakai Python (tanpa install apa pun):**

```bash
.venv/bin/python -m http.server 8000
```

Biarkan terminal itu tetap jalan, lalu buka di browser:
**<http://localhost:8000/web/>**

**Opsi B — pakai Node (`npx serve`):**

```bash
npx serve .
```

Buka: **<http://localhost:3000/web/>**

Di viewer:

- **Drag** mouse untuk orbit kamera
- **Toggle wireframe** untuk melihat kerangka mesh
- **Export PPM (512×512)** untuk mengunduh `temple_three.ppm`

Setelah Export, bandingkan dengan hasil NumPy (jalankan di terminal lain):

```bash
.venv/bin/python compare.py out/temple_raster.ppm web/temple_three.ppm
```

Ekspektasi: PSNR sekitar ~30 dB; selisih wajar hanya di tepi silhouette
(anti-aliasing), bukan di bagian dalam objek.

Untuk menghentikan server: tekan `Ctrl+C` di terminal tersebut.

> `index.html` di root project otomatis redirect ke `web/`, tapi tetap harus
> diakses lewat server (`http://localhost:8000/`), bukan double-click.

---

## 3. Kalau Mau Satu Langkah per Satu Langkah

Semua perintah di bawah bisa langsung di-copy-paste.

### 3.1 Generate model & tekstur

```bash
.venv/bin/python make_model.py
```

```text
wrote data/pusaka_model.obj  (120 verts, 180 triangles)
wrote data/relief.ppm  (256x256, 196623 bytes)
```

### 3.2 Jalankan test

```bash
.venv/bin/python tests.py
```

Diakhiri dengan:

```text
ALL CHECKS PASSED
```

Ada 9 pengecekan: E1–E5, pipeline proyeksi, render 1 triangle, clipping far
plane, dan kecocokan frame candi dengan `ref/temple_ref.ppm`.

### 3.3 Worked example (satu titik lewat semua ruang)

```bash
.venv/bin/python worked_example.py
```

Menampilkan perjalanan titik `(2,3,4)`: object → world → view → clip → NDC →
screen, lengkap dengan matriksnya.

### 3.4 Rasterizer (z-buffer)

```bash
.venv/bin/python raster3d.py --model data/pusaka_model.obj --w 512 --h 512
```

Output: `out/temple_raster.ppm` + `out/temple_depth.ppm`.

```text
model: 180 triangles   framebuffer 512x512
filled fragments: 273863   depth(ndc) range [0.468, 0.729]
wrote out/temple_raster.ppm and out/temple_depth.ppm
```

Opsi lain:

```bash
.venv/bin/python raster3d.py --demo-triangle     # demo 1 triangle
.venv/bin/python raster3d.py --demo-overlap      # demo z-buffer overlap
.venv/bin/python raster3d.py --model data/pusaka_model.obj --w 256 --h 256 --out out/kecil.ppm
```

Argumen: `--model`, `--w`, `--h`, `--out`, `--demo-triangle`, `--demo-overlap`.

### 3.5 Ray tracer

```bash
.venv/bin/python raytrace.py --model data/pusaka_model.obj --w 512 --h 512
```

Output: `out/temple_rt.ppm`.

```text
model: 180 triangles   512x512   pixels hit: 135378/262144
wrote out/temple_rt.ppm
```

Catatan: `--model` **wajib** diisi. Opsi tambahan: `--near` (default 1.0),
`--far` (default 14.0). Untuk cek cepat bisa pakai `--w 256 --h 256`.

### 3.6 Bandingkan dua hasil render

```bash
.venv/bin/python compare.py out/temple_raster.ppm out/temple_rt.ppm
```

Contoh output:

```text
same size 512x512   PSNR: 69.8 dB   SSIM: 1.000   mean |diff|: 0.0   max |diff|: 33
```

Yang penting: `SSIM: 1.000` dan PSNR puluhan dB (tinggi). Angka PSNR bisa
sedikit berbeda tergantung versi NumPy, itu normal. Di resolusi 256×256
hasilnya bahkan byte-identical (`PSNR: inf`, `max |diff|: 0`).

Buat gambar selisih:

```bash
.venv/bin/python compare.py out/temple_raster.ppm out/temple_rt.ppm --diff out/diff.ppm --scale 6
```

### 3.7 Lab diagnose-and-fix (3 bug)

```bash
.venv/bin/python broken_scene.py --all
```

Atau satu per satu:

```bash
.venv/bin/python broken_scene.py --bug inside-out   # winding / back-face culling
.venv/bin/python broken_scene.py --bug zfight       # near plane terlalu kecil (1e-3)
.venv/bin/python broken_scene.py --bug stretched    # urutan perkalian matriks salah
```

Output: `out/bug_<nama>_bad.ppm` dan `out/bug_<nama>_fixed.ppm`, plus bukti
(SSIM/PSNR, jumlah piksel salah, matriks).

---

## 4. Opsional: Pakai `python` Biasa (Aktivasi Venv)

Kalau lebih suka mengetik `python` daripada `.venv/bin/python`, aktifkan venv
sekali di terminal yang sedang dipakai:

```bash
source .venv/bin/activate
```

Tanda berhasil: prompt berubah jadi `(.venv) hersanda@... Module3 %`.
Setelah itu `python ...` bisa dipakai (misal `python tests.py`). Untuk keluar:
`deactivate`. Kalau lupa mengaktifkan venv, `python` akan error
`command not found` — pakai `.venv/bin/python` atau `python3`.

---

## 5. Peta File Output

| File | Dibuat oleh | Isi |
|---|---|---|
| `data/pusaka_model.obj` | `make_model.py` | mesh candi (180 triangle) |
| `data/relief.ppm` | `make_model.py` | tekstur relief 256×256 |
| `out/temple_raster.ppm` | `raster3d.py` | hasil rasterizer |
| `out/temple_depth.ppm` | `raster3d.py` | visualisasi depth buffer (NDC) |
| `out/temple_rt.ppm` | `raytrace.py` | hasil ray tracer |
| `out/temple_diff.ppm` | `compare.py --diff` | selisih yang diperbesar |
| `out/bug_*_bad.ppm` | `broken_scene.py` | render yang salah |
| `out/bug_*_fixed.ppm` | `broken_scene.py` | render setelah diperbaiki |
| `web/temple_three.ppm` | tombol Export di viewer | hasil Three.js |

Launcher `jalankan.sh` (di root project) menjalankan semua langkah di atas
sekaligus lalu membuka viewer di browser.

Semua output gambar masuk ke folder `out/` (kecuali `web/temple_three.ppm`).

**Melihat file `.ppm`:** format P6 ini umumnya tidak bisa dibuka viewer bawaan
OS (termasuk Preview macOS). Convert ke PNG dulu:

```bash
.venv/bin/python -c "from PIL import Image; Image.open('out/temple_raster.ppm').save('out/temple_raster.png')"
```

Lalu buka `out/temple_raster.png`. Bisa juga pakai GIMP atau ekstensi PPM di
VS Code.

---

## 6. Troubleshooting

| Gejala | Penyebab & solusi |
|---|---|
| `zsh: command not found: python` | macOS tidak punya `python` global → pakai `.venv/bin/python`, atau `source .venv/bin/activate` dulu |
| `ModuleNotFoundError: numpy` | venv belum terpasang / belum aktif → jalankan `.venv/bin/python -m pip install -r requirements.txt` |
| `FileNotFoundError: data/pusaka_model.obj` | terminal tidak berada di root `Module3/` → `cd` ke folder root dulu |
| `bash: jalankan.sh: No such file or directory` | sama, belum di folder root `Module3/` → `cd` ke folder root dulu |
| `give --model, or --demo-triangle / --demo-overlap` | `raster3d.py` butuh `--model`; `raytrace.py` selalu wajib `--model data/pusaka_model.obj` |
| Viewer blank / "Could not load model/texture" | dibuka via `file://` atau server dijalankan dari folder yang salah → serve dari root `Module3/`, buka `/web/` |
| `npx: command not found` | Node.js belum terpasang → pakai opsi Python: `.venv/bin/python -m http.server 8000` |
| Port 3000/8000 sudah dipakai | ganti port: `npx serve . -l 3001` atau `.venv/bin/python -m http.server 8080` |
| `compare.py`: `size mismatch` | resolusi kedua gambar beda → render ulang dengan `--w/--h` yang sama |
| `Permission denied` saat menjalankan `.venv/bin/python` | venv rusak/belum lengkap → ulangi `python3 -m venv .venv` lalu install dependensi lagi |
| PPM tidak bisa dibuka | convert ke PNG dengan Pillow (lihat bagian 5) |

---

## 7. Urutan Belajar yang Disarankan

1. `transforms.py` — konvensi matriks (column vector, pre-multiply)
2. `worked_example.py` — lihat satu titik lewat semua ruang
3. `tests.py` — pastikan teori E1–E5 cocok
4. `raster3d.py` — MVP → clip → w-divide → viewport → z-buffer → tekstur
5. `raytrace.py` — sinar pinhole + Möller–Trumbore, bandingkan hasilnya
6. `broken_scene.py` — latihan diagnosis bug render
7. `web/` — versi GPU real-time, bandingkan dengan hasil NumPy

Referensi lengkap per file ada di `README.md`.
