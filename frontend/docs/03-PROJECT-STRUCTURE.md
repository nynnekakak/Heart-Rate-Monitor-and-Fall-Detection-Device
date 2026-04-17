# 03 - Project Structure

Công dụng folder và thêm file mới vào đâu.

---

## 🔧 `/lib/core` - Utilities

| Folder        | Công dụng            | Thêm mới vào đây |
| ------------- | -------------------- | ---------------- |
| `config/`     | Environment (`.env`) | Config mới       |
| `constants/`  | App constants        | Constant chung   |
| `di/`         | Dependency Injection | -                |
| `error/`      | Failure classes      | Error type mới   |
| `extensions/` | Extension methods    | Utility method   |
| `gen/`        | ⚠️ Auto-generated    | **KHÔNG**        |
| `router/`     | Navigation           | Route mới        |
| `storage/`    | SharedPreferences    | Storage method   |
| `theme/`      | App theme            | Màu, font        |
| `utils/`      | Utilities            | Helper class     |

---

## 🎯 `/lib/features/[tên]` - Features

```
features/[tên]/
├── data/
│   ├── datasources/     → Lấy data (API, DB, Storage)
│   └── repositories/    → Implement + error handling
├── domain/
│   ├── repositories/    → Interface
│   └── usecases/        → Actions (get, save, delete)
└── presentation/
    ├── cubit/          → State management
    └── pages/          → UI
    └── widgets/
```

**Thêm mới**:

- Màn hình mới → Tạo `features/[tên]/` (3 layers)
- API call → `data/datasources/[tên]_remote_datasource.dart`
- Storage → `data/datasources/[tên]_local_datasource.dart`
- Action → `domain/usecases/[action]_usecase.dart`

---

## 🔀 `/lib/shared` - Widgets chung

**Thêm mới**: Widget dùng ≥ 2 features → `shared/widgets/[tên].dart`

---

## 📦 `/assets` - Images, Icons, Colors

| Thêm gì | Vào đâu                  | Sau đó           |
| ------- | ------------------------ | ---------------- |
| Color   | Edit `colors/colors.xml` | Run build_runner |
| Image   | `images/[file]`          | Run build_runner |
| Icon    | `icons/[file]`           | Run build_runner |

---

## 📝 Đặt tên

| Loại     | Quy tắc    | Ví dụ                   |
| -------- | ---------- | ----------------------- |
| Folder   | lowercase  | `home`, `user_settings` |
| File     | snake_case | `home_page.dart`        |
| Class    | PascalCase | `HomePage`              |
| Variable | camelCase  | `userName`              |

---

## 🔍 "Tôi cần..."

| Cần gì        | Vào đây                             |
| ------------- | ----------------------------------- |
| Add route     | `core/router/app_router.dart`       |
| Add color     | `assets/colors/colors.xml`          |
| Add constant  | `core/constants/app_constants.dart` |
| Add extension | `core/extensions/extensions.dart`   |
| Storage       | `core/storage/local_storage.dart`   |
| Tạo feature   | `features/[tên]/`                   |
| Widget chung  | `shared/widgets/`                   |
| Theme         | `core/theme/app_theme.dart`         |

---

## ➡️ Tiếp theo

- 📖 [04-FEATURES.md](04-FEATURES.md) - Tạo feature
- 📖 [06-CODE-GENERATION.md](06-CODE-GENERATION.md) - Build runner
