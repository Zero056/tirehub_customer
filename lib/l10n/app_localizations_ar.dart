// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تاير هب';

  @override
  String get home => 'الرئيسية';

  @override
  String get search => 'بحث';

  @override
  String get cart => 'السلة';

  @override
  String get orders => 'الطلبات';

  @override
  String get profile => 'حسابي';

  @override
  String get services => 'الخدمات';

  @override
  String get promotions => 'العروض';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get register => 'إنشاء حساب';

  @override
  String get identifier => 'رقم الموبايل أو البريد';

  @override
  String get password => 'كلمة المرور';

  @override
  String get fullName => 'الاسم بالكامل';

  @override
  String get mobile => 'رقم الموبايل';

  @override
  String get email => 'البريد الإلكتروني (اختياري)';

  @override
  String get individual => 'فرد';

  @override
  String get company => 'شركة';

  @override
  String get companyName => 'اسم الشركة';

  @override
  String get commercialReg => 'رقم السجل التجاري';

  @override
  String get taxReg => 'رقم التسجيل الضريبي (اختياري)';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get otpTitle => 'أدخل الرمز';

  @override
  String otpSent(String target) {
    return 'أرسلنا رمزًا من 6 أرقام إلى $target';
  }

  @override
  String get verify => 'تأكيد';

  @override
  String get resend => 'إعادة إرسال الرمز';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get resetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get sendCode => 'إرسال الرمز';

  @override
  String get welcome => 'اعثر على الإطارات المناسبة، مع التوصيل والتركيب.';

  @override
  String get featured => 'إطارات مميزة';

  @override
  String get popularBrands => 'ماركات شائعة';

  @override
  String get activeOffers => 'العروض الحالية';

  @override
  String get serviceShortcuts => 'الخدمات';

  @override
  String get installation => 'تركيب';

  @override
  String get repair => 'إصلاح';

  @override
  String get replacement => 'استبدال';

  @override
  String get tireReturn => 'إرجاع';

  @override
  String get width => 'العرض';

  @override
  String get aspectRatio => 'نسبة الارتفاع';

  @override
  String get rimDiameter => 'الجنط';

  @override
  String get brand => 'الماركة';

  @override
  String get season => 'الموسم';

  @override
  String get any => 'الكل';

  @override
  String get minPrice => 'أقل سعر';

  @override
  String get maxPrice => 'أعلى سعر';

  @override
  String get inStockOnly => 'المتوفر فقط';

  @override
  String get noResults => 'لا توجد إطارات مطابقة';

  @override
  String get addToCart => 'أضف إلى السلة';

  @override
  String get added => 'تمت الإضافة إلى السلة';

  @override
  String get specifications => 'المواصفات';

  @override
  String get loadIndex => 'مؤشر الحمولة';

  @override
  String get speedRating => 'مؤشر السرعة';

  @override
  String get origin => 'بلد المنشأ';

  @override
  String get warranty => 'الضمان';

  @override
  String warrantyMonths(int months) {
    return '$months شهر';
  }

  @override
  String get available => 'متوفر';

  @override
  String get unavailable => 'غير متوفر';

  @override
  String deliveryEstimate(int days) {
    return 'التوصيل خلال $days أيام تقريبًا';
  }

  @override
  String get quantity => 'الكمية';

  @override
  String get emptyCart => 'سلتك فارغة';

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get deliveryCharge => 'التوصيل';

  @override
  String get serviceCharge => 'التركيب';

  @override
  String get discount => 'الخصم';

  @override
  String get tax => 'الضريبة';

  @override
  String get total => 'الإجمالي';

  @override
  String get checkout => 'إتمام الطلب';

  @override
  String get coupon => 'كود الخصم';

  @override
  String get apply => 'تطبيق';

  @override
  String get withInstallation => 'إضافة التركيب';

  @override
  String get deliveryMethod => 'طريقة الاستلام';

  @override
  String get delivery => 'توصيل';

  @override
  String get pickup => 'استلام من الفرع';

  @override
  String get address => 'العنوان';

  @override
  String get addAddress => 'إضافة عنوان';

  @override
  String get selectAddress => 'اختر عنوانًا';

  @override
  String get paymentMethod => 'الدفع';

  @override
  String get cod => 'الدفع عند الاستلام';

  @override
  String get card => 'بطاقة خصم / ائتمان (فيزا، ماستركارد)';

  @override
  String get credit => 'آجل للشركات';

  @override
  String get placeOrder => 'تأكيد الطلب';

  @override
  String get priceChanged => 'تغيرت الأسعار. يرجى مراجعة الإجمالي الجديد.';

  @override
  String orderPlaced(String name) {
    return 'تم إنشاء الطلب $name';
  }

  @override
  String get currentOrders => 'الحالية';

  @override
  String get previousOrders => 'السابقة';

  @override
  String get noOrders => 'لا توجد طلبات بعد';

  @override
  String get orderDetails => 'تفاصيل الطلب';

  @override
  String get trackDelivery => 'تتبع التوصيل';

  @override
  String get cancelOrder => 'إلغاء الطلب';

  @override
  String get cancelReason => 'سبب الإلغاء';

  @override
  String get invoice => 'الفاتورة';

  @override
  String get confirm => 'تأكيد';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get requestService => 'طلب خدمة';

  @override
  String get serviceType => 'نوع الخدمة';

  @override
  String get date => 'التاريخ';

  @override
  String get timeSlot => 'الموعد';

  @override
  String get vehicle => 'السيارة (الماركة / الموديل / اللوحة)';

  @override
  String get notes => 'ملاحظات';

  @override
  String get submit => 'إرسال';

  @override
  String get requestReturn => 'طلب إرجاع';

  @override
  String get returnReason => 'السبب';

  @override
  String get myServices => 'خدماتي';

  @override
  String get noServices => 'لا توجد طلبات خدمة';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get noNotifications => 'لا توجد إشعارات';

  @override
  String get addresses => 'العناوين';

  @override
  String get language => 'اللغة';

  @override
  String get companyInfo => 'الشركة';

  @override
  String get creditStatus => 'حالة الائتمان';

  @override
  String get requestCredit => 'طلب شروط دفع آجل';

  @override
  String get line1 => 'عنوان الشارع';

  @override
  String get city => 'المدينة';

  @override
  String get pinOnMap => 'استخدم موقعي على الخريطة';

  @override
  String get driverOnTheWay => 'السائق في الطريق إليك';

  @override
  String get trackingUnavailable =>
      'التتبع المباشر متاح أثناء توجه السائق إليك.';

  @override
  String get genericError => 'حدث خطأ ما';

  @override
  String get verifyMobileFirst => 'يرجى تأكيد رقم الموبايل لإتمام الطلبات.';

  @override
  String get support => 'الدعم';

  @override
  String get chat => 'المحادثة';

  @override
  String get chatWithDriver => 'محادثة السائق';

  @override
  String get typeMessage => 'اكتب رسالة…';

  @override
  String get chatClosed => 'تم إغلاق هذه المحادثة.';

  @override
  String get supportTeam => 'دعم تاير هب';

  @override
  String get newTicket => 'تذكرة جديدة';

  @override
  String get subject => 'الموضوع';

  @override
  String get description => 'الوصف';

  @override
  String get callSupport => 'اتصل بالدعم';

  @override
  String get emailSupport => 'راسل الدعم';

  @override
  String get tickets => 'تذاكري';

  @override
  String get noTickets => 'لا توجد تذاكر';

  @override
  String get maintenanceTitle => 'سنعود قريبًا';

  @override
  String get helpWithOrder => 'مساعدة بخصوص هذا الطلب';

  @override
  String get payNow => 'ادفع الآن';

  @override
  String get awaitingPayment => 'في انتظار الدفع بالبطاقة';

  @override
  String get paymentRefresh => 'دفعت – تحديث';

  @override
  String get instapay => 'إنستاباي';

  @override
  String get instapayTitle => 'الدفع عبر إنستاباي';

  @override
  String get instapayAmount => 'المبلغ المطلوب تحويله';

  @override
  String get instapayStep1 => 'افتح تطبيق البنك أو تطبيق إنستاباي.';

  @override
  String get instapayStep2 =>
      'حوّل هذا المبلغ بالضبط إلى العنوان أو الرقم التالي.';

  @override
  String get instapayStep3 => 'اكتب رقم الطلب في ملاحظة التحويل.';

  @override
  String get instapayStep4 =>
      'أدخل الرقم المرجعي من الإيصال هنا ثم اضغط إرسال.';

  @override
  String get instapayAddress => 'عنوان إنستاباي';

  @override
  String get instapayMobile => 'رقم الموبايل';

  @override
  String get instapayName => 'اسم الحساب';

  @override
  String get orderNumber => 'رقم الطلب';

  @override
  String get transferReference => 'الرقم المرجعي للتحويل (من الإيصال)';

  @override
  String get transferNote => 'ملاحظة (اختياري)';

  @override
  String get addReceipt => 'إضافة صورة الإيصال (اختياري)';

  @override
  String get receiptAdded => 'تمت إضافة الإيصال';

  @override
  String get iHaveTransferred => 'تم التحويل – إرسال';

  @override
  String get awaitingConfirmation =>
      'استلمنا بيانات التحويل، وسنؤكد الدفع قريبًا.';

  @override
  String get completeInstapay => 'إكمال التحويل عبر إنستاباي';

  @override
  String get copied => 'تم النسخ';

  @override
  String instapayDeadline(int hours) {
    return 'يرجى التحويل خلال $hours ساعة وإلا سيُلغى الطلب.';
  }

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get required => 'مطلوب';

  @override
  String get passwordHint => 'استخدم 8 أحرف على الأقل';

  @override
  String get newHere => 'جديد على تاير هب؟';

  @override
  String get findYourSize => 'ابحث بمقاس الإطار';

  @override
  String get sizeHint => 'ستجده مكتوبًا على جانب الإطار';

  @override
  String get findTires => 'ابحث عن إطارات';

  @override
  String get searchTires => 'ماركة أو موديل أو مقاس';

  @override
  String get currentOrder => 'طلبك الحالي';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get filters => 'تصفية';

  @override
  String get clearFilters => 'مسح التصفية';

  @override
  String get showResults => 'عرض الإطارات';

  @override
  String tireCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إطار',
      few: '$count إطارات',
      two: 'إطاران',
      one: 'إطار واحد',
    );
    return '$_temp0';
  }

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتج',
      few: '$count منتجات',
      two: 'منتجان',
      one: 'منتج واحد',
    );
    return '$_temp0';
  }

  @override
  String get perTire => 'للإطار';

  @override
  String get viewCart => 'عرض السلة';

  @override
  String get browseTires => 'تصفح الإطارات';

  @override
  String get removedFromCart => 'تمت الإزالة من السلة';

  @override
  String get undo => 'تراجع';

  @override
  String get size => 'المقاس';

  @override
  String get productCode => 'كود المنتج';

  @override
  String get stepPlaced => 'تم الطلب';

  @override
  String get stepConfirmed => 'مؤكد';

  @override
  String get stepOnTheWay => 'في الطريق';

  @override
  String get stepDelivered => 'تم التوصيل';

  @override
  String get stepPickedUp => 'تم الاستلام';

  @override
  String get selectDate => 'اختر التاريخ';

  @override
  String get yourVehicle => 'سيارتك (اختياري)';

  @override
  String get vehicleMake => 'الماركة';

  @override
  String get vehicleModel => 'الموديل';

  @override
  String get plateNumber => 'رقم اللوحة';

  @override
  String get chooseTire => 'اختر إطارًا (اختياري)';

  @override
  String get cancelService => 'إلغاء الطلب';

  @override
  String get cancelServiceQuestion => 'هل تريد إلغاء طلب الخدمة؟';

  @override
  String get keepIt => 'الإبقاء عليه';

  @override
  String get delete => 'حذف';

  @override
  String get deleteAddressQuestion => 'هل تريد حذف هذا العنوان؟';

  @override
  String get noAddresses => 'لا توجد عناوين محفوظة';

  @override
  String get noPromotions => 'لا توجد عروض حاليًا';

  @override
  String get returnHowMany => 'كم إطارًا تريد إرجاعه؟';

  @override
  String get returnPickOne => 'اختر إطارًا واحدًا على الأقل للإرجاع';

  @override
  String get markAllRead => 'تحديد الكل كمقروء';

  @override
  String get yourAccount => 'حسابك';

  @override
  String get helpAndOffers => 'المساعدة والعروض';

  @override
  String get referenceTooShort => 'أدخل رقم المرجع من الإيصال';

  @override
  String get openInMaps => 'فتح في خرائط جوجل';

  @override
  String get serverAddress => 'عنوان الخادم';

  @override
  String get serverHelp => 'أدخل العنوان الذي أعطاك إياه مسؤول TireHub.';

  @override
  String get serverConnect => 'اتصال';

  @override
  String get serverInvalid =>
      'أدخل عنوان موقع يبدأ بـ https، مثل https://erp.example.com';

  @override
  String get serverNotFound =>
      'لم يرد أي موقع TireHub على هذا العنوان. تحقق من كتابته ومن اتصالك بالإنترنت.';

  @override
  String get serverReset => 'استخدام العنوان الأصلي';
}
