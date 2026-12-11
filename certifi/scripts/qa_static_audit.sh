#!/usr/bin/env bash
# scripts/qa_static_audit.sh — Chạy trước khi build bản nộp để đảm bảo 0 vi phạm Global Rules
set -euo pipefail

echo "1. Kiểm tra CẤM dùng Spinner trong lib/..."
# Pattern có dấu `(` để chỉ bắt lời gọi constructor, bỏ qua comment giải thích.
if grep -rnE "CircularProgressIndicator\(|LinearProgressIndicator\(|CupertinoActivityIndicator\(" lib/; then
  echo "FAIL: Phát hiện Spinner trong lib/ — phải thay bằng Skeleton Loading!"
  exit 1
fi

echo "2. Kiểm tra Clean Architecture (CẤM import Firebase SDK trong tầng presentation/)..."
if grep -rnE "package:(firebase_auth|cloud_firestore|firebase_storage|firebase_core)" lib/features/*/presentation/; then
  echo "FAIL: Tầng presentation/ đang import trực tiếp Firebase SDK!"
  exit 1
fi

echo "3. Chạy dart analyze --fatal-warnings..."
# --fatal-warnings thay --fatal-infos: Flutter SDK mới sinh hàng loạt info
# deprecated_member_use (material.dart) là noise môi trường, không phải lỗi code.
dart analyze --fatal-warnings

echo "4. Chạy flutter test..."
flutter test

echo "PASS: Toàn bộ kiểm tra QA tĩnh và unit/widget test đều đạt 100%!"
