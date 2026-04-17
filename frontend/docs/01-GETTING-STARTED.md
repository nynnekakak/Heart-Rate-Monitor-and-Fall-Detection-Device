# 01 - Getting Started

Hướng dẫn cài đặt và chạy project LED Banner lần đầu tiên.

---

## 📋 Yêu cầu

-   Flutter SDK ≥ 3.9.2
-   Dart SDK ≥ 3.9.2
-   VS Code hoặc Android Studio
-   Git

---

## 🚀 Cài đặt

### Bước 1: Clone/Download Project

Nếu chưa có project, clone hoặc download về máy.

### Bước 2: Mở Terminal

Mở terminal tại thư mục root của project:

```bash
cd path/to/led_banner
```

### Bước 3: Install Dependencies

```bash
flutter pub get
```

Lệnh này sẽ tải tất cả dependencies được định nghĩa trong `pubspec.yaml`.

### Bước 4: Generate Code

**⚠️ BẮT BUỘC** - Phải chạy trước khi run app lần đầu:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Lệnh này sẽ generate:

-   ✅ `lib/core/di/injection.config.dart` - DI container
-   ✅ `lib/core/router/app_router.gr.dart` - Routes
-   ✅ `lib/core/gen/assets.gen.dart` - Assets
-   ✅ `lib/core/gen/colors.gen.dart` - Colors

**Thời gian**: ~30-60 giây (lần đầu)

### Bước 5: Run App

```bash
flutter run
```

Chọn device/emulator và app sẽ được build và chạy.

---

## 🔄 Khi nào cần Generate Code?

Generate code lại khi:

-   ✅ Thêm/sửa routes trong `app_router.dart`
-   ✅ Thêm/sửa injectable classes (`@injectable`, `@lazySingleton`)
-   ✅ Thêm assets mới (images, icons)
-   ✅ Thêm/sửa colors trong `colors.xml`
-   ✅ Lần đầu tiên clone project
-   ✅ Sau khi `flutter clean`

**Không cần** generate code khi:

-   ❌ Chỉ sửa UI/logic thông thường
-   ❌ Thêm/sửa widgets
-   ❌ Thêm/sửa cubit state logic

---

## 📱 Chạy trên Device/Emulator

### Android

1. Bật USB Debugging trên thiết bị
2. Kết nối device hoặc bật emulator
3. Kiểm tra: `flutter devices`
4. Run: `flutter run`

### iOS (chỉ trên Mac)

1. Bật Developer Mode trên iPhone
2. Trust Mac trên iPhone
3. Run: `flutter run`

### Web

```bash
flutter run -d chrome
```

### Windows/Mac/Linux Desktop

```bash
flutter run -d windows  # Windows
flutter run -d macos    # Mac
flutter run -d linux    # Linux
```

---

## 🎨 Customization Đầu tiên

### 1. Đổi tên app

Edit `.env`:

```env
APP_NAME=My Awesome App
PACKAGE_NAME=com.mycompany.myapp
```

### 2. Đổi màu chủ đạo

Edit `assets/colors/colors.xml`:

```xml
<color name="primary">#FF5722</color>
```

Generate lại:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3. Đổi theme

Edit `lib/core/theme/app_theme.dart`

---

## ➡️ Tiếp theo

-   📖 [02-ARCHITECTURE.md](02-ARCHITECTURE.md) - Hiểu về kiến trúc
-   📖 [03-PROJECT-STRUCTURE.md](03-PROJECT-STRUCTURE.md) - Tìm hiểu cấu trúc
-   📖 [04-FEATURES.md](04-FEATURES.md) - Tạo feature mới

---

## 🆘 Gặp vấn đề?

Xem [07-TROUBLESHOOTING.md](07-TROUBLESHOOTING.md) để khắc phục lỗi thường gặp.
