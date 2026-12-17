# Smart Alert Bracelet

**[Buka presentasi HTML](presentasi-smart-alert.html)** — navigasi slide dengan tombol panah, Space, atau layar penuh.

![Asset Smart Alert Bracelet transparan untuk slide](prototype-gelang.png)

[PNG transparan](prototype-gelang.png) · [SVG vector](prototype-gelang.svg)

**Gelang Pendeteksi Pengguna yang Terjatuh Akibat Pingsan atau Terpeleset**

Proyek Tugas Akhir mata kuliah *IoT Development and Architecture* — SATU University (2026).

## Tim Penyusun

- **Aisyah Nur Fadilah** (`2810011654`)
- **Frisco Thioris** (`2810010733`)

## Ringkasan Proyek

Smart Alert Bracelet adalah prototipe gelang berbasis **ESP32** yang memantau indikasi gerakan jatuh (IMU) dan detak jantung (MAX30102) serta menyediakan tombol **SOS manual**. Saat kondisi darurat terdeteksi dan tidak dibatalkan melalui tombol **Cancel**, perangkat mengirim peringatan melalui **Cloud** ke **ponsel keluarga atau pengasuh**.

## Struktur Folder

```text
smart-alert/
├── README.md                                  # Ringkasan dan panduan struktur proyek
├── .gitignore                                 # Aturan file yang diabaikan Git
├── docs/
│   ├── brief/
│   │   └── assignment-brief.pptx              # Panduan & ketentuan tugas akhir
│   └── report/
│       └── smart-alert-bracelet-report.docx   # Dokumen laporan utama proyek
└── diagrams/
    ├── flowchart-system.svg                   # Flowchart sistem versi terbaru (utama)
    └── archive/                               # Riwayat iterasi/draft flowchart
        ├── 01-swimlane-draft.svg
        ├── 02-swimlane-clean.svg
        ├── 03-flowchart-hr.svg
        └── 04-flowchart-connected.svg
```

## Konvensi Penamaan & Organisasi

- Gunakan **lowercase `kebab-case`** tanpa spasi untuk semua nama folder dan file agar rapi lintas sistem operasi dan Git.
- Simpan versi terbaru/final diagram langsung di `diagrams/`, dan pindahkan versi lama ke `diagrams/archive/` dengan prefiks urutan (`01-`, `02-`, dst.).
- Untuk aset tambahan ke depan, disarankan menggunakan struktur berikut:
  - `diagrams/` — arsitektur sistem, skematik rangkaian, flowchart
  - `assets/infographic/` — file infografis proyek
  - `docs/presentation/` — slide presentasi akhir (PPT/PDF)
  - `firmware/` — kode sumber ESP32 (jika implementasi kode ditambahkan)

## Auto-commit lokal

Jalankan `bun commit` di terminal untuk memantau perubahan pada repository ini. Perubahan akan di-commit setelah tidak ada perubahan selama 3 detik; proses terus berjalan sampai dihentikan dengan `Ctrl+C`. Commit hanya dibuat secara lokal dan tidak pernah di-push.

Semua perubahan yang terdeteksi akan di-stage bersama, termasuk perubahan yang sudah ada saat watcher dijalankan. File yang diabaikan Git tidak ikut; `.env` dan private key umum juga tercantum di `.gitignore`.

Pesan commit mengikuti Conventional Commits (`docs`, `test`, `feat`, atau `chore`) dan dibuat dari jenis serta nama file yang benar-benar berubah. Aturan ini tidak menebak apakah perubahan kode merupakan fitur atau perbaikan; perubahan yang maksudnya tidak dapat dipastikan memakai `chore`.
