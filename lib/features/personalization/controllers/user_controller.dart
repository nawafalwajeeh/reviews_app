import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reviews_app/features/review/models/post_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';
import 'package:reviews_app/features/authentication/screens/signup/signup_screen.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/features/personalization/screens/profile/widgets/re_authenticate_user_login_form.dart';
import 'package:reviews_app/utils/constants/image_strings.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/network_manager.dart';
import 'package:reviews_app/utils/logging/logger.dart';
import 'package:reviews_app/utils/popups/full_screen_loader.dart';
import 'package:reviews_app/utils/popups/loaders.dart';
// import 'package:permission_handler/permission_handler.dart';

import '../../../localization/app_localizations.dart';
import '../../authentication/screens/login/login.dart';
import '../../../data/services/media/media_editor_service.dart';

class UserController extends GetxController with WidgetsBindingObserver {
  static UserController get instance => Get.find();
  // AppLocalizations get txt => AppLocalizations.of(Get.context!);

  final obscureText = false.obs;
  final profileLoading = false.obs;
  final imageUploading = false.obs;
  Rx<UserModel> user = UserModel.empty().obs;
  final verifyEmail = TextEditingController();
  final verifyPassword = TextEditingController();
  final userRepository = Get.put(UserRepository());
  GlobalKey<FormState> reAuthFormKey = GlobalKey<FormState>();
  final localStorage = GetStorage();

  @override
  void onInit() {
    super.onInit();
    userRepository.runMigration();
    WidgetsBinding.instance.addObserver(this);
    ever(blockedUsers, (_) => fetchBlockedUserDetails());
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    setUserPresence(false);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      setUserPresence(true);
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      setUserPresence(false);
    }
  }

  Future<void> setUserPresence(bool isOnline) async {
    // Only update if user is logged in
    if (AuthenticationRepository.instance.authUser != null &&
        !AuthenticationRepository.instance.authUser!.isAnonymous) {
      await userRepository.updateUserPresence(isOnline);
    }
  }

  // Profile Stats Observables
  final followersCount = 0.obs;
  final followingCount = 0.obs;
  final placesCount = 0.obs;
  final postsCount = 0.obs;

  @override
  void onReady() {
    super.onReady();
    fetchUserRecord();
    setUserPresence(true);
    fetchUserStats();
  }

  /// Initialize real-time streams for user stats
  void fetchUserStats() {
    // final uid = AuthenticationRepository.instance.authUser?.uid;
    final userId = AuthenticationRepository.instance.getUserID;
    if (userId.isEmpty) return;

    // Listen to Followers Count
    userRepository.getFollowersCountStream(userId).listen((int count) {
      followersCount.value = count;
    });

    // Listen to Following Count
    userRepository.getFollowingCountStream(userId).listen((int count) {
      followingCount.value = count;
    });

    // Listen to Places Count (Stream or Future - Using existing stream from repo if available, else standard query)
    userRepository.getPlacesByCreator(userId).listen((places) {
      placesCount.value = places.length;
    });

    // Listen to Posts Count (Stream or Future)
    // Assuming simple query for now or stream. Using simple query for efficiency unless realtime is critical.
    _fetchPostsCount(userId);
  }

  Future<void> _fetchPostsCount(String userId) async {
    try {
      final query = await FirebaseFirestore.instance
          .collection('Posts')
          .where('userId', isEqualTo: userId)
          .count()
          .get();
      postsCount.value = query.count ?? 0;
    } catch (e) {
      AppLoggerHelper.error('Error fetching posts count: $e');
    }
  }

  /// Save user Record from any Registration provider
  Future<void> saveUserRecordFromCredentials(
    UserCredential? userCredentials,
  ) async {
    try {
      // First Update Rx User and then check if user data is already stored. If not store new data
      await fetchUserRecord();

      // If no record already stored
      if (user.value.id!.isEmpty) {
        if (userCredentials != null) {
          // Convert Name to First and Last Name
          final nameParts = UserModel.nameParts(
            userCredentials.user!.displayName ?? '',
          );
          final username = UserModel.generateUsername(
            userCredentials.user!.displayName ?? '',
          );

          // Map Data
          final user = UserModel(
            id: userCredentials.user!.uid,
            firstName: nameParts[0],
            lastName: nameParts.length > 1
                ? nameParts.sublist(1).join(' ')
                : '',
            userName: username,
            email: userCredentials.user!.email ?? '',
            phoneNumber: userCredentials.user!.phoneNumber ?? '',
            profilePicture: userCredentials.user!.photoURL ?? '',
            createdAt: DateTime.now(),
          );

          // Save User Record
          await userRepository.saveUserRecord(user);
        }
      }
    } catch (e) {
      AppLoaders.warningSnackBar(
        // title: 'Data not saved',
        title: txt.dataNotSaved,
        // message:
        //     'Something went wrong while saving your information. You can re-save your data in your Profile.',
        message: txt.somethingWentWrong,
      );
    }
  }

  /// Save user Record
  Future<void> saveUserRecord(UserModel user) async {
    try {
      await fetchUserRecord();

      // If no record already stored
      if (this.user.value.id!.isEmpty) {
        await userRepository.saveUserRecord(user);
      }
    } catch (e) {
      AppLoaders.warningSnackBar(
        // title: 'Data not saved',
        title: txt.dataNotSaved,
        // message:
        //     'Something went wrong while saving your information. You can re-save your data in your Profile.',
        message: txt.somethingWentWrong,
      );
    }
  }

  /// Fetch user record
  Future<void> fetchUserRecord() async {
    try {
      profileLoading.value = true;
      final user = await userRepository.fetchUserDetails();
      this.user(user);
      fetchUserStats();
    } catch (e) {
      user(UserModel.empty());
    } finally {
      profileLoading.value = false;
    }
  }

  /// Delete Account Warning
  void deleteAccountWarningPopup() {
    Get.defaultDialog(
      contentPadding: const EdgeInsets.all(AppSizes.md),
      // title: 'Delete Account',
      title: txt.deleteAccount,
      // middleText:
      //     'Are you sure you want to delete your account permanently? This action is not reversible and all of your data will be removed permanently.',
      middleText: txt.deleteAccountConfirmation,
      confirm: ElevatedButton(
        onPressed: () async => await deleteUserAccount(),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          side: const BorderSide(color: Colors.red),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
          // child: Text('Delete'),
          child: Text(txt.delete),
        ),
      ),
      cancel: OutlinedButton(
        onPressed: () => Navigator.of(Get.overlayContext!).pop(),
        // child: Text('Cancel'),
        child: Text(txt.cancel),
      ),
    );
  }

  /// Delete user Account
  Future<void> deleteUserAccount() async {
    try {
      // Start Loading
      AppFullScreenLoader.openLoadingDialog(
        // 'Processing',
        txt.processing,
        AppImages.docerAnimation,
      );

      // Check Internet Connectivity
      final isConnected = await AppNetworkManager.instance.isConnected();
      if (!isConnected) {
        AppFullScreenLoader.stopLoading();
        return;
      }

      // first Re-Authenticate user
      final auth = AuthenticationRepository.instance;
      // Safety check: ensure user is logged in
      if (auth.authUser == null || auth.authUser!.providerData.isEmpty) {
        AppFullScreenLoader.stopLoading();
        return;
      }

      final provider = auth.authUser!.providerData
          .map((e) => e.providerId)
          .first;
      if (provider.isNotEmpty) {
        // Re Verify Auth Email
        if (provider == 'google.com') {
          await auth.signInWithGoogle();
          await auth.deleteAccount();
          AppFullScreenLoader.stopLoading();
          localStorage.write('REMEMBER_ME_EMAIL', '');
          localStorage.write('REMEMBER_ME_PASSWORD', '');
          AppLoaders.successSnackBar(
            // title: 'Account Deleted',
            title: txt.accountDeleted,
            // message: 'Your account has been deleted successfully.',
            message: txt.accountDeleted,
          );
          Get.off(() => const LoginScreen());
        } else if (provider == 'password') {
          AppFullScreenLoader.stopLoading();
          localStorage.write('REMEMBER_ME_EMAIL', '');
          localStorage.write('REMEMBER_ME_PASSWORD', '');
          AppLoaders.successSnackBar(
            // title: 'Account Deleted',
            title: txt.accountDeleted,
            // message: 'Your account has been deleted successfully.',
            message: txt.accountDeleted,
          );
          Get.to(() => const ReAuthLoginForm());
        }
      }
    } catch (e) {
      AppFullScreenLoader.stopLoading();
      // AppLoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
      AppLoaders.errorSnackBar(title: txt.ohSnap, message: e.toString());
    }
  }

  /// Re-Authenticate before deleting
  Future<void> reAuthenticateEmailAndPasswordUser() async {
    try {
      // Start Loading
      AppFullScreenLoader.openLoadingDialog(
        // 'Processing',
        txt.processing,
        AppImages.docerAnimation,
      );

      // Check Internet Connectivity
      final isConnected = await AppNetworkManager.instance.isConnected();
      if (!isConnected) {
        AppFullScreenLoader.stopLoading();
        return;
      }

      // Form validation
      if (!reAuthFormKey.currentState!.validate()) {
        AppFullScreenLoader.stopLoading();
        return;
      }

      // Re-Auth
      await AuthenticationRepository.instance
          .reAuthenticateWithEmailAndPassword(
            verifyEmail.text.trim(),
            verifyPassword.text.trim(),
          );
      await AuthenticationRepository.instance.deleteAccount();
      AppFullScreenLoader.stopLoading();
      Get.offAll(() => const LoginScreen());
    } catch (e) {
      AppFullScreenLoader.stopLoading();
      // AppLoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
      AppLoaders.errorSnackBar(title: txt.ohSnap, message: e.toString());
    }
  }

  /// Upload Profile Picture with Firebase Storage or SupaBase Storage
  Future<void> uploadUserProfilePicture() async {
    try {
      // Request photo permission with supBase only not needed with Firebase Storage
      // var photoStatus = await Permission.photos.request();

      // if (!photoStatus.isGranted) {
      //   AppLoaders.errorSnackBar(
      //     title: 'Permission Denied',
      //     message:
      //         'Please allow access to your photos to upload a profile picture.',
      //   );
      //   return;
      // }
      //-----------------------
      // Proceed with the image upload
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxHeight: 512,
        maxWidth: 512,
      );

      // If image picked, let user edit it
      File? finalImageFile;
      if (image != null) {
        final croppedFile = await MediaEditorService.cropImage(
          File(image.path),
          Get.context!,
        );
        if (croppedFile != null) {
          finalImageFile = croppedFile;
        } else {
          // User cancelled crop, stop upload
          return;
        }
      }

      // Check Internet Connectivity
      final isConnected = await AppNetworkManager.instance.isConnected();
      if (!isConnected) {
        AppFullScreenLoader.stopLoading();
        return;
      }
      // If image is not null
      if (finalImageFile != null) {
        imageUploading.value = true;
        // Upload Image
        //-------------------------
        // With Firebase Storage
        // final imageUrl = await userRepository.uploadImage(
        //   'Users/Images/Profile/',
        //   image,
        // );
        //-------------------------
        // get the userId
        final userId = AuthenticationRepository.instance.getUserID;
        // With Supabase Storage
        // https://iofzzsfucawjnemyrcnr.supabase.co/storage/v1/object/public/Images/Profile/review_profile_image_2.jpeg
        final imageUrl = await userRepository.uploadImage(
          'Users/Profile/$userId',
          XFile(finalImageFile.path),
        );
        debugPrint('Image URL: $imageUrl');

        // Update user Image Record
        Map<String, dynamic> json = {'ProfilePicture': imageUrl};
        await userRepository.updateSingleField(json);
        user.value.profilePicture = imageUrl;
        user.refresh();

        AppLoaders.successSnackBar(
          // title: 'Congratulations',
          title: txt.success,
          // message: 'Your Profile Image has been updated!',
          message: txt.profileImageUpdated,
        );
      }
    } catch (e) {
      AppLoggerHelper.error('Error uploading image: $e');
      // AppLoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
      AppLoaders.errorSnackBar(title: txt.ohSnap, message: e.toString());
    } finally {
      imageUploading.value = false;
    }
  }

  Future<List<PostModel>> fetchUserPosts(String userId) async {
    // Temporary method until PostController exposes a better one for specific user
    try {
      final query = await FirebaseFirestore.instance
          .collection('Posts')
          .where('userId', isEqualTo: userId)
          .orderBy('Timestamp', descending: true)
          .get();
      return query.docs.map((doc) => PostModel.fromSnapshot(doc)).toList();
    } catch (e) {
      return [];
    }
  }

  // Blocking Logic
  RxList<String> blockedUsers = <String>[].obs;
  RxList<UserModel> blockedUserProfiles = <UserModel>[].obs;

  Future<void> fetchBlockedUserDetails() async {
    try {
      if (blockedUsers.isEmpty) {
        blockedUserProfiles.clear();
        return;
      }
      final profiles = await userRepository.fetchUsersByIds(blockedUsers);
      blockedUserProfiles.assignAll(profiles);
    } catch (e) {
      AppLoggerHelper.error('Error fetching blocked user profiles: $e');
    }
  }

  Future<void> fetchBlockedUsers() async {
    final userId = AuthenticationRepository.instance.getUserID;
    if (userId.isEmpty) return;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('Users')
          .doc(userId)
          .collection('Blocked')
          .get();
      blockedUsers.value = snapshot.docs.map((e) => e.id).toList();
      // fetchBlockedUserDetails(); // Handled by 'ever' worker
    } catch (e) {
      AppLoggerHelper.error('Error fetching blocked users: $e');
    }
  }

  Future<void> blockUser(String targetUserId) async {
    final currentUserId = AuthenticationRepository.instance.getUserID;
    if (currentUserId.isEmpty) return;

    try {
      // Optimistic Update
      blockedUsers.add(targetUserId);

      // Persist to Firestore
      await FirebaseFirestore.instance
          .collection('Users')
          .doc(currentUserId)
          .collection('Blocked')
          .doc(targetUserId)
          .set({'blockedAt': FieldValue.serverTimestamp()});

      // Show localized success message
      // We need context or use Get.context for localization, or simple strings if acceptable
      // Using generic success/error helpers which are cleaner
      AppLoaders.successSnackBar(
        // title: 'Success',
        title: txt.success,
        // message: 'User blocked successfully', // Fallback if localization not available in controller easily
        message: txt.userBlocked
      );
    } catch (e) {
      blockedUsers.remove(targetUserId); // Revert
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  Future<void> unblockUser(String targetUserId) async {
    final currentUserId = AuthenticationRepository.instance.getUserID;
    if (currentUserId.isEmpty) return;

    try {
      blockedUsers.remove(targetUserId);

      await FirebaseFirestore.instance
          .collection('Users')
          .doc(currentUserId)
          .collection('Blocked')
          .doc(targetUserId)
          .delete();

      // AppLoaders.successSnackBar(title: 'Success', message: 'User unblocked');
      AppLoaders.successSnackBar(title: txt.success, message: txt.userUnbanned);
    } catch (e) {
      blockedUsers.add(targetUserId); // Revert
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  bool isUserBlocked(String userId) {
    return blockedUsers.contains(userId);
  }

  bool isAuthenticatedAndProceed(BuildContext context) {
    if (user.value.id!.isEmpty &&
        AuthenticationRepository.instance.authUser!.isAnonymous) {
      // Show a friendly message
      AppLoaders.warningSnackBar(
        // title: 'Requires Login',
        title: txt.requiresLogin,
        // message: 'Please log in or create an account to use this feature.',
        message: txt.pleaseLogInToUseFeature,
      );

      // Redirect to the Signup Screen
      // Get.offAll(() => SignupScreen());
      Get.to(() => SignupScreen());

      return false;
    }
    // Proceed with the action
    return true;
  }
}
