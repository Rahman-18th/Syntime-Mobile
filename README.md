# SynTime Mobile (Smart Attendance)

Aplikasi mobile absensi karyawan berbasis **Flutter** yang terhubung langsung dengan backend REST API **SynTime Admin**.

## Fitur Utama

- **Authentication & Password Recovery**:
  - Validasi sesi saat startup (`SplashPage` -> `/api/auth/me`) dengan auto-clear sesi pada HTTP `401`.
  - Login menggunakan akun karyawan yang dibuat HR di Web Admin (`Sign Up` dan `Google Sign In` disembunyikan pada rilis v1).
  - **Forgot Password -> 6-Digit OTP -> Reset Password** terintegrasi dengan backend (`Nodemailer` / dev log fallback), timer kirim ulang 60 detik, masa berlaku 5 menit, dan pembatasan percobaan verifikasi.
  - **Change Password** di menu **Profile -> Security** (`PIN/Biometric`, `Active Devices`, dan `Logout from All Devices` disembunyikan sementara untuk v2).
- **Home & Jadwal Shift**:
  - Ringkasan absensi harian & bulanan, pengumuman HR, notifikasi, dan halaman **Schedule Detail** yang mengambil shift hari ini serta jadwal mendatang dari `GET /api/schedules/my`.
- **Clock In / Clock Out**:
  - Verifikasi radius GPS kantor menggunakan `geolocator` + peta `flutter_map` (dengan deteksi lokasi palsu / `isMocked`), pengambilan selfie kamera, dan **Strict Device Binding** menggunakan ID perangkat di `FlutterSecureStorage`.
- **Attendance & Payslip**:
  - Riwayat absensi bulanan dengan filter (`All`, `This Month`, `Last Month`, `Custom`) dan status `Present`, `Late`, `Leave`, `Permission`, `Absent`.
  - Slip gaji per bulan dengan pilihan riwayat bulan yang bisa langsung diklik.
- **Request Management**:
  - Pengajuan izin/cuti/koreksi beserta lampiran (`pdf`, `jpg`, `jpeg`, `png`, maks 5 MB) serta riwayat pengajuan.
- **Notification Settings & Multi-Language**:
  - Preferensi pengingat notifikasi tersimpan lokal di perangkat melalui `shared_preferences`.
  - Dukungan bahasa **English** dan **Bahasa Indonesia** yang tersimpan persisten dan langsung diterapkan ke antarmuka utama.

---

## Prasyarat & Menjalankan Aplikasi

1. Pastikan backend `SynTime-Admin/backend` sudah berjalan.
2. Install dependensi Flutter:
   ```bash
   flutter pub get
   ```
3. Jalankan pada **Android Emulator** (default menggunakan `http://10.0.2.2:5000/api`):
   ```bash
   flutter run
   ```
4. Jalankan atau install ke **HP Android fisik** via USB Debugging pada jaringan Wi-Fi/LAN yang sama dengan PC backend (ganti `<IP_PC>` dengan IPv4 lokal PC Anda):
   ```bash
   flutter run --dart-define=API_BASE_URL=http://<IP_PC>:5000/api
   ```
   Atau build APK release / debug untuk dipasang langsung ke HP:
   ```bash
   flutter build apk --release --dart-define=API_BASE_URL=http://<IP_PC>:5000/api
   ```

---

## Verifikasi Kode

```bash
flutter analyze
flutter test
```
