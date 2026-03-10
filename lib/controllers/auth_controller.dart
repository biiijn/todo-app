// lib/controllers/auth_controller.dart
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../services/auth_service.dart';
import '../routes/app_routes.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  final Rx<User?> user = Rx<User?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  StreamSubscription<User?>? _authSubscription;

  @override
  void onInit() {
    super.onInit();
    // Listen to Firebase auth state changes manually
    _authSubscription = _authService.authStateChanges.listen((currentUser) {
      user.value = currentUser;
      _handleAuthChange(currentUser);
    });
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    super.onClose();
  }

  void _handleAuthChange(User? currentUser) {
    if (currentUser == null) {
      Get.offAllNamed(AppRoutes.login);
    } else {
      Get.offAllNamed(AppRoutes.home);
    }
  }

  bool get isLoggedIn => user.value != null;

  Future<void> register(String email, String password, String name) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final credential = await _authService.signUpWithEmail(email, password);
      await credential.user?.updateDisplayName(name);
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _authService.getErrorMessage(e.code);
    } catch (e) {
      errorMessage.value = 'An unexpected error occurred.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      await _authService.signInWithEmail(email, password);
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _authService.getErrorMessage(e.code);
    } catch (e) {
      errorMessage.value = 'An unexpected error occurred.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginWithGoogle() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final result = await _authService.signInWithGoogle();
      if (result == null) {
        errorMessage.value = 'Google Sign-In was cancelled.';
      }
    } on FirebaseAuthException catch (e) {
      final friendly = _authService.getErrorMessage(e.code);
      errorMessage.value = '$friendly (code: ${e.code})';
      debugPrint('Google FirebaseAuthException: code=${e.code}, message=${e.message}');
    } on PlatformException catch (e) {
      if (e.code == 'sign_in_failed') {
        errorMessage.value =
            'Google Sign-In failed (code: sign_in_failed). Check SHA-1/SHA-256 and google-services.json.';
      } else {
        errorMessage.value =
            'Google Sign-In failed (code: ${e.code}). ${e.message ?? 'Please try again.'}';
      }
      debugPrint('Google PlatformException: code=${e.code}, message=${e.message}');
    } catch (e) {
      errorMessage.value = 'Google Sign-In failed. $e';
      debugPrint('Google Sign-In unknown error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _authService.signOut();
  }

  String get userDisplayName =>
      user.value?.displayName ?? user.value?.email?.split('@')[0] ?? 'User';

  String get userEmail => user.value?.email ?? '';

  String get userInitials {
    final name = userDisplayName;
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'U';
  }

  String? get userPhotoUrl => user.value?.photoURL;
}
