import 'dart:convert';
import 'dart:developer' as dev;

import 'package:firebase_auth/firebase_auth.dart';

enum OperationType {
  create('create'),
  update('update'),
  delete('delete'),
  list('list'),
  get('get'),
  write('write');

  const OperationType(this.value);
  final String value;
}

String handleFirestoreError(
  Object error,
  OperationType operationType,
  String? path,
) {
  User? currentUser;
  try {
    currentUser = FirebaseAuth.instance.currentUser;
  } catch (_) {
    currentUser = null;
  }

  final payload = {
    'error': error.toString(),
    'operationType': operationType.value,
    'path': path,
    'authInfo': {
      'userId': currentUser?.uid,
      'email': currentUser?.email,
      'emailVerified': currentUser?.emailVerified,
      'tenantId': currentUser?.tenantId,
      'providerInfo': currentUser?.providerData
              .map((p) => {'providerId': p.providerId, 'email': p.email})
              .toList() ??
          const [],
    },
  };
  final jsonString = jsonEncode(payload);
  dev.log('Firestore Error: $jsonString', name: 'FirestoreError');
  return jsonString;
}

String extractFirestoreErrorMessage(Object error, String fallback) {
  final raw = error is FirebaseException ? error.message : error.toString();
  if (raw == null || raw.isEmpty) return fallback;
  final lower = raw.toLowerCase();
  if (lower.contains('permission_denied') ||
      lower.contains('permission-denied')) {
    return "You don't have permission for this action. Please check your account role.";
  }
  if (lower.contains('unavailable')) {
    return 'Network unavailable. Please check your internet connection.';
  }
  if (lower.contains('quota exceeded')) {
    return 'Daily database quota reached. Please try again tomorrow.';
  }
  if (error is ArgumentError && error.message != null) {
    return error.message.toString();
  }
  if (error is StateError) {
    return error.message;
  }
  return raw;
}
