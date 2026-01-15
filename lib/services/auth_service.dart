import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../data/repositories/user_repository.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserRepository _userRepository = UserRepository();

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserModel?> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;
      if (user == null) return null;

      return await _userRepository.createUser(
        uid: user.uid,
        email: email,
        username: username,
      );
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Sign up failed';
    } catch (e) {
      throw 'An unexpected error occurred';
    }
  }

  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;
      if (user == null) return null;

      return await getUserData(user.uid);
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Sign in failed';
    } catch (e) {
      throw 'An unexpected error occurred';
    }
  }

  Future<UserModel?> getUserData(String uid) async {
    return await _userRepository.getUserData(uid);
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _userRepository.clearCache();
  }
}
