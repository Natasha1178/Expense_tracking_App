import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  var loading = false.obs;

  /// Creates account AND saves name + email to Firestore users collection
  Future<bool> signup(String name, String email, String password) async {
    try {
      loading.value = true;
      final cred = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save user profile to Firestore
      await firestore.collection("users").doc(cred.user!.uid).set({
        "name": name,
        "email": email,
        "createdAt": Timestamp.now(),
      });

      Get.snackbar("Success", "Account Created");
      return true;
    } on FirebaseAuthException catch (e) {
      Get.snackbar("Signup Failed", e.message ?? "Something went wrong");
      return false;
    } catch (e) {
      Get.snackbar("Error", e.toString());
      return false;
    } finally {
      loading.value = false;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      loading.value = true;
      await auth.signInWithEmailAndPassword(email: email, password: password);
      return true;
    } on FirebaseAuthException catch (e) {
      Get.snackbar("Login Failed", e.message ?? "Invalid credentials");
      return false;
    } catch (e) {
      Get.snackbar("Error", e.toString());
      return false;
    } finally {
      loading.value = false;
    }
  }
}