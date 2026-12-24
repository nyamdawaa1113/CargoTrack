import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/user_model.dart';
import '../../models/user_role.dart';

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  // Утасны дугаарыг Firebase-д ашиглах email хэлбэрт оруулах
  String _emailFromPhone(String phone) {
    return '${phone.trim()}@cargotrack.app';
  }

  // Бүртгүүлэх
  Future<UserModel> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: _emailFromPhone(phone),
      password: password,
    );

    final user = credential.user!;

    final newUser = UserModel(
      id: user.uid,
      name: name.trim(),
      phone: phone.trim(),
      role: UserRole.user,
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(newUser.toMap());

    return newUser;
  }

  // Нэвтрэх
  Future<UserModel> signIn({
    required String phone,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: _emailFromPhone(phone),
      password: password,
    );

    final user = credential.user!;

    final doc = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();

    if (!doc.exists || doc.data() == null) {
      throw Exception('Хэрэглэгчийн мэдээлэл олдсонгүй.');
    }

    return UserModel.fromMap(user.uid, doc.data()!);
  }

  // Гарах
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Нэвтрэлтийн төлөвийг сонсох
  Stream<UserModel?> authStateChanges() {
    return _auth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;

      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();

      if (!doc.exists || doc.data() == null) return null;

      return UserModel.fromMap(user.uid, doc.data()!);
    });
  }
}