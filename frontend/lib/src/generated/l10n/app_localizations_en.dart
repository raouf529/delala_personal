// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Dellala';

  @override
  String get splashTitle1 => 'Buy & Sell Pre-loved Items';

  @override
  String get splashDesc1 =>
      'Join the biggest second-hand\nmarketplace in Algeria.';

  @override
  String get getStarted => 'Get Started';

  @override
  String get skip => 'Skip';

  @override
  String get splashTitle2 => 'Discover & Sell with Ease';

  @override
  String get splashDesc2 =>
      'Explore unique pre-loved items and list\nyour own in just a few simple steps.';

  @override
  String get next => 'Next';

  @override
  String get splashTitle3 => 'Start Exploring Dellala';

  @override
  String get splashDesc3 =>
      'Discover unique items and list your own\nwith ease. Join our community or browse as a guest.';

  @override
  String get diverseSelection => 'Diverse Item Selection';

  @override
  String get easyListing => 'Easy Item Listing';

  @override
  String get login => 'Log In';

  @override
  String get signUp => 'Sign Up';

  @override
  String get continueAsGuest => 'Continue as Guest';

  @override
  String get welcome => 'Welcome to Dellala';

  @override
  String get signInToContinue => 'Sign in to continue shopping';

  @override
  String get email => 'Email Address';

  @override
  String get enterEmail => 'Enter your email';

  @override
  String get password => 'Password';

  @override
  String get enterPassword => 'Enter your password';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get signIn => 'Sign In';

  @override
  String get noAccount => 'Don\'t have an account? ';

  @override
  String get usernameRequired => 'Please enter your username';

  @override
  String get usernameShort => 'Username must be at least 3 characters';

  @override
  String get emailRequired => 'Please enter your email';

  @override
  String get emailInvalid => 'Please enter a valid email';

  @override
  String get phoneRequired => 'Please enter your phone number';

  @override
  String get phoneInvalid => 'Please enter a valid phone number';

  @override
  String get passwordRequired => 'Please enter your password';

  @override
  String get passwordShort => 'Password must be at least 6 characters';

  @override
  String get confirmPasswordRequired => 'Please confirm your password';

  @override
  String get passwordsNotMatch => 'Passwords do not match';

  @override
  String get selectCity => 'Select your city';

  @override
  String get cityRequired => 'Please select your city';

  @override
  String get signupSuccess => 'Sign up successful!';

  @override
  String get username => 'Username';

  @override
  String get enterUsername => 'Enter your username';

  @override
  String get phone => 'Phone Number';

  @override
  String get enterPhone => 'Enter your phone number';

  @override
  String get location => 'Location';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get homeTitle => 'Your marketplace';

  @override
  String get searchHint => 'Search for products here';

  @override
  String get homeBannerTitle => 'Give Your Items A Second Life';

  @override
  String get homeBannerDesc => 'Shop Smart. Save Money. Reduce Waste.';

  @override
  String get publicity => 'Publicity';

  @override
  String get sponsored => 'Sponsored';

  @override
  String get visit => 'Visit';

  @override
  String get categories => 'Categories';

  @override
  String get seeAll => 'See all';

  @override
  String get status => 'Status';

  @override
  String get discover => 'Discover';

  @override
  String get productDescription => 'Description Product';

  @override
  String get noDescription => 'No description available';

  @override
  String get messageSeller => 'Message Seller';

  @override
  String get wishlistRemoved => 'Removed from wishlist';

  @override
  String get myWishlist => 'My Wishlist';

  @override
  String get clearWishlist => 'Clear Wishlist';

  @override
  String get clearConfirm => 'Are you sure you want to remove all items?';

  @override
  String get cancel => 'Cancel';

  @override
  String get clearAll => 'Clear All';

  @override
  String get wishlistEmpty => 'Your wishlist is empty';

  @override
  String get wishlistHint => 'Add items you love to your wishlist';

  @override
  String get startShopping => 'Start Shopping';

  @override
  String wishlistCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items in your wishlist',
      one: '1 item in your wishlist',
      zero: 'No items in your wishlist',
    );
    return '$_temp0';
  }

  @override
  String get maxImages => 'You can only upload up to 5 images';

  @override
  String remainingImages(Object count) {
    return 'Only $count images were added (maximum 5 total)';
  }

  @override
  String get itemNameRequired => 'Please enter an item name';

  @override
  String get categoryRequired => 'Please select a category';

  @override
  String get priceRequired => 'Please enter a price';

  @override
  String get locationRequired => 'Please select a location';

  @override
  String get publishSuccess => 'Item published successfully!';

  @override
  String get publishItem => 'Publish Item';

  @override
  String get uploadImages => 'Upload your product images';

  @override
  String get addPhotos => 'Add up to 5 photos';

  @override
  String get upload => 'Upload Images';

  @override
  String get itemName => 'Item Name';

  @override
  String get enterItemName => 'Enter item name';

  @override
  String get category => 'Category';

  @override
  String get selectCategory => 'Select a category';

  @override
  String get description => 'Description';

  @override
  String get describeItem => 'Describe your item...';

  @override
  String get price => 'Price';

  @override
  String get currency => 'DZD';

  @override
  String get enterPrice => 'Enter price in DZD';

  @override
  String get messages => 'Messages';

  @override
  String get back => 'Back';

  @override
  String get following => 'Following';

  @override
  String get followers => 'Followers';

  @override
  String get publications => 'Publications';

  @override
  String get follow => 'Follow';

  @override
  String get message => 'Message';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get profileUpdated => 'Profile updated successfully';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get navHome => 'Home';

  @override
  String get navWishlist => 'Wishlist';

  @override
  String get navAdd => 'Add';

  @override
  String get navMessages => 'Messages';

  @override
  String get navProfile => 'Profile';

  @override
  String get viewProfile => 'View Profile';

  @override
  String get settings => 'Settings';

  @override
  String get aboutUs => 'About Us';

  @override
  String get helpSupport => 'Help & Support';

  @override
  String get logout => 'Log out';

  @override
  String get aboutTitle => 'About Us';

  @override
  String get aboutDescription =>
      'Dellala is a trusted marketplace for buying and selling pre-loved items in Algeria.';

  @override
  String get aboutMissionTitle => 'Our Mission';

  @override
  String get aboutMissionDesc =>
      'To make second-hand shopping simple, safe, and accessible for everyone.';

  @override
  String get aboutWhyTitle => 'Why Choose Dellala';

  @override
  String get aboutWhy1 => 'Easy to use';

  @override
  String get aboutWhy2 => 'Secure transactions';

  @override
  String get aboutWhy3 => 'Large community';

  @override
  String get aboutWhy4 => 'Local marketplace';

  @override
  String get aboutContactTitle => 'Contact Us';

  @override
  String get aboutEmail => 'Email';

  @override
  String get aboutPhone => 'Phone';

  @override
  String get helpTitle => 'Help & Support';

  @override
  String get faqTitle => 'Frequently Asked Questions';

  @override
  String get faqQ1 => 'How to create an account?';

  @override
  String get faqQ2 => 'How to publish a product?';

  @override
  String get faqQ3 => 'How to contact a seller?';

  @override
  String get contactSupportTitle => 'Contact Support';

  @override
  String get reportProblemTitle => 'Report a Problem';

  @override
  String get reportProblemDesc =>
      'Send us your issue and we will respond as soon as possible.';

  @override
  String get termsTitle => 'Terms & Conditions';

  @override
  String get privacyTitle => 'Privacy Policy';

  @override
  String get messageSentSuccessfully => 'message sent successfully';

  @override
  String get pleaseLogInFirst => 'please log in first';

  @override
  String get unfollow => 'Unfollow';

  @override
  String get error => 'Error';

  @override
  String get cannotMessageYourself => 'You cannot message yourself';

  @override
  String get productDeleted => 'Product deleted successfully';

  @override
  String get productDeleteFailed => 'Failed to delete product';

  @override
  String get deleteProduct => 'Delete Product';

  @override
  String get deleteProductConfirm =>
      'Are you sure you want to delete this product?';

  @override
  String get notLoggedIn => 'You are not logged in';
}
