import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../tasks/data/task_repository.dart';
import 'user_repository.dart';

class AuthService {
  AuthService({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
    UserRepository? userRepository,
    TaskRepository? taskRepository,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn(),
       _userRepository = userRepository ?? UserRepository(),
       _taskRepository = taskRepository ?? TaskRepository();

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  final UserRepository _userRepository;
  final TaskRepository _taskRepository;

  User? get currentUser => _firebaseAuth.currentUser;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _prepareSignedInUser(credential.user, addStarterTasks: true);
    return credential;
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _prepareSignedInUser(credential.user, addStarterTasks: false);
    return credential;
  }

  Future<UserCredential?> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null;

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    await _prepareSignedInUser(
      userCredential.user,
      addStarterTasks: userCredential.additionalUserInfo?.isNewUser == true,
    );
    return userCredential;
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _firebaseAuth.signOut();
  }

  String authErrorMessage(Object error) {
    if (error is FirebaseAuthException) {
      final rawMessage = error.message ?? '';
      final missingConfig =
          error.code == 'configuration-not-found' ||
          rawMessage.contains('CONFIGURATION_NOT_FOUND');

      if (missingConfig) {
        return 'Firebase Authentication is not enabled. Enable Email/Password and Google sign-in in Firebase Console.';
      }

      if (error.code == 'operation-not-allowed') {
        return 'This sign-in method is disabled in Firebase Console.';
      }

      if (error.code == 'account-exists-with-different-credential') {
        return 'An account already exists with this email using another sign-in method.';
      }

      if (error.code == 'user-not-found') {
        return 'No account was found for this email.';
      }
      if (error.code == 'wrong-password') {
        return 'Incorrect password.';
      }
      if (error.code == 'email-already-in-use') {
        return 'This email is already registered.';
      }
      if (error.code == 'invalid-email') return 'Enter a valid email address.';
      if (error.code == 'weak-password') return 'Use a stronger password.';
      if (error.code == 'network-request-failed') {
        return 'Check your internet connection.';
      }

      return rawMessage.isNotEmpty ? rawMessage : 'Authentication failed.';
    }

    if (error is PlatformException) {
      final googleConfigError =
          error.code == 'sign_in_failed' &&
          (error.message?.contains('ApiException: 10') == true ||
              error.message?.contains('DEVELOPER_ERROR') == true);

      if (googleConfigError) {
        return 'Google Sign-In is not configured for this Android app. Add the app signing SHA-1/SHA-256 in Firebase and rebuild.';
      }

      return error.message ?? 'Google Sign-In failed.';
    }

    return 'Something went wrong. Please try again.';
  }

  Future<void> _prepareSignedInUser(
    User? user, {
    required bool addStarterTasks,
  }) async {
    if (user == null) return;

    await _userRepository.upsertUser(user);

    if (!addStarterTasks) return;
    final hasTasks = await _taskRepository.hasAnyTasks(user.uid);
    if (!hasTasks) {
      await _taskRepository.createStarterTasks(user.uid);
    }
  }
}
