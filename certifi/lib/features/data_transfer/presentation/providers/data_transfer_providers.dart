// lib/features/data_transfer/presentation/providers/data_transfer_providers.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/data_transfer_repository.dart';
import '../../data/repositories/firebase_data_transfer_repository.dart';

/// Provider repository Import/Export — presentation chỉ giao tiếp qua interface này.
final dataTransferRepositoryProvider = Provider<DataTransferRepository>((ref) {
  return FirebaseDataTransferRepository(FirebaseFirestore.instance);
});
