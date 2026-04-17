# 🗂️ Bottom Navigation - Cấu trúc Multi-Feature Tabs

Hướng dẫn sử dụng MainScreen với BottomNavigationBar chứa nhiều tab từ các feature khác nhau.

---

## 📋 Cấu trúc hiện tại

### MainScreen

File: `lib/shared/presentation/main_screen.dart`

```
┌─────────────────────┐
│   MainScreen        │
├─────────────────────┤
│                     │
│   [Tab Content]     │  ← Các page từ feature khác nhau
│                     │
├─────────────────────┤
│ ┌───┬───┬───┬───┐  │
│ │ H │ B │ P │ S │  │  ← Bottom Navigation
│ └───┴───┴───┴───┘  │
└─────────────────────┘

H = Home (feature/home)
B = Banner (feature/banner)
P = Profile (feature/profile)
S = Settings (feature/settings)
```

---

## 🎯 Cách hoạt động

### 1. Router Configuration

File: `lib/core/router/app_router.dart`

```dart
AutoRoute(
  page: MainRoute.page,
  initial: true,
  path: '/',
  children: [
    AutoRoute(page: HomeRoute.page, path: 'home'),
    AutoRoute(page: BannerRoute.page, path: 'banner'),
    AutoRoute(page: ProfileRoute.page, path: 'profile'),
    AutoRoute(page: SettingsRoute.page, path: 'settings'),
  ],
),
```

### 2. MainScreen sử dụng AutoTabsScaffold

```dart
AutoTabsScaffold(
  routes: const [
    HomeRoute(),
    BannerRoute(),
    ProfileRoute(),
    SettingsRoute(),
  ],
  bottomNavigationBuilder: (context, tabsRouter) {
    return BottomNavigationBar(...);
  },
)
```

---

## ➕ Thêm tab mới

### Bước 1: Tạo feature mới

```
lib/features/my_feature/
  ├── presentation/
  │   └── pages/
  │       └── my_feature_page.dart
```

### Bước 2: Tạo page với @RoutePage

```dart
import 'package:auto_route/auto_route.dart';
import 'package:led_banner/core/common/exports.dart';

@RoutePage()
class MyFeaturePage extends StatelessWidget {
  const MyFeaturePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Feature')),
      body: Center(child: Text('My Feature Content')),
    );
  }
}
```

### Bước 3: Thêm vào router

File: `lib/core/router/app_router.dart`

```dart
children: [
  AutoRoute(page: HomeRoute.page, path: 'home'),
  AutoRoute(page: BannerRoute.page, path: 'banner'),
  AutoRoute(page: ProfileRoute.page, path: 'profile'),
  AutoRoute(page: SettingsRoute.page, path: 'settings'),
  AutoRoute(page: MyFeatureRoute.page, path: 'my-feature'), // ✅ Thêm
],
```

### Bước 4: Thêm vào MainScreen

File: `lib/shared/presentation/main_screen.dart`

```dart
AutoTabsScaffold(
  routes: const [
    HomeRoute(),
    BannerRoute(),
    ProfileRoute(),
    SettingsRoute(),
    MyFeatureRoute(), // ✅ Thêm
  ],
  bottomNavigationBuilder: (context, tabsRouter) {
    return BottomNavigationBar(
      currentIndex: tabsRouter.activeIndex,
      onTap: tabsRouter.setActiveIndex,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.text_fields), label: 'Banner'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        BottomNavigationBarItem(icon: Icon(Icons.star), label: 'My Feature'), // ✅ Thêm
      ],
    );
  },
)
```

### Bước 5: Chạy code generation

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## 🎨 Tùy chỉnh Bottom Navigation

### Thay đổi màu sắc

```dart
BottomNavigationBar(
  currentIndex: tabsRouter.activeIndex,
  onTap: tabsRouter.setActiveIndex,
  type: BottomNavigationBarType.fixed,
  selectedItemColor: Colors.blue,      // ✅ Màu khi chọn
  unselectedItemColor: Colors.grey,    // ✅ Màu khi không chọn
  backgroundColor: Colors.white,       // ✅ Màu nền
  selectedFontSize: 14.sp,            // ✅ Size text khi chọn
  unselectedFontSize: 12.sp,          // ✅ Size text khi không chọn
  items: [...],
)
```

### Dùng icon khác nhau khi selected

```dart
BottomNavigationBarItem(
  icon: Icon(Icons.home_outlined),      // Không chọn
  activeIcon: Icon(Icons.home),         // ✅ Đang chọn
  label: 'Home',
)
```

---

## 🚀 Ví dụ: 1 Feature có 2 tab

### Feature "Display" có 2 tab: Text và Image

```dart
// Feature structure:
lib/features/display/
  ├── presentation/
  │   └── pages/
  │       ├── text_display_page.dart
  │       └── image_display_page.dart
```

**Router:**

```dart
children: [
  AutoRoute(page: HomeRoute.page, path: 'home'),
  AutoRoute(page: TextDisplayRoute.page, path: 'text-display'),    // Tab 1
  AutoRoute(page: ImageDisplayRoute.page, path: 'image-display'),  // Tab 2
  AutoRoute(page: SettingsRoute.page, path: 'settings'),
],
```

**MainScreen:**

```dart
routes: const [
  HomeRoute(),
  TextDisplayRoute(),    // Tab 1 từ feature Display
  ImageDisplayRoute(),   // Tab 2 từ feature Display
  SettingsRoute(),
],
bottomNavigationBuilder: (context, tabsRouter) {
  return BottomNavigationBar(
    items: const [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
      BottomNavigationBarItem(icon: Icon(Icons.text_fields), label: 'Text'),
      BottomNavigationBarItem(icon: Icon(Icons.image), label: 'Image'),
      BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
    ],
  );
},
```

---

## 📌 Lưu ý quan trọng

| ⚠️ Vấn đề                           | ✅ Giải pháp                                                    |
| ----------------------------------- | --------------------------------------------------------------- |
| Routes không tìm thấy               | Chạy `dart run build_runner build --delete-conflicting-outputs` |
| Tab không đổi                       | Kiểm tra `tabsRouter.setActiveIndex` đã gắn vào `onTap`         |
| Bottom bar bị che                   | Thêm `extendBody: false` vào MainScreen                         |
| Order của routes và items khác nhau | Đảm bảo thứ tự trong `routes` và `items` phải giống nhau        |

---

## 🎯 Khi nào dùng?

-   ✅ **App có nhiều màn hình chính** (Dashboard, Profile, Settings...)
-   ✅ **Navigation ngang cấp** (không phân cấp cha-con)
-   ✅ **Các feature độc lập** nhưng cùng level
-   ✅ **Cần truy cập nhanh** giữa các màn hình

---

## 📝 Tóm tắt workflow

```
1. Tạo page mới với @RoutePage()
2. Thêm AutoRoute vào app_router.dart
3. Thêm route vào MainScreen.routes
4. Thêm BottomNavigationBarItem
5. Chạy: dart run build_runner build
6. Done! 🎉
```
