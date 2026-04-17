# Backend Branch Workflow

## 📋 Mô tả
Nhánh `backend` được dùng để phát triển các tính năng backend độc lập. Đồng bộ thay đổi vào nhánh `main` bằng cách sử dụng `git switch` và `git restore`.

## 🚀 Quy trình Workflow

### 1️⃣ Làm việc trên nhánh `backend`

```bash
# Chuyển sang nhánh backend
git switch backend

# Cập nhật mã mới nhất
git pull origin backend

# ... viết code, thay đổi file ...

# Commit thay đổi
git add .
git commit -m "Mô tả thay đổi của bạn"

# Push lên remote
git push origin backend
```

### 2️⃣ Đồng bộ thay đổi backend vào nhánh `main`

```bash
# Chuyển sang nhánh main
git switch main

# Cập nhật main từ remote
git pull origin main

# Lấy các commit mới nhất từ remote
git fetch origin

# Khôi phục thư mục backend từ nhánh backend
git restore --source refs/remotes/origin/backend --staged --worktree -- backend

# Kiểm tra chỉ có thay đổi trong thư mục backend
git diff --cached --name-only

# Commit thay đổi vào main
git commit -m "Sync backend folder from backend branch"

# Push vào remote
git push origin main
```

### 3️⃣ Kiểm tra kết quả

Xác nhận rằng chỉ có thay đổi trong thư mục `backend`:

```bash
git diff --cached --name-only
# Kết quả chỉ nên hiển thị file trong backend/
```

## ⚠️ Lưu ý quan trọng

- **Luôn** làm việc trên nhánh `backend` trước khi push
- **Không** commit trực tiếp vào `main` từ nhánh `backend`
- Sử dụng `git restore` để chỉ lấy thư mục `backend` vào `main`
- Kiểm tra `git diff --cached --name-only` trước khi commit để tránh ảnh hưởng tới các phần khác

## 🔄 Một bước đồng bộ nhanh

Nếu bạn muốn làm tất cả trong một lần:

```bash
git switch backend
git pull origin backend
# ... code, commit ...
git push origin backend

git switch main
git pull origin main
git fetch origin
git restore --source refs/remotes/origin/backend --staged --worktree -- backend
git diff --cached --name-only
git commit -m "Sync backend folder from backend branch"
git push origin main
```

---

**Mô hình này giúp:**
- ✅ Tách biệt công việc backend khỏi frontend
- ✅ Dễ dàng quản lý thay đổi của từng thành phần
- ✅ Tránh xung đột khi làm việc song song
- ✅ Giữ main branch sạch và cập nhật
