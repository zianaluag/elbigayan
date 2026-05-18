import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthApi {
  FirebaseAuth auth = FirebaseAuth.instance;
  FirebaseFirestore db = FirebaseFirestore.instance;

  Stream<User?> getUser() {
    return auth.authStateChanges();
  }

  Future<String?> signIn(String email, String password) async {
    try {
      await auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == "invalid-credential") {
        return "Invalid Credentials";
      } else if (e.code == "invalid-email") {
        return "Wrong email format";
      } else {
        return "Error: ${e.message}";
      }
    }
  }

  Future<String?> signUp(
    String email,
    String password,
    String firstName,
    String lastName,
    String username,
  ) async {
    try {
      UserCredential cred = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (cred.user != null) {
        await db.collection("users").doc(cred.user!.uid).set({
          'firstName': firstName,
          'lastName': lastName,
          'username': username,
          'email': email,
          'isVerified': false,
          'verificationSelfie': null,
          'verificationDate': null,
        });
      }
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == "email-already-exists" ||
          e.code == "email-already-in-use") {
        return "Email already exists";
      } else if (e.code == "invalid-email") {
        return "Wrong email format";
      } else {
        return "Error: ${e.message}";
      }
    }
  }

  Future<String?> signOut() async {
    try {
      await auth.signOut();
      return null;
    } on FirebaseAuthException catch (e) {
      return "${e.code}: ${e.message}";
    }
  }

  Future<void> updateUserProfile(
    String uid,
    Map<String, dynamic> updatedData,
  ) async {
    try {
      await db.collection("users").doc(uid).update(updatedData);
    } on FirebaseException catch (e) {
      print("Error updating profile: ${e.message}");
    }
  }
}
