import 'package:karirku/data/repositories/auth_repository.dart';
import 'package:karirku/data/repositories/test_result_repository.dart';

/// Bungkus semua data yang dibutuhkan ProfileScreen dalam satu objek,
/// supaya cukup 1 kali FutureBuilder untuk seluruh halaman.
class ProfileData {
  final UserModel user;
  final TestResultModel testResult;

  ProfileData({required this.user, required this.testResult});

  String get initials {
    final f = user.firstName.isNotEmpty ? user.firstName[0] : '';
    final l = user.lastName.isNotEmpty ? user.lastName[0] : '';
    final result = (f + l).toUpperCase();
    return result.isEmpty ? '?' : result;
  }

  String get fullName => '${user.firstName} ${user.lastName}'.trim();

  String get nimAndProgram {
    if (user.nim.isEmpty && user.studyProgram.isEmpty) return '-';
    if (user.nim.isEmpty) return user.studyProgram;
    if (user.studyProgram.isEmpty) return user.nim;
    return '${user.nim} - ${user.studyProgram}';
  }
}

class ProfileController {
  final AuthRepository _authRepository = AuthRepository();
  final TestResultRepository _testResultRepository = TestResultRepository();

  /// Ambil data profil (Firebase Auth + Firestore 'users') sekaligus
  /// ringkasan hasil tes (Firestore 'test_results') untuk user yang login.
  Future<ProfileData> loadProfile() async {
    final currentUser = _authRepository.currentUser;
    if (currentUser == null) {
      throw Exception('Anda belum login.');
    }

    final user = await _authRepository.getUserData(currentUser.uid);
    if (user == null) {
      throw Exception('Data user tidak ditemukan.');
    }

    final testResult =
        await _testResultRepository.getResultByUid(currentUser.uid);

    return ProfileData(user: user, testResult: testResult);
  }

  Future<void> logout() => _authRepository.logout();
}
