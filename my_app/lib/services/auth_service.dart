import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authServiceProvider = Provider((ref) => AuthService());

class AuthService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<Map<String, String>?> login(String email, String password, String expectedRole) async {
    try {
      // 1. Try to Sign In with Firebase Auth
      UserCredential? userCredential;
      
      try {
        userCredential = await _auth.signInWithEmailAndPassword(
          email: email.trim().toLowerCase(), 
          password: password
        );
      } on FirebaseAuthException catch (e) {
        // SPECIAL LOGIC: Auto-create the main admin account if it doesn't exist yet
        if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
          if (email == 'admin@grc.edu.ph' && password == 'admin123' && expectedRole == 'admin') {
            userCredential = await _auth.createUserWithEmailAndPassword(
              email: email, 
              password: password
            );
          } else {
            return null;
          }
        } else {
          return null;
        }
      }

      final uid = userCredential!.user!.uid;

      // 2. Verify or Create Role in Firestore
      final userDoc = await _db.collection('users').doc(uid).get();
      
      if (userDoc.exists) {
        final data = userDoc.data()!;
        if (data['role'] == expectedRole) {
          return {
            'id': uid,
            'role': data['role'],
            'name': data['name'] ?? 'User',
          };
        } else {
          // If role doesn't match, don't allow login
          await _auth.signOut();
          return null;
        }
      } else {
        // First time login for this Auth User (like the admin we just created)
        await _db.collection('users').doc(uid).set({
          'email': email.toLowerCase(),
          'name': expectedRole == 'admin' ? 'Admin Staff' : 'Student User',
          'role': expectedRole,
          'createdAt': FieldValue.serverTimestamp(),
        });
        
        return {
          'id': uid,
          'role': expectedRole,
          'name': expectedRole == 'admin' ? 'Admin Staff' : 'Student User',
        };
      }

    } catch (e) {
      return null;
    }
  }

  Future<String?> refreshUserRole(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data()?['role'] as String?;
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  Future<bool> registerStudent({
    required String email,
    required String password,
    required String name,
    required String studentId,
  }) async {
    try {
      // 1. Create in Firebase Auth
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim().toLowerCase(), 
        password: password
      );

      final uid = userCredential.user!.uid;

      // 2. Save detailed info to Firestore
      await _db.collection('users').doc(uid).set({
        'studentId': studentId,
        'email': email.toLowerCase(),
        'name': name,
        'role': 'student',
        'createdAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return true;
    } catch (e) {
      return false;
    }
  }
}
