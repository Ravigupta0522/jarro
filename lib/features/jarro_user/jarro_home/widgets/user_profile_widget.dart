// import 'package:vfoods/core/helpers/exports.dart';
// import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

// class UserProfileScreen extends StatefulWidget {
//   const UserProfileScreen({super.key});

//   @override
//   State<UserProfileScreen> createState() => _UserProfileScreenState();
// }

// class _UserProfileScreenState extends State<UserProfileScreen> {
//   final authController = Get.find<AuthController>();
//   final orderController = Get.find<UserOrderController>();
//   final RxBool hasDetailsEntered = false.obs;
//   bool _dialogShown = false;

//   @override
//   void initState() {
//     super.initState();
//     // Load stored details if available
//     final storedFullName = StorageService().userFullName;
//     final storedMobile = StorageService().userMobile;
//     if (storedFullName != null && storedMobile != null) {
//       orderController.userNameController.text = storedFullName;
//       orderController.userMobileController.text = storedMobile;
//       hasDetailsEntered.value = true;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: appBar(),
//       body: Obx(() {
//         if (authController.user.value == null &&
//             !hasDetailsEntered.value &&
//             !_dialogShown) {
//           _dialogShown = true;
//           WidgetsBinding.instance.addPostFrameCallback((_) {
//             _showUserDetailsDialog();
//           });
//         }

//         final username = authController.user.value?.username ??
//             orderController.userNameController.text;
//         final email = authController.user.value?.email ?? '';
//         final phone = orderController.userMobileController.text;

//         return Stack(
//           children: [
//             Container(
//               height: 120,
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [AppColors.green, AppColors.flashGreen],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 borderRadius:
//                     BorderRadius.vertical(bottom: Radius.circular(24)),
//               ),
//             ),
//             SingleChildScrollView(
//               padding: const EdgeInsets.only(top: 30, left: 16, right: 16),
//               child: AnimatedShimmer(
//                 child: Column(
//                   children: [
//                     _profileCard(username, email, phone),
//                     verticalSpace30,
//                     Wrap(
//                       spacing: 16,
//                       runSpacing: 16,
//                       children: [
//                         _actionCard(Icons.shopping_bag_outlined, 'Orders'),
//                         _actionCard(Icons.favorite_border, 'Favorites'),
//                         _actionCard(
//                             Icons.account_balance_wallet_outlined, 'Wallet'),
//                         _actionCard(Icons.settings_outlined, 'Settings'),
//                       ],
//                     ),
//                     verticalSpace30,
//                     SizedBox(
//                       width: double.infinity,
//                       height: 50,
//                       child: PrimaryButton(
//                         text: 'Logout',
//                         // onPressed: authController.logOut,
//                         onPressed: () {},
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         );
//       }),
//     );
//   }

//   AppBar appBar() {
//     return AppBar(
//       title: const Text(
//         'User Profile',
//         style: f20BoldWhite,
//       ),
//       iconTheme: const IconThemeData(color: AppColors.white),
//       backgroundColor: AppColors.green,
//       elevation: 0,
//     );
//   }

//   Widget _profileCard(String username, String email, String phone) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(4), // Border thickness
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border:
//                   Border.all(color: AppColors.green, width: 2), // Green border
//             ),
//             child: const CircleAvatar(
//               radius: 40,
//               backgroundColor: AppColors.grey300,
//               child: Icon(Icons.person, size: 40, color: AppColors.white),
//             ),
//           ),
//           horizontalSpace15,
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Text('Hello, $username', style: f18BoldBlack),
//                     ),
//                     GestureDetector(
//                       onTap: _showUserDetailsDialog,
//                       child: const Icon(Icons.edit, color: AppColors.green),
//                     ),
//                   ],
//                 ),
//                 verticalSpace5,
//                 if (email.isNotEmpty) Text(email, style: f14RegularGrey),
//                 verticalSpace10,
//                 Text(phone, style: f14RegularGrey),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _actionCard(IconData icon, String title) {
//     return Container(
//       width: 150,
//       padding: const EdgeInsets.symmetric(vertical: 20),
//       decoration: BoxDecoration(
//         color: AppColors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           Icon(icon, color: AppColors.green, size: 30),
//           verticalSpace10,
//           Text(title, style: f16BoldBlack),
//         ],
//       ),
//     );
//   }

//   void _showUserDetailsDialog() {
//     Get.dialog(
//       // ignore: deprecated_member_use
//       WillPopScope(
//         onWillPop: () async {
//           Get.back();
//           return false;
//         },
//         child: AlertDialog(
//           shape:
//               RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           titlePadding: const EdgeInsets.only(left: 16, right: 16, top: 16),
//           title: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text(AppStrings.enterYourDetails, style: f20BoldBlack),
//               GestureDetector(
//                 onTap: () => Get.back(), // Only close dialog
//                 child: const Icon(Icons.close, color: AppColors.grey),
//               ),
//             ],
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               AppTextField(
//                 textEditingController: orderController.userNameController,
//                 hintText: AppStrings.name,
//                 titleText: AppStrings.name,
//                 textCapitalization: TextCapitalization.words,
//               ),
//               verticalSpace15,
//               AppTextField(
//                 textEditingController: orderController.userMobileController,
//                 hintText: AppStrings.mobileNumber,
//                 titleText: AppStrings.mobileNumber,
//                 keyboardType: TextInputType.phone,
//                 textMaxLength: 10,
//               ),
//               verticalSpace20,
//               SizedBox(
//                 width: double.infinity,
//                 height: 50,
//                 child: PrimaryButton(
//                   onPressed: () {
//                     if (validate()) {
//                       StorageService().setUserInfo([
//                         orderController.userNameController.text.trim(),
//                         orderController.userMobileController.text.trim()
//                       ]);
//                       hasDetailsEntered.value = true;
//                       Get.back(); // Close dialog only
//                     }
//                   },
//                   text: AppStrings.confirm,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       barrierDismissible: false,
//     );
//   }

//   bool validate() {
//     if (orderController.userNameController.text.trim().isEmpty) {
//       Helpers.showSnackBar('Please enter your name');
//       return false;
//     }
//     if (orderController.userMobileController.text.trim().isEmpty) {
//       Helpers.showSnackBar(
//         'Please enter your mobile number',
//       );
//       return false;
//     }
//     return true;
//   }
// }
