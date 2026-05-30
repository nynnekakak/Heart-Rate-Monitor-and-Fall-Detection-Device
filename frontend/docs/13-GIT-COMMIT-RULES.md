# 📝 Git Workflow - Commit & Branch Rules

Quy tắc viết commit message và đặt tên nhánh chuẩn - **Ngắn gọn, dễ hiểu**.

---

## 🌳 Git Branch Strategy

### **Cấu trúc nhánh:**

```
main (production)
  ├── develop (development)
  │   ├── feat/feature-name
  │   ├── fix/bug-name
  │   ├── refactor/what-to-refactor
  │   └── chore/task-name
```

### **Quy tắc đặt tên nhánh:**

```
<type>/<mô-tả-ngắn-gọn>
```

**Ví dụ:**

```bash
feat/dark-mode
feat/google-login
fix/crash-on-logout
fix/banner-text-overflow
refactor/home-screen
chore/update-dependencies
docs/api-documentation
```

---

## 💬 Commit Message Format

### **Cấu trúc:**

```
<type>: <mô tả ngắn gọn>
```

**Với scope (tùy chọn):**

```
<type>(scope): <mô tả ngắn gọn>
```

**Ví dụ:**

```bash
feat: thêm dark mode
fix(auth): sửa crash khi logout
docs: cập nhật README
```

---

## 📋 Các Type (loại commit)

| Type       | Khi nào dùng       | Ví dụ commit                 | Ví dụ branch           |
| ---------- | ------------------ | ---------------------------- | ---------------------- |
| `feat`     | Thêm tính năng mới | `feat: thêm dark mode`       | `feat/dark-mode`       |
| `fix`      | Sửa bug            | `fix: sửa crash khi logout`  | `fix/crash-on-logout`  |
| `docs`     | Sửa tài liệu       | `docs: cập nhật README`      | `docs/readme-update`   |
| `style`    | Format code        | `style: format code`         | `style/format-code`    |
| `refactor` | Refactor code      | `refactor: tách HomeScreen`  | `refactor/home-screen` |
| `perf`     | Tối ưu performance | `perf: tối ưu list scroll`   | `perf/optimize-list`   |
| `test`     | Thêm test          | `test: thêm unit tests`      | `test/add-unit-tests`  |
| `chore`    | Công việc lặt vặt  | `chore: update dependencies` | `chore/update-deps`    |

---

## 🏷️ Scope (tùy chọn)

Thêm scope để rõ ràng hơn: `type(scope): mô tả`

**Gợi ý scope:**

| Scope      | Nghĩa          | Ví dụ                             |
| ---------- | -------------- | --------------------------------- |
| `(auth)`   | Authentication | `feat(auth): thêm Google login`   |
| `(home)`   | Home feature   | `fix(home): sửa crash khi load`   |
| `(banner)` | Banner feature | `feat(banner): thêm animation`    |
| `(theme)`  | Theme/Colors   | `refactor(theme): tách AppColors` |
| `(api)`    | API calls      | `fix(api): sửa timeout error`     |
| `(ui)`     | UI components  | `style(ui): format widgets`       |

---

## 💥 Breaking Change (nếu cần)

Khi thay đổi làm code cũ không chạy nữa, thêm `!`:

```bash
feat!: đổi API v2

BREAKING CHANGE: endpoint /user đổi thành /users
```

---

## ✅ Quy tắc viết

### **Nên:**

-   ✅ Ngắn gọn, rõ ràng (< 50 ký tự)
-   ✅ Viết thường chữ cái đầu
-   ✅ Dùng động từ: thêm, sửa, xóa, cập nhật
-   ✅ Thêm scope nếu cần: `fix(auth): ...`
-   ✅ Link issue: `Fixes: #123`

### **Không:**

-   ❌ Chung chung: "update code", "fix bug"
-   ❌ Quên type: "added feature"
-   ❌ Viết hoa: "FEAT: ADD FEATURE"
-   ❌ Kết thúc bằng dấu chấm

---

## 🚀 Workflow hoàn chỉnh

### **1. Tạo nhánh mới**

```bash
# Lấy code mới nhất từ develop
git checkout develop
git pull origin develop

# Tạo nhánh mới
git checkout -b feat/dark-mode
```

### **2. Code & Commit**

```bash
# Làm xong 1 tính năng nhỏ
git add .
git commit -m "feat: thêm dark mode theme"

# Commit tiếp
git commit -m "feat: thêm toggle button trong settings"
git commit -m "test: thêm unit tests cho dark mode"
```

### **3. Push & Pull Request**

```bash
# Push lên remote
git push origin feat/dark-mode

# Tạo Pull Request trên GitHub/GitLab
# develop ← feat/dark-mode

# Sau khi merge, xóa nhánh
git checkout develop
git pull origin develop
git branch -d feat/dark-mode
```

---

## 📝 Ví dụ nhanh

### **Branch + Commit**

```bash
# Feature mới
git checkout -b feat/google-login
git commit -m "feat(auth): thêm Google login"

# Fix bug
git checkout -b fix/crash-on-logout
git commit -m "fix(auth): sửa crash khi logout"

# Refactor
git checkout -b refactor/home-screen
git commit -m "refactor(home): tách thành widgets nhỏ"

# Docs
git checkout -b docs/readme-update
git commit -m "docs: cập nhật hướng dẫn cài đặt"

# Chore
git checkout -b chore/update-flutter
git commit -m "chore: update Flutter 3.24"
```

### **Với issue reference**

```bash
git commit -m "fix(banner): sửa text overflow trên iPad

Fixes: #145"
```

### **Với body (giải thích chi tiết)**

```bash
git commit -m "fix: sửa memory leak khi scroll

ListView không dispose controller đúng cách.
Đã thêm dispose() trong lifecycle.

Fixes: #123"
```

---

## 📌 Footer (nếu cần)

```bash
fix: sửa crash khi logout

Fixes: #123
Reviewed-by: @john
```

**Các footer phổ biến:**

-   `Fixes: #123` - Fix issue
-   `Closes: #123` - Đóng issue
-   `Refs: #123` - Reference issue
-   `Reviewed-by: @user` - Người review

---

## 📊 Tóm tắt nhanh

| Làm gì       | Tên nhánh           | Commit            |
| ------------ | ------------------- | ----------------- |
| Thêm feature | `feat/feature-name` | `feat: mô tả`     |
| Sửa bug      | `fix/bug-name`      | `fix: mô tả`      |
| Refactor     | `refactor/what`     | `refactor: mô tả` |
| Update docs  | `docs/what`         | `docs: mô tả`     |
| Chore task   | `chore/task`        | `chore: mô tả`    |

---

## ✅ Checklist

**Trước khi commit:**

-   [ ] Đã chọn đúng type
-   [ ] Mô tả ngắn gọn (< 50 ký tự)
-   [ ] Test code OK

**Trước khi push:**

-   [ ] Đặt tên nhánh đúng format
-   [ ] Commit message rõ ràng
-   [ ] Pull develop mới nhất

**Trước khi tạo PR:**

-   [ ] Code đã test kỹ
-   [ ] Không conflict với develop
-   [ ] Mô tả PR đầy đủ

---

## 💡 Tips hay

1. **1 commit = 1 mục đích** - Đừng gộp nhiều thay đổi
2. **Commit thường xuyên** - Đừng để quá nhiều code
3. **Viết commit như kể chuyện** - Người khác đọc hiểu ngay
4. **Review trước khi push** - Tránh sai sót

---

**Happy Coding! 🚀**

---

## 📚 Tham khảo

-   **Conventional Commits:** https://www.conventionalcommits.org/
-   **Angular Convention:** https://github.com/angular/angular/blob/main/CONTRIBUTING.md
