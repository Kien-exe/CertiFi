# Bug List gửi Dev A — Sprint QA Hardening

Nguồn: audit code + chạy analyze/test ngày 2026-12-12. Mức độ: 🔴 chặn nộp / 🟡 nên fix / 🔵 note.

| ID | Mức | Module | Mô tả | Vị trí | Đề xuất |
|----|-----|--------|-------|--------|---------|
| BUG-01 | 🟡 | data_transfer | `commitCertificatesBatch` không check trùng `certificateCode` với Firestore → import lại cùng file tạo duplicate (phía students đã check, certificates thì không) | `lib/features/data_transfer/data/repositories/firebase_data_transfer_repository.dart` | ✅ **ĐÃ FIX** trong session này: thêm query `whereIn` nhóm 30 + `skippedIssues`, trả `skippedCount` đúng |
| BUG-02 | 🔴 | home | `CircularProgressIndicator` + error state chỉ là `Text` thuần → vi phạm "0 Spinner" + thiếu DoD Error/Retry; `qa_static_audit.sh` bước 1 FAIL | `lib/features/home/presentation/screens/home_screen.dart:17-18` | Thay loading bằng skeleton card/grid; error dùng `EmptyState`/`DoDStateBuilder` có nút Thử lại |
| BUG-03 | 🟡 | profile | `LinearProgressIndicator` upload avatar → match pattern bị cấm trong `qa_static_audit.sh` bước 1. Về bản chất là progress bar thật (có %), không phải spinner | `lib/features/profile/presentation/widgets/avatar_picker_sheet.dart:299` | Chọn 1: giữ code, sửa script audit cho phép `LinearProgressIndicator` có `value:` (progress xác định). Chọn 2: viết custom progress bar không dùng widget đó |
| BUG-04 | 🔴 | data_transfer | `data_transfer_providers.dart` (trong `presentation/`) import `package:cloud_firestore` → vi phạm Clean Architecture + `qa_static_audit.sh` bước 2 FAIL; provider cũng đặt sai chỗ so với plan (phải ở `core/providers/repository_providers.dart`) | `lib/features/data_transfer/presentation/providers/data_transfer_providers.dart:2` | Chuyển `dataTransferRepositoryProvider` sang `core/providers/repository_providers.dart`, xóa import cloud_firestore khỏi presentation; cập nhật import ở 2 màn hình student |
| BUG-05 | 🔵 | data_transfer | `TabularParser.parseStudents`: `dateOfBirth`/`enrolledAt` sai định dạng bị **âm thầm fallback** (`2004-01-01` / `DateTime.now()`) thay vì báo lỗi dòng — trong khi certificate thì flag lỗi. Test "import dòng lỗi" có thể miss case này | `lib/features/data_transfer/data/services/tabular_parser.dart` (~dòng 292-293) | Theo đúng plan gốc nên có thể giữ; nếu QA expect "mọi field sai đều báo lỗi" thì cần sửa parser thêm validation date |
| BUG-06 | 🟡 | tooling | `dart analyze --fatal-infos` trong `qa_static_audit.sh` sẽ FAIL vì **49 info** — chủ yếu `deprecated_member_use` (`package:flutter/material.dart` bị deprecated sau Flutter v3.47 pre-release trên máy build). Không phải bug logic nhưng script chặn | `scripts/qa_static_audit.sh` bước 3; toàn bộ `lib/` | Đổi `--fatal-infos` → `--fatal-warnings` (info deprecation là noise môi trường), hoặc pin Flutter version ổn định cho cả nhóm |
| BUG-07 | 🔵 | infra | `storage.rules` đã viết + đăng ký `firebase.json` nhưng **chưa deploy được**: project `certifi-8d17f` chưa provision Firebase Storage (cần "Get Started" trên Console 1 click). App không dùng Storage (avatar = data URL trong Firestore) nên không ảnh hưởng runtime | `storage.rules`, `firebase.json` | Sau khi Get Started: `firebase deploy --only storage`. Nếu không dùng Storage thật thì giữ file rules làm deliverable |
| BUG-08 | 🔵 | tooling | `qa_static_audit.sh` là bash script — trên Windows cần chạy qua Git Bash/WSL; `grep -rnE` không chạy được PowerShell/CMD | `scripts/qa_static_audit.sh` | Ghi chú trong README/SETUP: `bash scripts/qa_static_audit.sh`, hoặc viết thêm bản `.ps1` |

## Đã verify PASS (không cần fix)

- Tạo user bằng **Secondary Firebase App** → Admin không bị văng; rollback Auth user nếu Firestore fail.
- User `locked`/`isDeleted` bị chặn ở 3 lớp: `signInWithEmail`, `watchAuthState` realtime kick-out, `firestore.rules isNotLocked()`.
- Avatar: rules self-update `['avatarUrl','updatedAt']` cho mọi role; app chỉ gửi đúng 2 field.
- Realtime: mọi list/detail dùng `snapshots()` → 2 máy sync tức thì.
- Cascade delete SV→certificates: xóa vật lý sub-collection theo lô ≤450.
- Import students: WriteBatch 450, check trùng `whereIn` nhóm 30, skip + báo issue.
- Export: CSV có UTF-8 BOM (Excel tiếng Việt OK), XLSX qua package `excel` v4.
- `flutter test`: 7/7 pass; `flutter analyze`: 0 error/0 warning.
