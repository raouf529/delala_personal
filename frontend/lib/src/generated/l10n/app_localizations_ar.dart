// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'دلالة';

  @override
  String get splashTitle1 => 'بيع وشراء المنتجات المستعملة';

  @override
  String get splashDesc1 => 'انضم إلى أكبر سوق\nللمنتجات المستعملة في الجزائر.';

  @override
  String get getStarted => 'ابدأ';

  @override
  String get skip => 'تخطي';

  @override
  String get splashTitle2 => 'اكتشف وبع بكل سهولة';

  @override
  String get splashDesc2 => 'اكتشف منتجات مميزة وانشر\nمنتجاتك بخطوات بسيطة.';

  @override
  String get next => 'التالي';

  @override
  String get splashTitle3 => 'ابدأ استكشاف دلالة';

  @override
  String get splashDesc3 =>
      'اكتشف منتجات مميزة أو انشر منتجاتك بسهولة. انضم إلينا أو تصفح كضيف.';

  @override
  String get diverseSelection => 'تشكيلة متنوعة';

  @override
  String get easyListing => 'نشر سهل';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get continueAsGuest => 'المتابعة كضيف';

  @override
  String get welcome => 'مرحبًا بك في دلالة';

  @override
  String get signInToContinue => 'سجّل الدخول لمواصلة التسوق';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get enterEmail => 'أدخل بريدك الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get enterPassword => 'أدخل كلمة المرور';

  @override
  String get forgotPassword => 'هل نسيت كلمة المرور؟';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get noAccount => 'ليس لديك حساب؟ ';

  @override
  String get usernameRequired => 'يرجى إدخال اسم المستخدم';

  @override
  String get usernameShort => 'يجب أن يحتوي اسم المستخدم على 3 أحرف على الأقل';

  @override
  String get emailRequired => 'يرجى إدخال البريد الإلكتروني';

  @override
  String get emailInvalid => 'يرجى إدخال بريد إلكتروني صحيح';

  @override
  String get phoneRequired => 'يرجى إدخال رقم الهاتف';

  @override
  String get phoneInvalid => 'يرجى إدخال رقم هاتف صحيح';

  @override
  String get passwordRequired => 'يرجى إدخال كلمة المرور';

  @override
  String get passwordShort => 'يجب أن تحتوي كلمة المرور على 6 أحرف على الأقل';

  @override
  String get confirmPasswordRequired => 'يرجى تأكيد كلمة المرور';

  @override
  String get passwordsNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get selectCity => 'اختر مدينتك';

  @override
  String get cityRequired => 'يرجى اختيار المدينة';

  @override
  String get signupSuccess => 'تم إنشاء الحساب بنجاح!';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get enterUsername => 'أدخل اسم المستخدم';

  @override
  String get phone => 'رقم الهاتف';

  @override
  String get enterPhone => 'أدخل رقم الهاتف';

  @override
  String get location => 'الموقع';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get homeTitle => 'سوقك';

  @override
  String get searchHint => 'ابحث عن المنتجات هنا';

  @override
  String get homeBannerTitle => 'امنح أغراضك حياة جديدة';

  @override
  String get homeBannerDesc => 'تسوق بذكاء. وفر المال. قلل الهدر.';

  @override
  String get publicity => 'إعلان';

  @override
  String get sponsored => 'ممّول';

  @override
  String get visit => 'زيارة';

  @override
  String get categories => 'الفئات';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get status => 'الحالة';

  @override
  String get discover => 'اكتشف';

  @override
  String get productDescription => 'وصف المنتج';

  @override
  String get noDescription => 'لا يوجد وصف متاح';

  @override
  String get messageSeller => 'مراسلة البائع';

  @override
  String get wishlistRemoved => 'تمت الإزالة من المفضلة';

  @override
  String get myWishlist => 'مفضلتي';

  @override
  String get clearWishlist => 'مسح المفضلة';

  @override
  String get clearConfirm => 'هل أنت متأكد من حذف جميع العناصر؟';

  @override
  String get cancel => 'إلغاء';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String get wishlistEmpty => 'قائمة المفضلة فارغة';

  @override
  String get wishlistHint => 'أضف العناصر التي تحبها إلى المفضلة';

  @override
  String get startShopping => 'ابدأ التسوق';

  @override
  String wishlistCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عناصر في المفضلة',
      one: 'عنصر واحد في المفضلة',
      zero: 'لا توجد عناصر في المفضلة',
    );
    return '$_temp0';
  }

  @override
  String get maxImages => 'يمكنك رفع 5 صور كحد أقصى';

  @override
  String remainingImages(Object count) {
    return 'تمت إضافة $count صور فقط (الحد الأقصى 5)';
  }

  @override
  String get itemNameRequired => 'يرجى إدخال اسم العنصر';

  @override
  String get categoryRequired => 'يرجى اختيار فئة';

  @override
  String get priceRequired => 'يرجى إدخال السعر';

  @override
  String get locationRequired => 'يرجى اختيار الموقع';

  @override
  String get publishSuccess => 'تم نشر العنصر بنجاح!';

  @override
  String get publishItem => 'نشر العنصر';

  @override
  String get uploadImages => 'ارفع صور منتجك';

  @override
  String get addPhotos => 'أضف حتى 5 صور';

  @override
  String get upload => 'رفع الصور';

  @override
  String get itemName => 'اسم العنصر';

  @override
  String get enterItemName => 'أدخل اسم العنصر';

  @override
  String get category => 'الفئة';

  @override
  String get selectCategory => 'اختر فئة';

  @override
  String get description => 'الوصف';

  @override
  String get describeItem => 'صف منتجك...';

  @override
  String get price => 'السعر';

  @override
  String get currency => 'دج';

  @override
  String get enterPrice => 'أدخل السعر بالدينار';

  @override
  String get messages => 'الرسائل';

  @override
  String get back => 'رجوع';

  @override
  String get following => 'المتابَعون';

  @override
  String get followers => 'المتابِعون';

  @override
  String get publications => 'المنشورات';

  @override
  String get follow => 'متابعة';

  @override
  String get message => 'رسالة';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي بنجاح';

  @override
  String get edit => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navWishlist => 'المفضلة';

  @override
  String get navAdd => 'إضافة';

  @override
  String get navMessages => 'الرسائل';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get viewProfile => 'عرض الملف الشخصي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get aboutUs => 'من نحن';

  @override
  String get helpSupport => 'المساعدة والدعم';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get aboutTitle => 'من نحن';

  @override
  String get aboutDescription =>
      'دلالة هو سوق موثوق لبيع وشراء المنتجات المستعملة في الجزائر.';

  @override
  String get aboutMissionTitle => 'مهمتنا';

  @override
  String get aboutMissionDesc =>
      'جعل التسوق المستعمل سهلًا وآمنًا ومتاحًا للجميع.';

  @override
  String get aboutWhyTitle => 'لماذا تختار دلالة';

  @override
  String get aboutWhy1 => 'سهل الاستخدام';

  @override
  String get aboutWhy2 => 'معاملات آمنة';

  @override
  String get aboutWhy3 => 'مجتمع كبير';

  @override
  String get aboutWhy4 => 'سوق محلي';

  @override
  String get aboutContactTitle => 'اتصل بنا';

  @override
  String get aboutEmail => 'البريد الإلكتروني';

  @override
  String get aboutPhone => 'الهاتف';

  @override
  String get helpTitle => 'المساعدة والدعم';

  @override
  String get faqTitle => 'الأسئلة الشائعة';

  @override
  String get faqQ1 => 'كيف يمكنني إنشاء حساب؟';

  @override
  String get faqQ2 => 'كيف أنشر منتجًا؟';

  @override
  String get faqQ3 => 'كيف أتواصل مع البائع؟';

  @override
  String get contactSupportTitle => 'الاتصال بالدعم';

  @override
  String get reportProblemTitle => 'الإبلاغ عن مشكلة';

  @override
  String get reportProblemDesc => 'أرسل لنا مشكلتك وسنرد عليك في أقرب وقت.';

  @override
  String get termsTitle => 'الشروط والأحكام';

  @override
  String get privacyTitle => 'سياسة الخصوصية';

  @override
  String get messageSentSuccessfully => 'تم ارسال رسالتك بنجاح';

  @override
  String get pleaseLogInFirst => 'please log in first';

  @override
  String get unfollow => 'إلغاء المتابعة';

  @override
  String get error => 'خطأ';

  @override
  String get cannotMessageYourself => 'لا يمكنك مراسلة نفسك';

  @override
  String get productDeleted => 'تم حذف المنتج بنجاح';

  @override
  String get productDeleteFailed => 'فشل حذف المنتج';

  @override
  String get deleteProduct => 'حذف المنتج';

  @override
  String get deleteProductConfirm => 'هل أنت متأكد من حذف هذا المنتج؟';

  @override
  String get notLoggedIn => 'أنت غير مسجل الدخول';
}
