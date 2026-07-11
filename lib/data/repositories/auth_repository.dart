import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Model data user yang disimpan di Firestore
class UserModel {
  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String university;
  final String studyProgram;
  final String jenjang;
  final String semester;
  final String nim;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.university,
    required this.studyProgram,
    required this.jenjang,
    required this.semester,
    required this.nim,
    required this.createdAt,
  });

  /// Konversi ke Map untuk disimpan ke Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'university': university,
      'studyProgram': studyProgram,
      'jenjang': jenjang,
      'semester': semester,
      'nim': nim,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Konversi dari Firestore document ke UserModel
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      university: map['university'] ?? '',
      studyProgram: map['studyProgram'] ?? '',
      jenjang: map['jenjang'] ?? '',
      semester: map['semester'] ?? '',
      nim: map['nim'] ?? '',
      createdAt:
          DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

/// Result wrapper — menghindari throw/catch di UI
class AuthResult {
  final bool success;
  final String? errorMessage;
  final UserModel? user;

  AuthResult.success({this.user})
      : success = true,
        errorMessage = null;

  AuthResult.failure(this.errorMessage)
      : success = false,
        user = null;
}

/// Service utama untuk Authentication & Firestore
class AuthRepository {
  // Singleton — satu instance di seluruh app
  static final AuthRepository _instance = AuthRepository._internal();
  factory AuthRepository() => _instance;
  AuthRepository._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Nama collection di Firestore
  static const String _usersCollection = 'users';

  // ─────────────────────────────────────────────────────────────────────────
  // Cek user yang sedang login (null = belum login)
  // ─────────────────────────────────────────────────────────────────────────
  User? get currentUser => _auth.currentUser;

  /// Stream perubahan status login — berguna untuk auto-redirect
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ─────────────────────────────────────────────────────────────────────────
  // REGISTER
  // Proses:
  // 1. Buat akun di Firebase Authentication (email + password)
  // 2. Simpan data lengkap user ke Firestore collection 'users'
  // ─────────────────────────────────────────────────────────────────────────
  Future<AuthResult> register({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String university,
    required String studyProgram,
    required String jenjang,
    required String semester,
    required String nim,
  }) async {
    try {
      // Step 1: Buat akun di Firebase Auth
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credential.user!.uid;

      // Step 2: Update displayName di Firebase Auth
      await credential.user!.updateDisplayName('$firstName $lastName');

      // Step 3: Buat object UserModel
      final userModel = UserModel(
        uid: uid,
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        email: email.trim(),
        phone: phone.trim(),
        university: university.trim(),
        studyProgram: studyProgram.trim(),
        jenjang: jenjang,
        semester: semester.trim(),
        nim: nim.trim(),
        createdAt: DateTime.now(),
      );

      // Step 4: Simpan ke Firestore — doc ID = uid user
      await _firestore
          .collection(_usersCollection)
          .doc(uid)
          .set(userModel.toMap());

      return AuthResult.success(user: userModel);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_parseAuthError(e.code));
    } catch (e) {
      return AuthResult.failure('Terjadi kesalahan. Coba lagi.');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // LOGIN
  // Proses:
  // 1. Login via Firebase Authentication (email + password)
  // 2. Ambil data user dari Firestore
  // ─────────────────────────────────────────────────────────────────────────
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      // Step 1: Login via Firebase Auth
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credential.user!.uid;

      // Step 2: Ambil data user dari Firestore
      final doc = await _firestore.collection(_usersCollection).doc(uid).get();

      if (!doc.exists) {
        return AuthResult.failure('Data user tidak ditemukan.');
      }

      final userModel = UserModel.fromMap(doc.data()!);
      return AuthResult.success(user: userModel);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_parseAuthError(e.code));
    } catch (e) {
      return AuthResult.failure('Terjadi kesalahan. Coba lagi.');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // LOGOUT
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    await _auth.signOut();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Ambil data user dari Firestore berdasarkan uid
  // ─────────────────────────────────────────────────────────────────────────
  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection(_usersCollection).doc(uid).get();
      if (!doc.exists) return null;
      return UserModel.fromMap(doc.data()!);
    } catch (e) {
      return null;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Terjemahkan error code Firebase ke pesan Indonesia
  // ─────────────────────────────────────────────────────────────────────────
  String _parseAuthError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Gunakan email lain.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Password terlalu lemah. Min. 8 karakter.';
      case 'user-not-found':
        return 'Email tidak terdaftar.';
      case 'wrong-password':
        return 'Password salah. Coba lagi.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba beberapa saat lagi.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      default:
        return 'Terjadi kesalahan: $code';
    }
  }
}