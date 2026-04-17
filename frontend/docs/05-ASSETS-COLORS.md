# 05 - Assets & Colors

Hướng dẫn quản lý assets và colors với auto-generation.

---

## 📋 Assets Workflow

```
1. Add file vào assets/
2. (Optional) Update pubspec.yaml nếu thêm folder mới
3. Run: flutter pub run build_runner build --delete-conflicting-outputs
4. Import: lib/core/gen/assets.gen.dart
5. Sử dụng: Assets.images.logo.image()
```

---

## 🖼️ Images

### Thêm Image

**Bước 1**: Copy file vào `assets/images/`

```
assets/images/logo.png
assets/images/banner.jpg
```

**Bước 2**: Run build_runner

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

**Bước 3**: Sử dụng

```dart
import 'package:led_banner/core/gen/assets.gen.dart';

// Display image
Assets.images.logo.image(
  width: 100.w,
  height: 100.h,
  fit: BoxFit.cover,
)

// Get path
final path = Assets.images.logo.path; // 'assets/images/logo.png'

// Get AssetImage
final assetImage = Assets.images.logo.provider();
```

---

## 🎨 Icons

### Thêm Icon

**Bước 1**: Copy file vào `assets/icons/`

```
assets/icons/home.svg
assets/icons/settings.png
```

**Bước 2**: Run build_runner

**Bước 3**: Sử dụng

```dart
// PNG icon
Assets.icons.settings.image(width: 24.w, height: 24.h)

// SVG icon (cần package: flutter_svg)
SvgPicture.asset(
  Assets.icons.home,
  width: 24.w,
  height: 24.h,
  colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
)
```

---

## 🎨 Colors

### Thêm Màu

**Bước 1**: Edit `assets/colors/colors.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<resources>
    <!-- Primary Colors -->
    <color name="primaryColor">#6750A4</color>
    <color name="onPrimary">#FFFFFF</color>

    <!-- Custom Colors -->
    <color name="successColor">#4CAF50</color>
    <color name="errorColor">#F44336</color>
    <color name="warningColor">#FF9800</color>
</resources>
```

**Bước 2**: Run build_runner

**Bước 3**: Sử dụng

```dart
import 'package:led_banner/core/gen/colors.gen.dart';

// Sử dụng màu
Container(
  color: ColorName.primaryColor,
  child: Text(
    'Hello',
    style: TextStyle(color: ColorName.onPrimary),
  ),
)

// Trong Theme
ThemeData(
  primaryColor: ColorName.primaryColor,
  colorScheme: ColorScheme.light(
    primary: ColorName.primaryColor,
    error: ColorName.errorColor,
  ),
)
```

---

## 📦 Fonts

### Thêm Font

**Bước 1**: Copy fonts vào `assets/fonts/`

```
assets/fonts/Roboto-Regular.ttf
assets/fonts/Roboto-Bold.ttf
```

**Bước 2**: Update `pubspec.yaml`

```yaml
flutter:
    fonts:
        - family: Roboto
          fonts:
              - asset: assets/fonts/Roboto-Regular.ttf
              - asset: assets/fonts/Roboto-Bold.ttf
                weight: 700
```

**Bước 3**: Sử dụng

```dart
Text(
  'Custom Font',
  style: TextStyle(
    fontFamily: 'Roboto',
    fontSize: 16.sp,
    fontWeight: FontWeight.w700,
  ),
)
```

---

## 🔧 Config trong build.yaml

Project đã config sẵn trong `build.yaml`:

```yaml
targets:
    $default:
        builders:
            flutter_gen:
                options:
                    integrations:
                        flutter_svg: true

                    colors:
                        inputs:
                            - assets/colors/colors.xml
                        outputs:
                            style: snake-case
```

---

## 💡 Tips

### 1. Tổ chức assets theo feature

```
assets/
├── images/
│   ├── home/
│   │   └── banner.png
│   └── profile/
│       └── avatar.png
└── icons/
    ├── home/
    └── profile/
```

### 2. Đặt tên rõ ràng

```
✅ user_avatar_placeholder.png
✅ btn_primary_background.png
❌ img1.png
❌ temp.png
```

### 3. Optimize images trước khi add

-   Dùng: TinyPNG, ImageOptim
-   WebP format cho images lớn
-   SVG cho icons

### 4. Responsive images

```dart
// Different images cho different screens
LayoutBuilder(
  builder: (context, constraints) {
    if (constraints.maxWidth > 600) {
      return Assets.images.bannerLarge.image();
    }
    return Assets.images.bannerSmall.image();
  },
)
```

### 5. Cached Network Image

```dart
CachedNetworkImage(
  imageUrl: 'https://example.com/image.jpg',
  placeholder: (context, url) => Assets.images.placeholder.image(),
  errorWidget: (context, url, error) => const Icon(Icons.error),
)
```

---

## 🐛 Troubleshooting

### Assets không generate?

1. Check `pubspec.yaml`:

```yaml
flutter:
    assets:
        - assets/images/
        - assets/icons/
```

2. Run clean:

```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Colors không update?

1. Check XML format đúng
2. Run với `--delete-conflicting-outputs`
3. Restart IDE

### SVG không hiển thị?

Add `flutter_svg` vào `pubspec.yaml`:

```yaml
dependencies:
    flutter_svg: ^2.0.10
```

---

## ➡️ Tiếp theo

-   📖 [06-CODE-GENERATION.md](06-CODE-GENERATION.md) - Build runner chi tiết
-   📖 [07-TROUBLESHOOTING.md](07-TROUBLESHOOTING.md) - Fix lỗi
