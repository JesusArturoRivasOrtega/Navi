import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/sources/perfil_datasource.dart';

final legacyPerfilDataSourceProvider = Provider<PerfilDataSourceImpl>((ref) {
  return PerfilDataSourceImpl(
    firestore: FirebaseFirestore.instance,
    auth: FirebaseAuth.instance,
  );
});
