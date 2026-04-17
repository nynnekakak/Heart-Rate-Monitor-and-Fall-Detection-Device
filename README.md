# Backend Branch Guide

Nhanh gon: nhanh `backend` chi chua ma nguon backend Python va workflow CI cho backend.

## 1) Muc dich nhanh

- Chua toan bo ma nguon backend trong thu muc `backend/`.
- CI backend nam o `.github/workflows/backend-ci.yml`.
- Khong sua frontend trong nhanh nay.

## 2) Yeu cau moi truong

- Python 3.11.
- pip.
- Git.

Kiem tra nhanh:

```bash
python --version
pip --version
git --version
```

## 3) Quy trinh lam viec hang ngay

1. Cap nhat nhanh backend moi nhat.

```bash
git checkout backend
git pull origin backend
```

2. Cai dependency.

```bash
cd backend
pip install -r requirements.txt
```

3. Chay smoke test import model.

```bash
python -c "from model import classify; assert classify(70, 36.5) == 'NORMAL'; print('model.py OK')"
```

4. Chay backend.

```bash
python app.py
```

## 4) Commit va day code

Tu thu muc goc repo:

```bash
git add backend
git commit -m "feat(backend): mo ta thay doi"
git push origin backend
```

## 5) Mo Pull Request

- Tao PR tu `backend` vao nhanh dich (thuong la `main`).
- Dam bao GitHub Actions cua backend pass.

## 6) Quy uoc quan trong

- Chi sua file trong `backend/` va workflow backend neu can.
- Khong them ma frontend vao nhanh nay.
- Neu thay doi API contract, ghi ro trong PR de frontend doi bo.