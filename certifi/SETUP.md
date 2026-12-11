# CertiFi — Hướng dẫn cài đặt & chạy

## Môi trường (đã xong)

- Flutter SDK 3.50.1 stable tại `D:\flutter_windows_3.50.1-stable\flutter`
  (đã thêm `...\flutter\bin` vào User PATH — mở **terminal mới** để gõ `flutter` trực tiếp;
  terminal cũ phải dùng full path `D:\flutter_windows_3.50.1-stable\flutter\bin\flutter.bat`).
- Platform folders: `android/`, `windows/`, `web/`.
- `flutter pub get` + `build_runner` đã chạy — các file `*.freezed.dart`, `*.g.dart` đã sinh.
- `flutter analyze`: **0 error, 0 warning** (chỉ còn info deprecation `material.dart` — bỏ qua).
- `flutter test`: pass. `flutter build web`: **build thành công**.

## Firebase (đã xong)

- Project: **`certifi-8d17f`** (CertiFi)
- `lib/firebase_options.dart` + `android/app/google-services.json` đã sinh bởi
  `flutterfire configure` (android + web); Gradle đã có plugin `google-services`.
- `main.dart` dùng `DefaultFirebaseOptions.currentPlatform`.
- **Firestore Security Rules đã deploy** (`firebase deploy --only firestore:rules`):
  user đã đăng nhập Firebase Auth được read/write toàn bộ — file `firestore.rules`.
- **Firebase Storage**: cần bật trên Console (Build → Storage → Get started) rồi
  deploy rules: `firebase deploy --only storage` (file `storage.rules` — chỉ chủ
  `avatars/{uid}` được ghi, tối đa 2MB, chỉ ảnh).

## Chạy app

```powershell
cd D:\certifi\CertiFi\certifi
flutter run -d chrome        # web — chạy được ngay
flutter run                  # Android: cần emulator/device
```

> `firebase_core` **không hỗ trợ Windows desktop** — chỉ chạy trên Android/iOS/Web.
> Mở app lần đầu sẽ thấy màn **Bootstrap** (skeleton) → tự chuyển `/login`.

## 🔑 BẮT BUỘC: tạo tài khoản + doc phân quyền

App lấy role/status từ document **`users/{uid}`** với Document ID = **UID** của
tài khoản Firebase Auth (KHÔNG query theo email). Thiếu doc này → đăng nhập bị
đá về ngay với thông báo "chưa được cấp hồ sơ phân quyền".

### Bước 1 — Tạo tài khoản đăng nhập

Firebase Console → **Authentication → Users → Add user**:

| Field | Giá trị |
|---|---|
| Email | `admin@certifi.edu` |
| Password | `admin123` (tối thiểu 6 ký tự) |

→ Copy **User UID** (dạng `AbC123...`) ở cột UID.

### Bước 2 — Tạo doc phân quyền

Firestore Database → collection **`users`** → **Add document** với
**Document ID = `<UID>` vừa copy** (không để auto-ID), fields:

```
employeeCode:  "ADM-0001"        (string)
fullName:      "System Administrator"  (string)
email:         "admin@certifi.edu"    (string — trùng email Auth)
age:           30                (number)
phoneNumber:   "0900000001"      (string)
role:          "admin"           (string: admin | manager | employee)
status:        "normal"          (string: normal | locked)
avatarUrl:    ""                (string)
isDeleted:   false             (bool — soft-delete flag, optional với doc cũ)
createdAt:     <timestamp>
lastLoginAt:   <timestamp>
```

### Bước 3 — Tạo thêm user khác (tuỳ chọn)

Lặp lại bước 1+2 cho các tài khoản sau để test phân quyền.
Mỗi tài khoản: tạo user trong **Authentication** trước, copy UID, rồi tạo
doc `users/{uid}` với fields bên dưới.

**Manager** — `manager@certifi.edu` / `manager123`:

```
employeeCode:  "MGR-0001"
fullName:      "Nguyễn Văn Quản Lý"
email:         "manager@certifi.edu"
age:           28
phoneNumber:   "0900000002"
role:          "manager"
status:        "normal"
avatarUrl:    ""
isDeleted:   false
createdAt:     <timestamp>
lastLoginAt:   <timestamp>
```

**Employee** — `employee@certifi.edu` / `employee123`:

```
employeeCode:  "EMP-0002"
fullName:      "Trần Thị Nhân Viên"
email:         "employee@certifi.edu"
age:           24
phoneNumber:   "0900000003"
role:          "employee"
status:        "normal"
avatarUrl:    ""
isDeleted:   false
createdAt:     <timestamp>
lastLoginAt:   <timestamp>
```

> Nhớ: **Document ID của mỗi doc phải là UID** tương ứng trong Authentication,
> `role` chỉ nhận `admin` / `manager` / `employee`, `status` nhận
> `normal` / `locked`.
>
> **Tương thích ngược:** app tự normalize — doc cũ ghi `status: "active"` vẫn
> được hiểu là `normal`, thiếu `isDeleted`/`age`/`avatarUrl` cũng không lỗi.
> User bị xóa trong app = soft-delete (`status: "locked"` + `isDeleted: true`),
> Auth account vẫn còn (giới hạn Client SDK) — doc bị ẩn khỏi list.

## Phân quyền hiện tại (RBAC)

| Role | Trang được vào |
|---|---|
| `admin` | Tất cả, gồm `/users` (Quản lý người dùng) |
| `manager` | Home, Sinh viên, Chứng chỉ, Hồ sơ — **không** `/users` |
| `employee` | Home, Sinh viên, Chứng chỉ, Hồ sơ |

- Menu điều hướng lọc theo role; gõ thẳng URL `/users` với role thấp hơn →
  màn **Unauthorized**.
- `status: "locked"` → chặn login ngay; nếu admin khóa giữa chừng, thiết bị đang
  online **tự đăng xuất realtime** (nhờ Firestore `.snapshots()`).
- Đăng nhập thành công tự ghi `users/{uid}/login_history` + cập nhật
  `lastLoginAt`.

## Dữ liệu mẫu Firestore

### Collection `students`

```
studentCode: "52200101"      (string — giữ số 0 đầu)
fullName:    "Nguyễn Minh Khôi"
email:       "khoi.nm@student.tdtu.edu.vn"
major:       "Công nghệ Thông tin"
age:         20              (number)
gpa:         8.5             (number)
enrolledAt:  <timestamp>
status:      "active"        (string: active | inactive)
```

### Collection `certificates` (hiện app đang dùng Fake data — sprint Data sẽ nối Firebase)

### Collection `users/{uid}/login_history` — tự ghi khi đăng nhập, không cần tạo tay.

## Tính năng đã có / còn thiếu

**Đã có:** Login Firebase Auth thật, RBAC 3 role + route guard, session realtime
(khóa tài khoản tự logout), login history, Student list/detail (Firestore thật),
Certificate list (fake data), **User management đầy đủ** (list realtime
`.snapshots()`, badge role/status, form thêm/sửa, tạo user bằng Secondary
Firebase App không văng Admin, bulk Khóa/Mở khóa/Xóa có ConfirmDialog, soft-delete,
màn Login History theo user), **Profile Firebase thật + đổi avatar**
(Firebase Storage `avatars/{uid}/avatar.jpg`, cả 3 role), import khung sẵn sàng.

**Còn thiếu (TODO cho sprint sau / đề thi):**

- [ ] Form Thêm/Sửa sinh viên (hiện nút mới chỉ toast)
- [ ] Sort nhiều tiêu chí + search nâng cao cho students
- [ ] `FirebaseCertificateRepository` (đang `FakeCertificateRepository`)
- [ ] Đổi mật khẩu trong UI (repo `changePassword` đã có)
- [ ] Certificates CRUD đầy đủ + Import/Export Excel/CSV (1.0 điểm đề)
- [ ] Import/Export students Excel/CSV
- [ ] Siết `firestore.rules` theo role (hiện mọi user login đều full quyền)

## Lệnh hay dùng

```powershell
flutter pub get                          # cài dependencies
D:\flutter_windows_3.50.1-stable\flutter\bin\dart.bat run build_runner build   # sinh lại code freezed/json sau khi sửa entity
flutter analyze                          # kiểm tra lỗi
flutter test                             # chạy test
flutter run -d chrome                    # chạy web
firebase deploy --only firestore:rules   # deploy lại rules khi sửa firestore.rules
```
