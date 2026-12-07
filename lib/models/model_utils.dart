import 'package:cloud_firestore/cloud_firestore.dart';

/// Reads a date coming from Firestore.
///
/// A server timestamp that has not reached the server yet (for example when the
/// device is offline) is `null` in the local copy, so this returns `null` too.
DateTime? dateFromFirestore(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return null;
}
