# QA Test Plan — Sprint Kiểm thử Toàn diện (Admin / Manager / Employee / Locked)

Phạm vi: phân quyền 3 role + user bị khóa, tạo user không văng admin, đổi avatar 3 role,
realtime 2 máy, search + sort, cascade delete, import 200+ dòng lỗi, export mở Excel.

Môi trường test: project `certifi-8d17f`, cần tối thiểu 3 tài khoản mẫu
(`admin@`, `manager@`, `employee@`) + 1 tài khoản bị `status = locked`.

---

## A. Phân quyền & Vòng đời tài khoản

| ID | Kịch bản | Các bước | Kết quả mong đợi |
|----|----------|----------|------------------|
| A1 | Admin full quyền | Login Admin → vào `/users`, `/students`, `/certificates`, `/profile` | Vào được tất cả; thấy nút Thêm/Sửa/Xóa/Import/Export trên Students & Certificates; quản lý được Users |
| A2 | Manager | Login Manager → thử vào `/users` | Bị chặn (Unauthorized); `/students` vẫn CRUD + Import/Export được; `/certificates` CRUD được |
| A3 | Employee view-only | Login Employee → `/students`, `/certificates` | Xem được danh sách + chi tiết; KHÔNG thấy checkbox chọn, nút Thêm/Sửa/Xóa, Import/Export; subtitle "Chế độ chỉ xem (Employee)" |
| A4 | User bị Locked — đang online | Máy 1 login Employee → Admin khóa user đó trên máy 2 | Máy 1 tự bị sign-out trong vài giây (realtime `watchAuthState` → `isLocked` → `signOut`) |
| A5 | User bị Locked — login mới | Login bằng tài khoản đã locked | Báo "Tài khoản của bạn đã bị khóa"; không vào được app |
| A6 | Locked bị chặn ở Rules | Dùng tài khoản locked gọi Firestore trực tiếp (nếu test rules) | Mọi read/write bị `permission-denied` (`isNotLocked()` = false) |
| A7 | Tạo User không văng Admin | Admin mở User form → tạo user mới (mọi role) | Admin vẫn giữ session, không bị đăng xuất; user mới login được đúng role/ngày tạo |
| A8 | Admin tự khóa chính mình | Admin thử lock/delete chính mình (UI + bulk) | Bị chặn: "Không thể tự khóa/xóa tài khoản Admin hiện tại" |
| A9 | Email trùng khi tạo user | Tạo user với email đã tồn tại | Báo lỗi conflict "Email này đã được đăng ký"; rollback Auth user mồ côi |
| A10 | Login History | Login xong → Profile → xem login history | Ghi nhận phiên mới (device/platform); Admin xem được history của user khác |

## B. Avatar 3 role

| ID | Kịch bản | Kết quả mong đợi |
|----|----------|------------------|
| B1 | Đổi avatar Admin | Upload ảnh JPG/PNG/WEBP ≤ giới hạn → lưu OK, avatar hiển thị ngay (realtime) |
| B2 | Đổi avatar Manager | Như B1 |
| B3 | Đổi avatar Employee | Như B1 — rules `users.update` cho self `['avatarUrl','updatedAt']` áp cho mọi role |
| B4 | Avatar sai định dạng/quá nặng | File không phải ảnh hoặc quá `maxAvatarBytes` → báo lỗi validation, không ghi Firestore |
| B5 | Employee sửa field khác avatar | Cố sửa `role`/`status`/`email` qua console với token employee | Rules chặn (`affectedKeys().hasOnly(['avatarUrl','updatedAt'])`) |

## C. Realtime 2 máy

| ID | Kịch bản | Kết quả mong đợi |
|----|----------|------------------|
| C1 | Student list | Máy A thêm/sửa/xóa SV → máy B thấy cập nhật ≤ ~1s không cần reload (đang mở sẵn list) |
| C2 | Certificates | Máy A cấp/sửa/xóa cert của 1 SV → máy B ở student detail thấy realtime (`snapshots()` sub-collection) |
| C3 | Users | Admin khóa user trên máy A → máy B (user đó) bị đá ra (trùng A4) |
| C4 | Profile | Đổi avatar máy A → máy B cùng user thấy avatar mới |

## D. Search + Sort + Filter

| ID | Kịch bản | Kết quả mong đợi |
|----|----------|------------------|
| D1 | Search tiếng Việt không dấu | Gõ "nguyen" khớp "Nguyễn"; search theo mã SV/email/lớp/ngành |
| D2 | Debounce search | Gõ nhanh → chỉ query sau ~300ms, list không giật |
| D3 | Sort đa tiêu chí | Sort theo GPA/Tuổi/Mã SV/Họ tên/Ngày nhập học, asc+desc; tie-breaker theo `studentCode` → thứ tự ổn định, không nhảy dòng |
| D4 | Filter major/className/GPA | Kết hợp filter + search + sort đúng; chip filter xóa đúng field |
| D5 | Legacy doc thiếu field | Doc cũ thiếu `className`/`dateOfBirth`/`certificateCount` → không crash, fallback an toàn |

## E. Cascade Delete

| ID | Kịch bản | Kết quả mong đợi |
|----|----------|------------------|
| E1 | Xóa 1 SV có certificates | Confirm dialog → xóa cả `students/{id}` + toàn bộ `certificates/*` con; không còn orphan trên collectionGroup `/certificates` |
| E2 | Bulk delete nhiều SV | Checkbox chọn nhiều → xóa theo lô ≤450 ops; SV không tồn tại không làm fail cả batch |
| E3 | Xóa SV rồi vào `/certificates` global | Cert của SV đã xóa biến mất khỏi list tổng (do doc con đã bị xóa vật lý) |
| E4 | Delete User (Admin) | Soft-delete: `status=locked` + `isDeleted=true` + `deletedAt`; user đó login bị chặn ngay (isNotLocked check cả isDeleted) |

## F. Import / Export

| ID | Kịch bản | Kết quả mong đợi |
|----|----------|------------------|
| F1 | Import CSV 200+ dòng có lỗi | File ~250 dòng, ~30 dòng sai (email sai, GPA >4, trùng mã trong file, thiếu ngành) → Preview đếm đúng Tổng/Hợp lệ/Lỗi; tab "Dòng lỗi" liệt kê `#dòng` + lý do từng dòng |
| F2 | Commit import | Chỉ ghi dòng hợp lệ (WriteBatch 450/lô); mã đã tồn tại trên Firestore → `skippedCount` + toast "Đã nhập X (bỏ qua Y mã trùng)"; list SV realtime cập nhật |
| F3 | Import lại cùng file | Chạy F2 lần 2 → tất cả bị skip, `insertedCount = 0`, không duplicate |
| F4 | Import .xlsx | File Excel xuất từ Excel/Sheets mở được, parse đúng cột |
| F5 | CSV delimiter `;` và `,` | Excel locale VN xuất `;` → parse đúng; file `,` cũng đúng; UTF-8 BOM (tiếng Việt) không lỗi font |
| F6 | Import Certificates | Vào student detail → Import cert CSV → cert vào đúng `students/{id}/certificates`, `certificateCount` sync bằng aggregate `count()`; import lại → skip mã trùng (đã fix BUG-01) |
| F7 | Export Students → CSV | Share/tải file → mở bằng Excel: tiếng Việt không lỗi font (BOM), cột số đúng |
| F8 | Export Students/Certificates → XLSX | File `.xlsx` mở được bằng Excel/Sheets, đúng số dòng + header |
| F9 | Export danh sách đang filter | Export chỉ gồm các dòng đang hiển thị sau search/filter/sort |
| F10 | File sai định dạng | Chọn `.pdf`/`.txt` → chặn ở picker; file `.csv` rỗng/chỉ header → Empty State "Tệp không có dòng dữ liệu" |
| F11 | Employee không thấy Import/Export | UI ẩn với Employee + rules `canManageAcademicData()` chặn write trực tiếp |

## G. Regression DoD nhanh (mọi màn hình)

- Loading → Skeleton (không spinner); Empty → icon + CTA; Error → message + "Thử lại"; Happy path → data.
- Modal mở bàn phím Android không tràn (`ResponsiveModalFrame`); animation 150–250ms; toast tự ẩn 3s.

---

## Kết quả test tự động đã chạy (2026-12-12)

- `flutter analyze`: **0 error, 0 warning** (49 info — chủ yếu `deprecated_member_use` do Flutter SDK mới, xem BUG-06).
- `flutter test`: **7/7 PASSED** (RBAC matrix + 4 trạng thái DoD trên viewport 360px).
- `firebase deploy --only firestore:rules`: compiled + released OK.
- `scripts/qa_static_audit.sh`: **sẽ FAIL** ở bước 1 & 2 do BUG-02/03/04 — xem bug list.
