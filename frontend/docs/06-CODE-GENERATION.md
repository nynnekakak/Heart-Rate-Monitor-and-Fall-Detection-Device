# 06 - Code Generation

Khi nào chạy build_runner và làm gì.

---

## 🔧 Khi nào phải Generate?

| Khi             | Lý do                            |
| --------------- | -------------------------------- |
| Tạo feature mới | Có `@injectable`, `@RoutePage()` |
| Add route       | Sửa `app_router.dart`            |
| Add image/icon  | Thêm file vào `assets/`          |
| Đổi màu         | Sửa `colors.xml`                 |
| Gặp lỗi DI      | Class không tìm thấy             |

---

## ⚡ Commands

```bash
# 1. Build một lần (dùng thường xuyên)
flutter pub run build_runner build --delete-conflicting-outputs

# 2. Watch mode (auto-generate khi save)
flutter pub run build_runner watch --delete-conflicting-outputs

# 3. Clean khi bị lỗi
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## 📦 Files được Generate

| File                    | Từ đâu                          | Dùng để làm gì      |
| ----------------------- | ------------------------------- | ------------------- |
| `injection.config.dart` | `@injectable`, `@lazySingleton` | DI auto-register    |
| `app_router.gr.dart`    | `@RoutePage()`                  | Navigation          |
| `assets.gen.dart`       | Files trong `assets/`           | `Assets.images.xxx` |
| `colors.gen.dart`       | `colors.xml`                    | `ColorName.xxx`     |

⚠️ **KHÔNG EDIT** các file này!

---

## 🏷️ Annotations

| Annotation                      | Dùng cho                     | Ví dụ               |
| ------------------------------- | ---------------------------- | ------------------- |
| `@injectable`                   | Factory (Cubit, UseCase)     | Tạo mới mỗi lần     |
| `@lazySingleton`                | Singleton (Storage, Service) | 1 instance duy nhất |
| `@LazySingleton(as: Interface)` | Interface binding            | Repository          |
| `@RoutePage()`                  | Page                         | Navigation          |

---

## 🐛 Lỗi thường gặp

| Lỗi                     | Fix                                                |
| ----------------------- | -------------------------------------------------- |
| "Conflicting outputs"   | Thêm `--delete-conflicting-outputs`                |
| "Could not find..."     | `flutter clean` → `flutter pub get` → Generate lại |
| Assets không update     | `flutter pub get` → Generate lại                   |
| Class không inject được | Check có `@injectable` → Generate lại              |

---

## ➡️ Tiếp theo

-   📖 [07-TROUBLESHOOTING.md](07-TROUBLESHOOTING.md) - Fix lỗi chi tiết
-   📖 [04-FEATURES.md](04-FEATURES.md) - Tạo feature mới
