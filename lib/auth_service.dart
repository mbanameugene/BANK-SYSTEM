import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  // Create a private instance of Firebase Auth
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream to track auth state changes (logged in vs logged out)
  Stream<User?> get userStateChanges => _auth.authStateChanges();

  // 1. SIGN UP METHOD
  Future<User?> signUpWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      // Return custom readable errors depending on Firebase codes
      if (e.code == 'weak-password') {
        throw 'The password provided is too weak.';
      } else if (e.code == 'email-already-in-use') {
        throw 'An account already exists for that email.';
      } else {
        throw e.message ?? 'An unknown error occurred.';
      }
    } catch (e) {
      throw e.toString();
    }
  }

  // 2. SIGN IN METHOD
  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw 'Invalid email or password details.';
      } else {
        throw e.message ?? 'An unknown error occurred.';
      }
    } catch (e) {
      throw e.toString();
    }
  }

  // 3. SIGN OUT METHOD
  Future<void> signOut() async {
    await _auth.signOut();
  }
}