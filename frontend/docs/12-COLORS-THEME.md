# 🎨 Colors & Theme - Đồng bộ từ XML

Hướng dẫn quản lý màu sắc và theme đồng bộ hoàn toàn với `colors.xml`.

---

## 🔄 **Flow hoạt động**

```
colors.xml (assets/colors/)
    ↓ (flutter_gen auto-generate)
colors.gen.dart (lib/core/gen/)
    ↓ (used by)
app_theme.dart (lib/core/theme/)
app_colors.dart (lib/core/theme/)
    ↓ (exported in)
exports.dart (lib/core/common/)
    ↓ (imported everywhere)
Your UI Code ✨
```

---

## 📝 **Bước 1: Định nghĩa màu trong colors.xml**

File: `assets/colors/colors.xml`

```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <!-- Primary Colors -->
    <color name="primary">#6750A4</color>
    <color name="onPrimary">#FFFFFF</color>

    <!-- Thêm màu mới -->
    <color name="customBlue">#2196F3</color>
    <color name="customRed">#F44336</color>
</resources>
```

---

## 🔧 **Bước 2: Generate code**

Sau khi sửa `colors.xml`, chạy:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Hoặc:

```bash
dart run build_runner build --delete-conflicting-outputs
```

**Kết quả:** File `lib/core/gen/colors.gen.dart` được tự động tạo/cập nhật:

```dart
class ColorName {
  static const Color primary = Color(0xFF6750A4);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color customBlue = Color(0xFF2196F3);
  static const Color customRed = Color(0xFFF44336);
}
```

---

## 🎨 **Bước 3: Sử dụng màu**

### **Cách 1: Dùng ColorName (Generated) - KHUYÊN DÙNG**

```dart
import 'package:led_banner/core/common/exports.dart';

Container(
  color: ColorName.primary,         // ✅ Từ colors.xml
  child: Text(
    'Hello',
    style: TextStyle(color: ColorName.onPrimary),
  ),
)
```

### **Cách 2: Dùng AppColors (Helper)**

```dart
Container(
  color: AppColors.primary,         // ✅ Same as ColorName.primary
  child: Text(
    'Hello',
    style: TextStyle(color: AppColors.onPrimary),
  ),
)
```

### **Cách 3: Dùng Theme ColorScheme**

```dart
Container(
  color: context.colors.primary,    // ✅ Từ Theme
  child: Text(
    'Hello',
    style: TextStyle(color: context.colors.onPrimary),
  ),
)
```

### **Cách 4: Dùng Theme.of(context)**

```dart
Container(
  color: Theme.of(context).colorScheme.primary,
  child: Text(
    'Hello',
    style: TextStyle(
      color: Theme.of(context).colorScheme.onPrimary,
    ),
  ),
)
```

---

## 📊 **So sánh các cách**

| Cách                     | Pros                                                        | Cons                          | Khuyên dùng |
| ------------------------ | ----------------------------------------------------------- | ----------------------------- | ----------- |
| `ColorName.primary`      | ✅ Ngắn gọn<br>✅ Compile-time safe<br>✅ Không cần context | ❌ Không theo theme mode      | ⭐⭐⭐      |
| `AppColors.primary`      | ✅ Semantic naming<br>✅ Dễ đọc                             | ❌ Duplicate với ColorName    | ⭐⭐        |
| `context.colors.primary` | ✅ Theo theme mode<br>✅ Ngắn gọn                           | ❌ Cần context                | ⭐⭐⭐      |
| `Theme.of(context)`      | ✅ Theo theme mode                                          | ❌ Dài dòng<br>❌ Cần context | ⭐          |

---

## 🎯 **Best Practice**

### ✅ **Nên làm:**

```dart
// 1. Dùng ColorName cho static colors
Container(
  color: ColorName.primary,
  decoration: BoxDecoration(
    border: Border.all(color: ColorName.outline),
  ),
)

// 2. Dùng context.colors cho dynamic theme
Container(
  color: context.colors.primary,      // Tự động đổi khi switch theme
  child: Text(
    'Hello',
    style: TextStyle(color: context.colors.onPrimary),
  ),
)

// 3. Dùng custom colors từ ColorScheme extension
Container(
  color: context.colors.success,      // Custom color
  child: Icon(Icons.check, color: context.colors.onSuccess),
)
```

### ❌ **Không nên:**

```dart
// ❌ Hard-code màu
Container(color: Color(0xFF6750A4))
Container(color: Colors.blue)

// ❌ Dùng Colors.xxx từ Material
Text('Error', style: TextStyle(color: Colors.red))

// ✅ Nên dùng
Text('Error', style: TextStyle(color: ColorName.error))
Text('Error', style: TextStyle(color: context.colors.error))
```

---

## 🌈 **Material Design 3 Colors (có sẵn)**

Tất cả đều được định nghĩa trong `colors.xml` và tự động sync:

### **Primary**

```dart
ColorName.primary              // #6750A4
ColorName.onPrimary            // #FFFFFF
ColorName.primaryContainer     // #EADDFF
ColorName.onPrimaryContainer   // #21005D
```

### **Secondary**

```dart
ColorName.secondary
ColorName.onSecondary
ColorName.secondaryContainer
ColorName.onSecondaryContainer
```

### **Tertiary**

```dart
ColorName.tertiary
ColorName.onTertiary
ColorName.tertiaryContainer
ColorName.onTertiaryContainer
```

### **Error**

```dart
ColorName.error
ColorName.onError
ColorName.errorContainer
ColorName.onErrorContainer
```

### **Background & Surface**

```dart
ColorName.background
ColorName.onBackground
ColorName.surface
ColorName.onSurface
```

### **Outline**

```dart
ColorName.outline
ColorName.outlineVariant
```

### **Common**

```dart
ColorName.white
ColorName.black
ColorName.grey
ColorName.lightGrey
ColorName.darkGrey
ColorName.transparent
```

---

## ➕ **Thêm màu mới**

### **Bước 1: Thêm vào colors.xml**

```xml
<!-- assets/colors/colors.xml -->
<color name="brandBlue">#1E88E5</color>
<color name="brandGreen">#43A047</color>
<color name="dangerRed">#E53935</color>
```

### **Bước 2: Generate**

```bash
dart run build_runner build --delete-conflicting-outputs
```

### **Bước 3: Sử dụng ngay**

```dart
Container(color: ColorName.brandBlue)
Container(color: ColorName.brandGreen)
Container(color: ColorName.dangerRed)
```

✨ **Tự động đồng bộ!**

---

## 🎨 **Custom Semantic Colors**

Ngoài màu từ XML, bạn có thể dùng custom colors:

```dart
// Success
context.colors.success           // #4CAF50
context.colors.onSuccess         // #FFFFFF

// Warning
context.colors.warning           // #FF9800
context.colors.onWarning         // #FFFFFF

// Info
context.colors.info              // #2196F3
context.colors.onInfo            // #FFFFFF
```

**Muốn thêm vào XML?** Thêm vào `colors.xml`:

```xml
<color name="success">#4CAF50</color>
<color name="onSuccess">#FFFFFF</color>
<color name="warning">#FF9800</color>
<color name="onWarning">#FFFFFF</color>
```

Rồi generate lại!

---

## 🌓 **Theme Mode (Light/Dark)**

### **Switch theme:**

```dart
MaterialApp(
  theme: AppTheme.lightTheme,      // Light mode
  darkTheme: AppTheme.darkTheme,   // Dark mode
  themeMode: ThemeMode.system,     // Auto based on system
)
```

### **Màu tự động đổi:**

```dart
// Dùng context.colors - tự động theo theme
Container(
  color: context.colors.surface,           // Đổi khi switch theme
  child: Text(
    'Hello',
    style: TextStyle(color: context.colors.onSurface),
  ),
)

// Dùng ColorName - KHÔNG đổi theo theme
Container(
  color: ColorName.surface,                // Fixed color
)
```

---

## 📱 **Ví dụ thực tế**

### **1. Button với màu từ theme**

```dart
ElevatedButton(
  onPressed: () {},
  style: ElevatedButton.styleFrom(
    backgroundColor: ColorName.primary,
    foregroundColor: ColorName.onPrimary,
  ),
  child: const Text('Click me'),
)
```

### **2. Card với outline**

```dart
Card(
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12.r),
    side: BorderSide(color: ColorName.outline),
  ),
  child: Padding(
    padding: EdgeInsets.all(16.w),
    child: Text(
      'Card content',
      style: TextStyle(color: ColorName.onSurface),
    ),
  ),
)
```

### **3. TextField với error color**

```dart
TextField(
  decoration: InputDecoration(
    labelText: 'Email',
    errorText: 'Invalid email',
    errorStyle: TextStyle(color: ColorName.error),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: ColorName.primary),
    ),
    errorBorder: OutlineInputBorder(
      borderSide: BorderSide(color: ColorName.error),
    ),
  ),
)
```

### **4. Success/Error messages**

```dart
// Success
Container(
  color: context.colors.success,
  padding: EdgeInsets.all(12.w),
  child: Text(
    'Success!',
    style: TextStyle(color: context.colors.onSuccess),
  ),
)

// Error
Container(
  color: ColorName.errorContainer,
  padding: EdgeInsets.all(12.w),
  child: Text(
    'Error occurred',
    style: TextStyle(color: ColorName.onErrorContainer),
  ),
)
```

---

## 🔥 **Tips & Tricks**

### **1. Preview màu trong colors.xml**

VS Code extension: "Android iOS Emulator" - preview màu trực tiếp trong XML!

### **2. Generate nhanh**

Tạo script `scripts/gen.sh`:

```bash
#!/bin/bash
dart run build_runner build --delete-conflicting-outputs
```

Chạy: `sh scripts/gen.sh`

### **3. Auto-complete**

Khi type `ColorName.` → Autocomplete hiện tất cả màu có sẵn! 🎉

### **4. Find usages**

Right-click `ColorName.primary` → Find All References để xem màu dùng ở đâu.

---

## ✅ **Checklist**

-   [ ] Tất cả màu được định nghĩa trong `colors.xml`
-   [ ] Chạy `build_runner` sau mỗi lần sửa XML
-   [ ] Dùng `ColorName.xxx` thay vì hard-code
-   [ ] Dùng `context.colors` cho theme-aware colors
-   [ ] Không dùng `Colors.xxx` từ Material
-   [ ] Test cả Light và Dark theme

---

## 🎉 **Tóm tắt**

| Mục đích        | Dùng gì                  | Ví dụ                                      |
| --------------- | ------------------------ | ------------------------------------------ |
| Static color    | `ColorName.primary`      | `Container(color: ColorName.primary)`      |
| Theme-aware     | `context.colors.primary` | `Container(color: context.colors.primary)` |
| Custom semantic | `context.colors.success` | `Container(color: context.colors.success)` |
| Add new color   | Sửa XML → Generate       | `<color name="new">#HEX</color>`           |

**Import:**

```dart
import 'package:led_banner/core/common/exports.dart';
// Đã có sẵn ColorName và AppColors!
```

**Workflow:**

1. Sửa `colors.xml`
2. Run `dart run build_runner build`
3. Use `ColorName.xxx` trong code
4. Done! 🎨
