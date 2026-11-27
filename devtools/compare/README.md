# Perbandingan Wiztri ↔ WizTree

Membandingkan angka scan Wiztri (Size/Allocated) dengan WizTree pada root yang sama.
Mode MFT butuh **Administrator** (baca `$MFT` mentah).

## Perintah (elevated)

```powershell
powershell -ExecutionPolicy Bypass -File devtools\compare\run_compare.ps1 -Root "d:\Website" -WorkDir "devtools\compare\out"
```

Menghasilkan di `-WorkDir`:
- `wiztree.csv` — export WizTree (MFT).
- `wiztri.json` — tree scanner MFT Wiztri.
- `analyze.txt` — ringkasan mismatch per path.

## Catatan temuan (2026-11-27, d:\Website, 10.530 path)

- **Size** fallback Node ≡ WizTree (0 mismatch murni). Kecocokan ukuran logis sudah baik.
- **Allocated** hanya tersedia di mode MFT (backend Node set `alloc=size`). Verifikasi MFT belum jalan (butuh admin).
- **Hard link**: WizTree tak menghitung file hard-linked lebih dari sekali; pastikan scanner MFT Wiztri melakukan hal sama (belum diverifikasi).

## Format

- CSV WizTree: baris header + per path `File Name,Size,Allocated,...`.
- JSON Wiztri: tree `{name,path,size,alloc,children}`.
