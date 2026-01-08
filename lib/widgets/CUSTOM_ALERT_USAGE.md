# Custom Alert Widget - SweetAlert Style

Widget custom alert seperti SweetAlert untuk notifikasi yang lebih menarik dan user-friendly.

## Fitur

- ✅ 4 tipe alert: Success, Error, Warning, Info
- ✅ Icon berwarna dengan background circle
- ✅ Animasi smooth
- ✅ Tombol konfirmasi yang dapat dikustomisasi
- ✅ Dialog konfirmasi dengan 2 tombol (Ya/Batal)
- ✅ Callback onConfirm untuk aksi setelah alert ditutup

## Cara Penggunaan

### 1. Import Widget

```dart
import '../../widgets/custom_alert.dart';
```

### 2. Alert Sederhana

#### Success Alert
```dart
CustomAlert.show(
  context: context,
  type: AlertType.success,
  title: 'Berhasil!',
  message: 'Data berhasil disimpan',
);
```

#### Error Alert
```dart
CustomAlert.show(
  context: context,
  type: AlertType.error,
  title: 'Gagal!',
  message: 'Terjadi kesalahan saat menyimpan data',
);
```

#### Warning Alert
```dart
CustomAlert.show(
  context: context,
  type: AlertType.warning,
  title: 'Peringatan!',
  message: 'Harap lengkapi semua field yang diperlukan',
);
```

#### Info Alert
```dart
CustomAlert.show(
  context: context,
  type: AlertType.info,
  title: 'Informasi',
  message: 'Fitur ini akan segera hadir',
);
```

### 3. Alert dengan Callback

```dart
CustomAlert.show(
  context: context,
  type: AlertType.success,
  title: 'Berhasil!',
  message: 'Absen masuk berhasil dicatat',
  onConfirm: () {
    // Aksi setelah user klik OK
    _loadData();
  },
);
```

### 4. Confirmation Dialog

```dart
final confirmed = await CustomAlert.showConfirm(
  context: context,
  title: 'Konfirmasi',
  message: 'Apakah Anda yakin ingin keluar?',
  confirmText: 'Ya, Keluar',
  cancelText: 'Batal',
  type: AlertType.warning,
);

if (confirmed) {
  // User klik Ya
  _logout();
}
```

## Parameter

### CustomAlert.show()

| Parameter | Type | Required | Default | Deskripsi |
|-----------|------|----------|---------|-----------|
| context | BuildContext | ✅ | - | Context untuk menampilkan dialog |
| type | AlertType | ✅ | - | Tipe alert (success, error, warning, info) |
| title | String | ✅ | - | Judul alert |
| message | String | ✅ | - | Pesan alert |
| confirmText | String | ❌ | 'OK' | Teks tombol konfirmasi |
| onConfirm | VoidCallback | ❌ | null | Callback saat tombol OK diklik |

### CustomAlert.showConfirm()

| Parameter | Type | Required | Default | Deskripsi |
|-----------|------|----------|---------|-----------|
| context | BuildContext | ✅ | - | Context untuk menampilkan dialog |
| title | String | ✅ | - | Judul alert |
| message | String | ✅ | - | Pesan alert |
| confirmText | String | ❌ | 'Ya' | Teks tombol konfirmasi |
| cancelText | String | ❌ | 'Batal' | Teks tombol batal |
| type | AlertType | ❌ | warning | Tipe alert |

**Return:** `Future<bool>` - true jika user klik konfirmasi, false jika batal

## Tipe Alert

```dart
enum AlertType {
  success,  // Hijau dengan icon check
  error,    // Merah dengan icon error
  warning,  // Orange dengan icon warning
  info,     // Biru dengan icon info
}
```

## Contoh Implementasi

Lihat `lib/screens/attendance/attendance_screen.dart` untuk contoh penggunaan lengkap.
