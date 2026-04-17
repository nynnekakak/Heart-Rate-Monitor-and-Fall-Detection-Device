# Frontend Branch Guide

Nhanh gon: nhanh `frontend` chi chua ung dung Flutter va workflow CI cho frontend.

## 1) Muc dich nhanh

- Chua toan bo ma nguon giao dien trong thu muc `frontend/`.
- CI frontend nam o `.github/workflows/flutter-ci.yml`.
- Khong sua backend trong nhanh nay.

## 2) Yeu cau moi truong

- Flutter SDK ban on dinh (khuyen nghi 3.19.x de dong bo voi CI).
- Git.

Kiem tra nhanh:

```bash
flutter --version
git --version
```

## 3) Quy trinh lam viec hang ngay

1. Cap nhat nhanh frontend moi nhat.

```bash
git checkout frontend
git pull origin frontend
```

2. Cai dependency.

```bash
cd frontend
flutter pub get
```

3. Chay app de phat trien.

```bash
flutter run
```

4. Truoc khi commit, kiem tra tinh trang code.

```bash
flutter analyze --no-pub
```

Neu co test trong du an, chay them:

```bash
flutter test
```

## 4) Commit va day code

Tu thu muc goc repo:

```bash
git add frontend
git commit -m "feat(frontend): mo ta thay doi"
git push origin frontend
```

## 5) Mo Pull Request

- Tao PR tu `frontend` vao nhanh dich (thuong la `main`).
- Dam bao GitHub Actions cua frontend pass.

## 6) Quy uoc quan trong

- Chi sua file trong `frontend/` va workflow frontend neu can.
- Khong them ma backend vao nhanh nay.
- Neu thay doi API contract, ghi ro trong PR de backend doi bo.