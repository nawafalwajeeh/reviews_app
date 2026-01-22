import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';
import 'package:reviews_app/features/authentication/screens/login/login.dart';
import 'package:reviews_app/features/authentication/screens/onboarding/onboarding.dart';
import 'package:reviews_app/navigation_menu.dart';
import 'package:reviews_app/utils/exceptions/firebase_auth_exceptions.dart';
import 'package:reviews_app/utils/exceptions/firebase_exceptions.dart';
import 'package:reviews_app/utils/exceptions/format_exceptions.dart';
import 'package:reviews_app/utils/exceptions/platform_exceptions.dart';
import 'package:reviews_app/utils/logging/logger.dart';
import '../../../features/authentication/screens/signup/verify_email.dart';
import '../../../features/personalization/screens/locale/select_language.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/local_storage/storage_utility.dart';
import '../../../features/personalization/models/user_model.dart';
import '../../../utils/constants/colors.dart';
import '../../../utils/constants/sizes.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reviews_app/data/services/audit/audit_service.dart';
import 'package:reviews_app/features/admin/models/activity_log_model.dart';

class AuthenticationRepository extends GetxController {
  static AuthenticationRepository get instance => Get.find();

  /// Variables
  final deviceStorage = GetStorage();
  // late final Rx<User?> _firebaseUser;
  late final Rx<User?> _firebaseUser = Rx<User?>(_auth.currentUser);
  final _auth = FirebaseAuth.instance;

  /// getters
  Rx<User?> get firebaseUser => _firebaseUser;
  // Get Authenticated User data
  User? get authUser => _firebaseUser.value;

  // Check if the current user is a guest (anonymous)
  bool get isGuestUser => authUser != null && authUser!.isAnonymous;

  String get getUserID => _firebaseUser.value?.uid ?? "";

  String get getUserEmail => _firebaseUser.value?.email ?? "";

  String get getDisplayName => _firebaseUser.value?.displayName ?? "";

  String get getPhoneNo => _firebaseUser.value?.phoneNumber ?? "";

  String get getPhotoUrl => _firebaseUser.value?.photoURL ?? "";

  bool get isCurrentUser => getUserID == _firebaseUser.value?.uid;

  /// Helper for localization
  AppLocalizations get txt => AppLocalizations.of(Get.context!);

  /// Called Immediately when the [AuthenticationRepository]
  /// instance is created and ready to go ahead.
  @override
  void onReady() {
    super.onReady();
    // _firebaseUser = Rx<User?>(_auth.currentUser);
    _firebaseUser.value = Rx<User?>(_auth.currentUser).value;
    _firebaseUser.bindStream(_auth.userChanges());
    FlutterNativeSplash.remove();
    screenRedirect();
  }

  /// Function to show Relevant screen
  // void screenRedirect() async {
  //   final user = _firebaseUser.value;

  //   // Check if navigation is ready
  //   if (Get.key.currentContext == null) {
  //     // If not ready, wait and try again
  //     Future.delayed(const Duration(milliseconds: 100), screenRedirect);
  //     return;
  //   }

  //   if (user != null) {
  //     // check if user is not anonymose
  //     if (!user.isAnonymous) {
  //       // User Logged-In: If email verified let the user go to Home Screen else to the Email Verification Screen
  //       if (user.emailVerified) {
  //         // Initialize user specific storage
  //         await AppLocalStorage.init(user.uid);

  //         // If the user's email is verified, navigate to the main NavigationMenu
  //         Get.offAll(() => const NavigationMenu());
  //       } else {
  //         // If the user's email is not verified, navigate to VerifyEmailScreen(email)
  //         Get.offAll(() => VerifyEmailScreen(email: getUserEmail));
  //       }
  //     } else {
  //       // User is ANONYMOUS (Guest), Navigate directly to the NavigationMenu
  //       // Anonymous users are automatically considered "ready" to browse.
  //       Get.offAll(() => const NavigationMenu());
  //     }
  //   } else {
  //     // show [OnBoardingScreen] to the user the firstTime only
  //     // Local Storage: User is new or Logged out! If new then write IsFirstTime Local storage variable = true.
  //     deviceStorage.writeIfNull('IsFirstTime', true);
  //     deviceStorage.read('IsFirstTime') != true
  //         ? Get.offAll(() => const LoginScreen())
  //         : Get.offAll(() => const OnBoardingScreen());
  //   }
  // }

  /// Function to show Relevant screen
  void screenRedirect() async {
    final user = _firebaseUser.value;

    // Check if navigation is ready
    if (Get.key.currentContext == null) {
      // If not ready, wait and try again
      Future.delayed(const Duration(milliseconds: 100), screenRedirect);
      return;
    }

    if (user != null) {
      // User is logged in
      if (!user.isAnonymous) {
        // Authenticated user

        // 1. Check Maintenance Mode
        if (await _checkMaintenanceMode(user)) return;

        // 2. FETCH latest user data to check for BAN
        try {
          final userDoc = await FirebaseFirestore.instance
              .collection('Users')
              .doc(user.uid)
              .get();
          if (userDoc.exists) {
            final userModel = UserModel.fromSnapshot(userDoc);
            if (userModel.isBanned) {
              // Sign out and show beautiful popup
              await _auth.signOut();
              _showBannedSelectionDialog(userModel);
              return;
            }
          }
        } catch (e) {
          debugPrint('Error checking ban status: $e');
        }

        if (user.emailVerified) {
          // Initialize user specific storage
          await AppLocalStorage.init(user.uid);
          Get.offAll(() => const NavigationMenu());
        } else {
          Get.offAll(() => VerifyEmailScreen(email: getUserEmail));
        }
      } else {
        // Anonymous user
        if (await _checkMaintenanceMode(user)) return; // Check maintenance
        Get.offAll(() => const NavigationMenu());
      }
    } else {
      // User is not logged in - Check app flow

      deviceStorage.writeIfNull('IsFirstTime', true);

      final bool isFirstTime = deviceStorage.read('IsFirstTime') == true;
      final bool hasSelectedLanguage =
          deviceStorage.read('hasSelectedLanguage') == true;

      // PRIORITY 1: Language Selection (for first-time users)
      if (!hasSelectedLanguage) {
        // Show Language Selection Screen first
        Get.offAll(() => const SelectLanguageScreen());
        return;
      }

      // PRIORITY 2: Normal flow (OnBoarding or Login)
      // Maintenance check will happen when they try to actually login
      if (isFirstTime) {
        // Show OnBoarding after language selection
        Get.offAll(() => const OnBoardingScreen());
      } else {
        // Go directly to Login
        Get.offAll(() => const LoginScreen());
      }
    }
  }

  /// [AnonymousAuthentication]-SignIn-Anonymously-----------------
  Future<UserCredential> signInAnonymously() async {
    try {
      final userCredential = await _auth.signInAnonymously();

      // Check maintenance mode AFTER login to allow role verification
      if (await _checkMaintenanceMode(userCredential.user)) {
        // If blocked, sign out and throw error
        await _auth.signOut();
        throw txt.maintenanceModeError;
      }

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.user,
        description: txt.logAnonymousLogin,
        targetId: userCredential.user?.uid,
        targetType: 'User',
        overrideUserName: 'Guest User',
        overrideUserAvatar: '',
      );

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw AppFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// [EmailAuthentication]-SignIn-----------------
  Future<UserCredential> loginWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Check maintenance mode AFTER login to allow role verification
      if (await _checkMaintenanceMode(credential.user)) {
        // If blocked, sign out and throw error
        await _auth.signOut();
        throw txt.maintenanceModeError;
      }

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.user,
        description: txt.logLoggedInWithEmail,
        targetId: credential.user?.uid,
        targetType: 'User',
        metadata: {'email': email},
      );

      return credential;
    } on FirebaseAuthException catch (e) {
      throw AppFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// [EmailAuthentication]-REGESTER---------------
  Future<UserCredential> registerWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.user,
        description: txt.logRegisteredNewAccount,
        targetId: credential.user?.uid,
        targetType: 'User',
        metadata: {'email': email},
      );

      return credential;
    } on FirebaseAuthException catch (e) {
      throw AppFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// [GoogleAuthentication]-GOOGLE---------------
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Initialize Google Sign In
      await GoogleSignIn.instance.initialize();

      // Trigger the authentication flow
      final GoogleSignInAccount googleUser = await GoogleSignIn.instance
          .authenticate();

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      // Once signed in, return the UserCredential
      final credentialResult = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );

      // Check maintenance mode AFTER login to allow role verification
      if (await _checkMaintenanceMode(credentialResult.user)) {
        // If blocked, sign out and throw error
        await GoogleSignIn.instance.signOut();
        await _auth.signOut();
        throw txt.maintenanceModeError;
      }

      // Pro Logging
      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.user,
        description: txt.logLoggedInWithGoogle,
        targetId: credentialResult.user?.uid,
        targetType: 'User',
        metadata: {'email': googleUser.email},
        overrideUserName:
            googleUser.displayName ?? credentialResult.user?.displayName,
        overrideUserAvatar:
            googleUser.photoUrl ?? credentialResult.user?.photoURL,
      );

      return credentialResult;
    } on FirebaseAuthException catch (e) {
      throw AppFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      AppLoggerHelper.error('Something went wrong: $e');
      return null;
    }
  }

  /// [ReAuthentication] - RE AUTHENTICATE USER
  Future<void> reAuthenticateWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      // Create a credential
      AuthCredential credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );

      // Re-Authenticate
      await _auth.currentUser?.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw AppFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// [DeleteAccount] - DELETE USER ACCOUNT
  /// Remove user auth and Firestore account
  Future<void> deleteAccount() async {
    try {
      final uid = _auth.currentUser!.uid;

      // Pro Logging (Before deletion to ensure we have the user context)
      AppAuditService.instance.logAction(
        type: ActivityLogType.user,
        description: txt.logUserDeletedAccount,
        targetId: uid,
        targetType: 'User',
      );

      await UserRepository.instance.removeUserRecord(uid);
      await _auth.currentUser?.delete();
    } on FirebaseAuthException catch (e) {
      throw AppFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// [EmailAuthentication] - FORGET PASSWORD
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AppFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// [EmailVerification] - MAIL VEREFICATION
  Future<void> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw AppFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// [LogoutUser] - Valid for any Authentication
  Future<void> logout() async {
    try {
      // Update Presence to Offline
      if (Get.isRegistered<UserController>()) {
        await UserController.instance.setUserPresence(false);
      }

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.user,
        description: txt.logLoggedOut,
      );

      await GoogleSignIn.instance.signOut();
      await _auth.signOut();
      Get.offAll(() => const LoginScreen());
    } on FirebaseAuthException catch (e) {
      throw AppFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// Show premium banned dialog
  void _showBannedSelectionDialog(UserModel user) {
    Get.defaultDialog(
      title: "",
      titlePadding: EdgeInsets.zero,
      contentPadding: const EdgeInsets.all(AppSizes.defaultSpace),
      backgroundColor: Colors.transparent, // We use a container for styling
      content: Container(
        padding: const EdgeInsets.all(AppSizes.md),
        decoration: BoxDecoration(
          color: Get.isDarkMode ? AppColors.darkContainer : AppColors.white,
          borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            const Icon(Iconsax.security_user4, color: Colors.red, size: 80),
            const SizedBox(height: AppSizes.spaceBtwItems),
            Text(
              // "Access Restricted",
              AppLocalizations.of(Get.context!).accountRestricted,
              style: Theme.of(
                Get.context!,
              ).textTheme.headlineSmall!.copyWith(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),
            Text(
              // "Your account has been restricted by the administrator. Please contact support for more details.",
              AppLocalizations.of(Get.context!).accountBannedMessage,
              style: Theme.of(Get.context!).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
                onPressed: () {
                  Get.back();
                  Get.offAll(() => const LoginScreen());
                },
                child: Text(AppLocalizations.of(Get.context!).understand),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Check for Maintenance Mode
  Future<bool> _checkMaintenanceMode(User? user) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('SystemSettings')
          .doc('app')
          .get();

      if (doc.exists) {
        final maintenanceMode = doc.data()?['maintenanceMode'] ?? false;

        if (maintenanceMode) {
          // If user is logged in, check role
          if (user != null && !user.isAnonymous) {
            final userDoc = await FirebaseFirestore.instance
                .collection('Users')
                .doc(user.uid)
                .get();
            if (userDoc.exists) {
              final userModel = UserModel.fromSnapshot(userDoc);
              if (userModel.role == 'admin' || userModel.role == 'superAdmin') {
                return false; // Allow access
              }
            }
          }

          // Show Maintenance Dialog
          _showMaintenanceDialog();

          // Wait 10 seconds to allow user to read the message before any auto-logout/navigation
          await Future.delayed(const Duration(seconds: 10));

          return true; // Block access
        }
      }
      return false;
    } catch (e) {
      debugPrint('Error checking maintenance mode: $e');
      return false;
    }
  }

  /// Show Maintenance Mode Dialog
  void _showMaintenanceDialog() {
    Get.defaultDialog(
      title: "",
      titlePadding: EdgeInsets.zero,
      contentPadding: const EdgeInsets.all(AppSizes.defaultSpace),
      backgroundColor: Colors.transparent,
      barrierDismissible: false,
      onWillPop: () async => false,
      content: Container(
        padding: const EdgeInsets.all(AppSizes.lg),
        decoration: BoxDecoration(
          color: Get.isDarkMode ? AppColors.darkContainer : AppColors.white,
          borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Iconsax.setting_2,
                color: Colors.orange,
                size: 64,
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),
            Text(
              txt.underMaintenance,
              style: Theme.of(
                Get.context!,
              ).textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.sm),
            Text(
              txt.maintenanceDescription,
              style: Theme.of(Get.context!).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Iconsax.clock, size: 16, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    txt.checkBackLater,
                    style: Theme.of(
                      Get.context!,
                    ).textTheme.labelLarge?.copyWith(color: Colors.blue),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),
            // Admin Login Button (Hidden/Subtle)
            TextButton(
              onPressed: () {
                Get.back(); // Close dialog temporarily
                Get.to(() => const LoginScreen());
              },
              child: Text(
                txt.adminLogin,
                style: TextStyle(color: Colors.grey[400]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
