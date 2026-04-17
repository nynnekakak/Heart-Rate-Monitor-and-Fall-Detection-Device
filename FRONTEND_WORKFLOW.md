# Frontend Branch Workflow

## 📋 Mô tả
Nhánh `frontend` được dùng để phát triển các tính năng frontend độc lập. Đồng bộ thay đổi vào nhánh `main` bằng cách sử dụng `git switch` và `git restore`.

## 🚀 Quy trình Workflow

### 1️⃣ Làm việc trên nhánh `frontend`

```bash
# Chuyển sang nhánh frontend
git switch frontend

# Cập nhật mã mới nhất
git pull origin frontend

# ... viết code, thay đổi file ...

# Commit thay đổi
git add .
git commit -m "Mô tả thay đổi của bạn"

# Push lên remote
git push origin frontend
```

### 2️⃣ Đồng bộ thay đổi frontend vào nhánh `main`

```bash
# Chuyển sang nhánh main
git switch main

# Cập nhật main từ remote
git pull origin main

# Lấy các commit mới nhất từ remote
git fetch origin

# Khôi phục thư mục frontend từ nhánh frontend
git restore --source refs/remotes/origin/frontend --staged --worktree -- frontend

# Kiểm tra chỉ có thay đổi trong thư mục frontend
git diff --cached --name-only

# Commit thay đổi vào main
git commit -m "Sync frontend folder from frontend branch"

# Push vào remote
git push origin main
```

### 3️⃣ Kiểm tra kết quả

Xác nhận rằng chỉ có thay đổi trong thư mục `frontend`:

```bash
git diff --cached --name-only
# Kết quả chỉ nên hiển thị file trong frontend/
```

## ⚠️ Lưu ý quan trọng

- **Luôn** làm việc trên nhánh `frontend` trước khi push
- **Không** commit trực tiếp vào `main` từ nhánh `frontend`
- Sử dụng `git restore` để chỉ lấy thư mục `frontend` vào `main`
- Kiểm tra `git diff --cached --name-only` trước khi commit để tránh ảnh hưởng tới các phần khác

## 🔄 Một bước đồng bộ nhanh

Nếu bạn muốn làm tất cả trong một lần:

```bash
git switch frontend
git pull origin frontend
# ... code, commit ...
git push origin frontend

git switch main
git pull origin main
git fetch origin
git restore --source refs/remotes/origin/frontend --staged --worktree -- frontend
git diff --cached --name-only
git commit -m "Sync frontend folder from frontend branch"
git push origin main
```

## 🤝 Đồng bộ cả frontend và backend

Nếu bạn muốn sync cả hai nhánh vào `main` cùng lúc:

```bash
git switch main
git pull origin main
git fetch origin

git restore --source refs/remotes/origin/frontend --staged --worktree -- frontend
git restore --source refs/remotes/origin/backend --staged --worktree -- backend

git diff --cached --name-only
git commit -m "Sync frontend and backend folders into main"
git push origin main
```

---

**Mô hình này giúp:**
- ✅ Tách biệt công việc frontend khỏi backend
- ✅ Dễ dàng quản lý thay đổi của từng thành phần
- ✅ Tránh xung đột khi làm việc song song
- ✅ Giữ main branch sạch và cập nhật
