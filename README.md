# Wiztri

Disk usage analyzer untuk Windows. Membaca `$MFT` (NTFS) secara mentah untuk scan cepat, dengan fallback walk sistem file biasa.

![Wiztri](Wiztri.jpeg)

## Fitur

- **Mode cepat (MFT)** — scan via pembacaan mentah `$MFT` di Rust untuk drive maupun folder mana pun; butuh hak Administrator. Scanner berjalan sebagai server persisten: `$MFT` dibaca sekali per drive lalu melayani scan subfolder/ekspansi tanpa membaca ulang volume. Parse paralel lintas-core + scan-awal sliced → tampilan awal dalam hitungan detik bahkan pada volume jutaan file.
- **Fallback Node** — walk sistem file (`fs.readdir` paralel, single-pass) saat MFT tak bisa dibuka (tanpa admin / bukan NTFS).
- **Treemap squarified** — visualisasi proporsi ukuran; warna per ekstensi utk file, drill-down folder + tombol kembali ke akar; klik baris/warna untuk menelusuri.
- **Tabel ukuran** — kolom Size / Allocated, persentase, bar ukuran; **sortable** (klik header Name/Size/Allocated); expand/collapse folder.
- **Menu konteks** — klik kanan (baris/treemap): *Open in Explorer*, *Copy path*.
- **Export CSV** — tombol Export (header ala WizTree: path/size/alloc/counts).
- **Dropdown drive** — pilih drive A:–Z: tanpa mengetik.
- **Buka di Explorer** — tombol ↔� per baris membuka folder/file di Windows Explorer.
- **Penanda** — folder tersembunyi/sistem, symlink/junction, error akses.
- **Live progress** — jumlah item saat memindai (mode MFT & fallback Node).
- **Lazy loading** — tree penuh di-cache di proses utama; UI memuat anak folder sesuai kebutuhan, sehingga drive dengan jutaan file (mis. `C:\`) tetap responsif saat menyusuri folder. Tombol **Scan** memaksa rescan ulang (lewatkan cache) agar data selalu segar.
- Offline, tanpa CDN font, UI gelap berbahasa Indonesia.

## Arsitektur

```
main.js            Proses utama Electron: IPC, spawn scanner MFT, fallback Node scan
preload.js         contextBridge — expose window.wiztri {scan, listDrives, openPath, onProgress, isAdmin}
public/index.html   Renderer React (inline, htm + React CDN lokal) — grid + treemap
rust-scanner/      Scanner $MFT dalam Rust → wiztri-scan.exe (dibundel via extraResources)
server.js          Mode web (developer): GET /api/scan?root=… (tanpa Electron)
installer/         Output electron-builder (NSIS): wiztri setup.exe
```

Data tree JSON konsisten antar backend: `{ name, path, size, alloc, children[] }`.

## Persyaratan

- Windows NTFS (MFT) / sistem file apa pun untuk fallback Node.
- Hak **Administrator** untuk mode cepat MFT.
- [Rust toolchain](https://rustup.rs) untuk membangun scanner `x86_64-pc-windows-gnu`.

## Membangun

```bash
# 1. Scanner Rust
cd rust-scanner
cargo build --release --target x86_64-pc-windows-gnu

# 2. Aplikasi
# 2a. Jalankan di browser/terminal (mode web developer)
cd ..
npm start                    # http://localhost:3000

# 2b. Jalankan sebagai desktop app (Electron)
npm run desktop

# 2c. Bangun installer Windows (NSIS) → installer/wiztri setup.exe
npm run dist
```

> Catatan: `extraResources` di `package.json` menunjuk `rust-scanner/target/x86_64-pc-windows-gnu/release/wiztri-scan.exe` — bangun dulu sebelum `npm run dist`.

## Pemakaian

1. Jalankan Wiztri **sebagai Administrator** untuk mode MFT cepat.
2. Pilih drive dari dropdown atau ketik path (mis. `C:\Users`), lalu **Scan**.
3. Klik baris untuk menelusuri folder; treemap ikut berpindah.
4. Gunakan **↗** untuk membuka lokasi di Explorer.

Saat berjalan sebagai admin, MFT juga dipakai untuk scan subfolder — folder terproteksi (System Volume Information, $Recycle.Bin, AppData pengguna lain, dll.) tetap terbaca, jadi tidak ada `access_denied`. Tanpa admin, app otomatis memakai fallback Node (lebih lambat; folder terproteksi akan ditandai `access_denied`).

## Changelog

Lihat [CHANGELOG.md](CHANGELOG.md).

## Unduh (Rilis GitHub)

Unduh installer Windows terbaru dari halaman rilis:

- **Browser:** https://github.com/DitoBimaRamadhan/Wiztri/releases/latest
- **CLI (gh):** `gh release download --repo DitoBimaRamadhan/Wiztri`
- **cURL:**

  ```bash
  curl -L -o wiztri.setup.exe \
    https://github.com/DitoBimaRamadhan/Wiztri/releases/latest/download/wiztri.setup.exe
  ```

Asset: `wiztri.setup.exe` (NSIS, Windows x64). Jalankan sebagai **Administrator** untuk mode scan MFT cepat.

## Lisensi

© 2026 **DeBeeR** — All rights reserved. Lihat [LICENSE](LICENSE).
