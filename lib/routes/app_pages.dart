import 'package:get/get.dart';
import 'package:reviews_app/features/authentication/screens/login/login.dart';
import 'package:reviews_app/features/authentication/screens/onboarding/onboarding.dart';
import 'package:reviews_app/features/authentication/screens/password_configuration/forget_password.dart';
import 'package:reviews_app/features/authentication/screens/signup/signup_screen.dart';
import 'package:reviews_app/features/authentication/screens/signup/verify_email.dart';
import 'package:reviews_app/features/personalization/screens/address/address.dart';
import 'package:reviews_app/features/personalization/screens/profile/profile.dart';
import 'package:reviews_app/features/personalization/screens/settings/settings.dart';
import 'package:reviews_app/features/review/screens/gallery/gallery.dart';
import 'package:reviews_app/features/review/screens/home/home.dart';
import 'package:reviews_app/features/review/screens/place/places_screen.dart';
import 'package:reviews_app/features/review/screens/place_details/place_details.dart';
import 'package:reviews_app/features/review/screens/search/search.dart';
import 'package:reviews_app/features/review/screens/wishlist/wishlist.dart';
import 'package:reviews_app/features/review/screens/categories/all_categories.dart';
import 'package:reviews_app/features/review/screens/categories/category_places.dart';
import 'package:reviews_app/features/review/screens/map/place_map.dart';
import 'package:reviews_app/features/authentication/screens/password_configuration/reset_password.dart';
import 'package:reviews_app/common/widgets/success_screen/success_screen.dart';
import 'package:reviews_app/features/review/screens/creator/creators_screen.dart';
import 'package:reviews_app/features/review/screens/creator/creator_details.dart';
import 'package:reviews_app/features/review/screens/posts/posts.dart';
import 'package:reviews_app/features/review/screens/notifications/notifications.dart';
import 'package:reviews_app/features/review/screens/place/add_new_place.dart';
import 'package:reviews_app/features/review/screens/place/edit_place.dart';
import 'package:reviews_app/features/chat/screens/chat_list_screen.dart';
import 'package:reviews_app/features/chat/screens/chat_screen.dart';
import 'package:reviews_app/features/personalization/screens/locale/select_language.dart';
import 'package:reviews_app/features/personalization/screens/address/add_new_address.dart';
import 'package:reviews_app/features/personalization/screens/wallet/recharge_screen.dart';
import 'package:reviews_app/features/personalization/screens/settings/about_us.dart';
import 'package:reviews_app/features/review/screens/barcode/barcode_scanner.dart';
import 'package:reviews_app/features/review/screens/editor/video_editor_screen.dart';
import 'package:reviews_app/features/personalization/screens/profile/widgets/change_name.dart';
import 'package:reviews_app/features/personalization/screens/profile/widgets/change_username.dart';
import 'package:reviews_app/features/personalization/screens/profile/widgets/change_phone_number.dart';
import 'package:reviews_app/features/personalization/screens/profile/widgets/change_bio.dart';
import 'package:reviews_app/features/personalization/screens/profile/widgets/change_gender.dart';
import 'package:reviews_app/features/personalization/screens/profile/widgets/change_dob.dart';
import 'package:reviews_app/features/personalization/screens/profile/widgets/re_authenticate_user_login_form.dart';
import '../features/review/models/place_model.dart';
import '../features/review/screens/place_reviews/place_comments.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.home, page: () => const HomeScreen()),
    GetPage(name: AppRoutes.favourites, page: () => const FavouriteScreen()),
    GetPage(name: AppRoutes.settings, page: () => const SettingsScreen()),
    GetPage(name: AppRoutes.search, page: () => SearchScreen()),
    GetPage(name: AppRoutes.allPlacess, page: () => const AllPlacesScreen()),
    GetPage(name: AppRoutes.gallery, page: () => const ImageGalleryScreen()),
    // GetPage(name: AppRoutes.gallery, page: () => const ImageGalleryScreen()),
    GetPage(
      name: AppRoutes.placesDetail,
      page: () => PlaceDetailsScreen(place: PlaceModel.empty()),
    ),
    GetPage(
      name: AppRoutes.placeReviews,
      page: () => PlaceCommentsScreen(place: PlaceModel.empty()),
    ),
    GetPage(name: AppRoutes.userProfile, page: () => const ProfileScreen()),
    GetPage(name: AppRoutes.userAddress, page: () => const UserAddressScreen()),
    GetPage(name: AppRoutes.signup, page: () => const SignupScreen()),
    GetPage(name: AppRoutes.verifyEmail, page: () => const VerifyEmailScreen()),
    GetPage(name: AppRoutes.signIn, page: () => const LoginScreen()),
    GetPage(
      name: AppRoutes.forgetPassword,
      page: () => const ForgetPasswordScreen(),
    ),
    GetPage(name: AppRoutes.onBoarding, page: () => const OnBoardingScreen()),
    GetPage(
      name: AppRoutes.categories,
      page: () => const AllCategoriesScreen(),
    ),
    GetPage(
      name: AppRoutes.subCategories,
      page: () => CategoryPlacesScreen(category: Get.arguments),
    ),
    GetPage(name: AppRoutes.mapScreen, page: () => const PlacesMapScreen()),
    GetPage(
      name: AppRoutes.signupSuccess,
      page: () => SuccessScreen(
        image: Get.arguments['image'],
        title: Get.arguments['title'],
        subTitle: Get.arguments['subTitle'],
        onPressed: Get.arguments['onPressed'],
      ),
    ),
    GetPage(
      name: AppRoutes.resetPassword,
      page: () => ResetPasswordScreen(email: Get.arguments ?? ''),
    ),
    GetPage(name: AppRoutes.creators, page: () => const CreatorsScreen()),
    GetPage(
      name: AppRoutes.creatorDetails,
      page: () => CreatorDetailsScreen(creator: Get.arguments),
    ),
    GetPage(name: AppRoutes.posts, page: () => const PostsScreen()),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsScreen(),
    ),
    GetPage(name: AppRoutes.addPlace, page: () => const AddNewPlaceScreen()),
    GetPage(
      name: AppRoutes.editPlace,
      page: () => EditPlaceScreen(place: Get.arguments),
    ),
    GetPage(name: AppRoutes.chatList, page: () => const ChatListScreen()),
    GetPage(
      name: AppRoutes.chat,
      page: () => ChatScreen(
        roomId: Get.arguments['roomId'],
        targetUser: Get.arguments['targetUser'],
      ),
    ),
    GetPage(name: AppRoutes.language, page: () => const SelectLanguageScreen()),
    GetPage(
      name: AppRoutes.addAddress,
      page: () => const AddNewAddressScreen(),
    ),
    GetPage(name: AppRoutes.recharge, page: () => const RechargeScreen()),
    GetPage(name: AppRoutes.aboutUs, page: () => const AboutUsScreen()),
    GetPage(
      name: AppRoutes.barcodeScanner,
      page: () => const BarcodeScannerScreen(),
    ),
    GetPage(
      name: AppRoutes.videoEditor,
      page: () => VideoEditorScreen(file: Get.arguments),
    ),
    GetPage(name: AppRoutes.changeName, page: () => const ChangeName()),
    GetPage(name: AppRoutes.changeUsername, page: () => const ChangeUsername()),
    GetPage(name: AppRoutes.changePhone, page: () => const ChangePhone()),
    GetPage(name: AppRoutes.changeBio, page: () => const ChangeBio()),
    GetPage(name: AppRoutes.changeGender, page: () => const ChangeGender()),
    GetPage(name: AppRoutes.changeDob, page: () => const ChangeBirthDate()),
    GetPage(
      name: AppRoutes.reAuthenticate,
      page: () => const ReAuthLoginForm(),
    ),
    // Add more GetPage entries as needed
  ];
}
