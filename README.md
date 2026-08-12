# SynTime Mobile

SynTime Mobile adalah aplikasi mobile berbasis Flutter untuk kebutuhan absensi karyawan. Aplikasi ini memiliki fitur utama seperti login, home dashboard, clock in/clock out berbasis lokasi, request/cuti/izin, riwayat attendance, notifikasi, payslip, dan profil karyawan.

## Teknologi yang Digunakan

Project ini menggunakan:

* Flutter
* Dart
* Material Design
* flutter_map
* latlong2
* geolocator
* image_picker
* file_picker

## Persiapan Environment

Sebelum menjalankan project, pastikan perangkat sudah terinstall:

1. Git
2. Flutter SDK
3. VS Code atau Android Studio
4. Android Studio SDK untuk menjalankan aplikasi Android
5. Extension VS Code:

   * Flutter
   * Dart

Cek instalasi Flutter:

```bash
flutter --version
```

Cek kelengkapan environment:

```bash
flutter doctor -v
```

Apabila muncul permintaan Android license, jalankan:

```bash
flutter doctor --android-licenses
```

Lalu tekan `y` sampai selesai.

## Clone Repository

Clone project dari GitHub:

```bash
git clone URL_REPOSITORY
```

Masuk ke folder project:

```bash
cd syntime-mobile
```

## Install Dependency

Jalankan perintah berikut:

```bash
flutter pub get
```

## Menjalankan Project di Chrome

Untuk menjalankan aplikasi di browser Chrome:

```bash
flutter run -d chrome
```

## Menjalankan Project di Android

Aktifkan terlebih dahulu Developer Options dan USB Debugging pada HP Android.

Cek device yang terhubung:

```bash
flutter devices
```

Jalankan aplikasi:

```bash
flutter run
```

Atau pilih device tertentu:

```bash
flutter run -d DEVICE_ID
```

## Build APK

Untuk membuat APK release:

```bash
flutter clean
flutter pub get
flutter build apk --release --split-per-abi
```

Hasil build berada di folder:

```text
build/app/outputs/flutter-apk/
```

File APK yang umum digunakan untuk HP Android modern adalah:

```text
app-arm64-v8a-release.apk
```

Untuk mengganti nama file APK setelah build:

```powershell
Rename-Item "build\app\outputs\flutter-apk\app-arm64-v8a-release.apk" "SynTime.apk"
```

## Struktur Folder Utama

```text
lib/
├── app/
│   ├── app_router.dart
│   └── app_routes.dart
├── core/
│   ├── constants/
│   └── widgets/
├── features/
│   ├── auth/
│   ├── home/
│   ├── attendance/
│   ├── clock/
│   ├── request/
│   ├── profile/
│   ├── notification/
│   ├── schedule/
│   └── payslip/
└── main.dart
```

## Fitur Utama

### 1. Authentication

Berisi halaman login dan alur masuk aplikasi.

### 2. Home

Menampilkan ringkasan kehadiran, quick action, jadwal, dan informasi singkat karyawan.

### 3. Clock In / Clock Out

Fitur absensi berbasis lokasi dengan komponen:

* deteksi lokasi user
* radius kantor
* map lokasi
* selfie attendance
* tombol Clock In dan Clock Out
* status inside/outside office radius

Map menggunakan `flutter_map` dengan tile provider CARTO agar tampilan lebih bersih.

### 4. Request

Fitur pengajuan request seperti izin, cuti, atau kebutuhan attendance correction.

Komponen utama:

* pilih tipe request
* pilih tanggal mulai dan selesai
* input alasan
* upload attachment
* submit request dummy
* request history

### 5. Attendance

Menampilkan data riwayat absensi karyawan.

### 6. Profile

Menampilkan data profil karyawan dan menu pengaturan:

* Personal Information
* Notification
* Security
* Language

Personal Information sudah memiliki halaman edit data sementara secara local state.

### 7. Notification

Menampilkan daftar notifikasi aplikasi.

### 8. Payslip

Menampilkan informasi slip gaji dummy.

## Permission Android

Project membutuhkan beberapa permission Android.

File:

```text
android/app/src/main/AndroidManifest.xml
```

Permission yang digunakan:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

Permission `INTERNET` digunakan agar map dapat mengambil tile dari internet.

Permission `CAMERA` digunakan untuk selfie attendance.

Permission lokasi digunakan untuk menghitung jarak user dari kantor.

## Lokasi Kantor Dummy

Lokasi kantor sementara disimpan pada:

```text
lib/features/clock/data/sources/clock_dummy_source.dart
```

Data lokasi saat ini:

```dart
officeName: 'PT. Sinergi Sistem Digital',
officeAddress: 'PT. Sinergi Sistem Digital',
officeLatitude: -7.524917,
officeLongitude: 109.084139,
allowedRadiusMeters: 150,
```

## Catatan Development

Project saat ini masih menggunakan dummy data/local repository. Integrasi API backend dapat dilakukan pada layer repository masing-masing feature.

Contoh struktur feature:

```text
features/
└── clock/
    ├── data/
    │   ├── models/
    │   ├── repositories/
    │   └── sources/
    └── presentation/
        └── pages/
```

## Troubleshooting

### Dependency belum terbaca

Jalankan:

```bash
flutter pub get
```

Apabila masih error di VS Code:

1. Tekan `Ctrl + Shift + P`
2. Pilih `Dart: Restart Analysis Server`

### Map tidak tampil di APK

Pastikan permission berikut ada di `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Lalu build ulang:

```bash
flutter clean
flutter pub get
flutter build apk --release --split-per-abi
```

### Hot Reload ditolak

Jika mengubah `StatelessWidget` menjadi `StatefulWidget`, lakukan Hot Restart:

```text
R
```

Pada terminal Flutter, `R` besar berarti Hot Restart.

### Build APK terlalu besar

Gunakan split ABI:

```bash
flutter build apk --release --split-per-abi
```

Gunakan file:

```text
app-arm64-v8a-release.apk
```

untuk mayoritas HP Android modern.

## Command Ringkas

Clone dan setup:

```bash
git clone URL_REPOSITORY
cd syntime-mobile
flutter pub get
flutter run -d chrome
```

Build APK:

```bash
flutter clean
flutter pub get
flutter build apk --release --split-per-abi
```

Rename APK:

```powershell
Rename-Item "build\app\outputs\flutter-apk\app-arm64-v8a-release.apk" "SynTime.apk"
```
