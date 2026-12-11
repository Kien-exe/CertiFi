// lib/core/providers/repository_providers.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/data/repositories/firebase_auth_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/certificates/data/repositories/firebase_certificate_repository.dart';
import '../../features/certificates/domain/repositories/certificate_repository.dart';
import '../../features/data_transfer/data/repositories/firebase_data_transfer_repository.dart';
import '../../features/data_transfer/domain/repositories/data_transfer_repository.dart';
import '../../features/profile/data/repositories/firebase_profile_repository.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/students/data/repositories/firebase_student_repository.dart';
import '../../features/students/domain/repositories/student_repository.dart';
import '../../features/users/data/repositories/firebase_user_repository.dart';
import '../../features/users/domain/repositories/user_repository.dart';

/// Chế độ chạy Mock cho Dev A kiểm thử UI đủ 4 trạng thái DoD khi Dev B đang code Firebase
enum ContractSimulationMode { happyPath, empty, networkError }

final contractSimulationModeProvider =
    StateProvider<ContractSimulationMode>((ref) => ContractSimulationMode.happyPath);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepository(
    FirebaseAuth.instance,
    FirebaseFirestore.instance,
  );
});

/// Profile dùng Firebase thật: stream `users/{uid}` + avatar lưu dạng data URL
/// trong Firestore (Firebase Storage yêu cầu gói Blaze nên không dùng).
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return FirebaseProfileRepository(
    FirebaseFirestore.instance,
    FirebaseAuth.instance,
  );
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return FirebaseUserRepository(
    FirebaseFirestore.instance,
    FirebaseAuth.instance,
  );
});

final studentRepositoryProvider = Provider<StudentRepository>((ref) {
  return FirebaseStudentRepository(FirebaseFirestore.instance);
});

/// Certificate dùng Firebase thật: CRUD trong sub-collection
/// `students/{id}/certificates` + danh sách tổng qua collectionGroup.
final certificateRepositoryProvider = Provider<CertificateRepository>((ref) {
  return FirebaseCertificateRepository(
    firestore: FirebaseFirestore.instance,
  );
});

/// Import/Export CSV & Excel — presentation chỉ giao tiếp qua interface này,
/// FirebaseFirestore được inject tại tầng core (không import SDK trong presentation).
final dataTransferRepositoryProvider = Provider<DataTransferRepository>((ref) {
  return FirebaseDataTransferRepository(FirebaseFirestore.instance);
});
