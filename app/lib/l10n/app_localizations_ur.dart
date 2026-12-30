// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appName => 'Esan Ride';

  @override
  String get otherLanguage => 'English';

  @override
  String get homeTitle => 'آج آپ کو کیا چاہیے؟';

  @override
  String get homeSubtitle => 'اٹک میں ڈرائیور تلاش کریں اور براہ راست فون کریں';

  @override
  String get noServices => 'ابھی کوئی سروس دستیاب نہیں';

  @override
  String get loadError => 'لوڈ نہیں ہو سکا۔ انٹرنیٹ چیک کریں۔';

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get driverMode => 'میں ڈرائیور ہوں';

  @override
  String get adminMode => 'ایڈمن';

  @override
  String get liveNow => 'ابھی موجود';

  @override
  String updatedAgo(String minutes) {
    return '$minutes منٹ پہلے اپڈیٹ ہوا';
  }

  @override
  String get updatedJustNow => 'ابھی اپڈیٹ ہوا';

  @override
  String usuallyAt(String stop, String start, String end) {
    return 'عموماً $stop پر، $start سے $end';
  }

  @override
  String get unknownStop => 'نامعلوم اسٹاپ';

  @override
  String distanceKm(String km) {
    return '$km کلومیٹر';
  }

  @override
  String get chooseStop => 'اپنے قریب کا اسٹاپ چنیں';

  @override
  String get locationOff => 'آپ کی لوکیشن نہیں ملی۔ اس کے بجائے اسٹاپ چنیں۔';

  @override
  String nearStop(String stop) {
    return '$stop کے قریب';
  }

  @override
  String get nearYou => 'آپ کے قریب';

  @override
  String get change => 'تبدیل کریں';

  @override
  String get noDrivers => 'کوئی ڈرائیور نہیں ملا';

  @override
  String get clearFilters => 'فلٹر ہٹائیں';

  @override
  String savedList(String time) {
    return 'انٹرنیٹ نہیں۔ محفوظ فہرست: $time';
  }

  @override
  String get showMap => 'نقشہ';

  @override
  String get showList => 'فہرست';

  @override
  String seats(String count) {
    return '$count سیٹیں';
  }

  @override
  String capacity(String kg) {
    return '$kg کلو';
  }

  @override
  String capacityFrom(String kg) {
    return '$kg کلو یا زیادہ';
  }

  @override
  String get helmet => 'سواری کے لیے ہیلمٹ دستیاب';

  @override
  String get covered => 'بند باڈی';

  @override
  String get openBody => 'کھلی باڈی';

  @override
  String get helper => 'مددگار';

  @override
  String helpersCount(String count) {
    return '$count مددگار';
  }

  @override
  String helpersFrom(String count) {
    return '$count+ مددگار';
  }

  @override
  String get packing => 'پیکنگ';

  @override
  String get vehiclePickup => 'پک اپ';

  @override
  String get vehicleShehzore => 'شہزور';

  @override
  String get vehicleTruck => 'ٹرک';

  @override
  String get sizeLabel => 'سائز';

  @override
  String get areasLabel => 'علاقے';

  @override
  String get plate => 'نمبر پلیٹ';

  @override
  String get driverPhoto => 'ڈرائیور کی تصویر';

  @override
  String get vehiclePhoto => 'گاڑی کی تصویر';

  @override
  String get noRating => 'ابھی کوئی ریٹنگ نہیں';

  @override
  String get call => 'ڈرائیور کو کال کریں';

  @override
  String get report => 'شکایت کریں';

  @override
  String get demoCallTitle => 'صرف ڈیمو';

  @override
  String get demoCallBody => 'اصل ایپ میں یہاں فون ڈائلر کھلے گا۔';

  @override
  String get cannotDial => 'ڈائلر نہیں کھلا۔ اس نمبر پر کال کریں:';

  @override
  String get ok => 'ٹھیک ہے';

  @override
  String get cancel => 'منسوخ';

  @override
  String get yes => 'جی ہاں';

  @override
  String get no => 'نہیں';

  @override
  String get gotRide => 'کیا آپ کو سواری ملی؟';

  @override
  String get gotJob => 'کیا کام ہو گیا؟';

  @override
  String aboutDriver(String name) {
    return '$name کو آپ کی کال';
  }

  @override
  String get rateDriver => 'ڈرائیور کو ریٹنگ دیں (اختیاری)';

  @override
  String starLabel(String count) {
    return '5 میں سے $count';
  }

  @override
  String get comment => 'تبصرہ (اختیاری)';

  @override
  String get yourPhone => 'آپ کا فون نمبر';

  @override
  String get phoneWhy =>
      'یہ صرف ایڈمن دیکھتا ہے، تاکہ ضرورت پڑنے پر آپ سے رابطہ ہو سکے۔';

  @override
  String get send => 'بھیجیں';

  @override
  String get done => 'مکمل';

  @override
  String get whatHappened => 'کیا ہوا؟';

  @override
  String get reportSent => 'شکریہ۔ ایڈمن اسے دیکھے گا۔';

  @override
  String get required => 'ضروری ہے';

  @override
  String get invalidPhone => 'موبائل نمبر اس طرح لکھیں ⁦0300 1234567⁩';

  @override
  String get invalidPin => 'پن کم از کم 6 ہندسوں کا ہو';

  @override
  String get invalidNumber => 'نمبر لکھیں';

  @override
  String get saveError => 'محفوظ نہیں ہوا۔ دوبارہ کوشش کریں۔';

  @override
  String get available => 'دستیاب';

  @override
  String get busy => 'مصروف';

  @override
  String get visibleNow => 'گاہک آپ کو ابھی دیکھ سکتے ہیں';

  @override
  String get notLive => 'گاہکوں کو صرف آپ کا اسٹاپ نظر آتا ہے';

  @override
  String get notVisible => 'آپ گاہکوں کو نظر نہیں آ رہے۔ انٹرنیٹ چیک کریں۔';

  @override
  String get myListing => 'میری معلومات';

  @override
  String get askAdmin => 'تبدیلی کے لیے ایڈمن سے کہیں۔';

  @override
  String get demoLocation => 'ڈیمو: آپ کا اسٹاپ ہی آپ کی لوکیشن ہے۔';

  @override
  String get tabDrivers => 'ڈرائیور';

  @override
  String get tabStops => 'اسٹاپ';

  @override
  String get tabServices => 'سروسز';

  @override
  String get tabComplaints => 'شکایات';

  @override
  String get addDriver => 'نیا ڈرائیور';

  @override
  String get editDriver => 'ڈرائیور میں تبدیلی';

  @override
  String get addStop => 'نیا اسٹاپ';

  @override
  String get editStop => 'اسٹاپ میں تبدیلی';

  @override
  String get statusLabel => 'حیثیت';

  @override
  String get statusPending => 'زیر غور';

  @override
  String get statusApproved => 'منظور شدہ';

  @override
  String get statusHidden => 'پوشیدہ';

  @override
  String get nameLabel => 'نام';

  @override
  String get phoneLabel => 'فون';

  @override
  String get stopLabel => 'عام اسٹاپ';

  @override
  String get startTime => 'شروع';

  @override
  String get endTime => 'ختم';

  @override
  String get servicesOffered => 'سروسز';

  @override
  String get seatsLabel => 'سیٹوں کی تعداد';

  @override
  String get capacityLabel => 'گنجائش (کلو)';

  @override
  String get helpersLabel => 'مددگاروں کی تعداد';

  @override
  String get vehicleType => 'گاڑی کی قسم';

  @override
  String get consentDate => 'رضامندی پر دستخط کی تاریخ';

  @override
  String get notSigned => 'ابھی دستخط نہیں ہوئے';

  @override
  String get consentRequired => 'منظوری سے پہلے رضامندی کی تاریخ لکھیں';

  @override
  String get chooseService => 'کم از کم ایک سروس چنیں';

  @override
  String get takePhoto => 'تصویر لیں';

  @override
  String get cameraError => 'کیمرا نہیں کھل سکا';

  @override
  String get setPin => 'لاگ ان پن مقرر کریں';

  @override
  String get pinLabel => 'نیا پن';

  @override
  String get pinSaved => 'پن محفوظ ہو گیا';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get nameUrdu => 'اردو میں نام';

  @override
  String get nameEnglish => 'انگریزی میں نام';

  @override
  String get latitude => 'عرض بلد';

  @override
  String get longitude => 'طول بلد';

  @override
  String get useMyLocation => 'میری لوکیشن استعمال کریں';

  @override
  String get noComplaints => 'کوئی شکایت نہیں';

  @override
  String get markResolved => 'حل شدہ قرار دیں';

  @override
  String get resolved => 'حل ہو گئی';

  @override
  String get locationFailed => 'آپ کی لوکیشن نہیں ملی۔ دیکھیں کہ لوکیشن آن ہے۔';

  @override
  String get notApproved =>
      'آپ کی معلومات ابھی منظور نہیں ہوئیں، اس لیے گاہک آپ کو نہیں دیکھ سکتے۔';

  @override
  String get hello => 'السلام علیکم!';

  @override
  String get cityName => 'اٹک';

  @override
  String get languageSwitch => 'اردو / EN';

  @override
  String get badgeRide => 'فوری سواری';

  @override
  String get badgeBike => 'ایک سواری';

  @override
  String get badgeCargo => 'سامان کی ترسیل';

  @override
  String get badgeMoving => 'گھر کی منتقلی';

  @override
  String get badgeCar => 'پرائیویٹ سواری';

  @override
  String get badgeBolan => 'فیملی اور سامان';

  @override
  String get aboutRide => 'شہر میں تیز اور سستی سواری';

  @override
  String get aboutBike => 'ایک مسافر کے لیے تیز سواری';

  @override
  String get aboutCargo => 'سامان اور بھاری چیزیں لے جائیں';

  @override
  String get aboutMoving => 'پورے گھر یا فلیٹ کا سامان منتقل کریں';

  @override
  String get aboutCar => 'آرام دہ پرائیویٹ سواری';

  @override
  String get aboutBolan => 'فیملی اور سامان کے لیے کھلی گاڑی';

  @override
  String get driverPitch => 'گاہکوں کو بتائیں کہ آپ دستیاب ہیں';

  @override
  String get adminAccess => 'ایڈمن پینل';

  @override
  String get navHome => 'ہوم';

  @override
  String get navCalls => 'میری کالز';

  @override
  String get navProfile => 'پروفائل';

  @override
  String get noCalls => 'جن ڈرائیوروں کو آپ کال کریں گے وہ یہاں نظر آئیں گے';

  @override
  String get noLongerListed => 'اب فہرست میں نہیں';

  @override
  String get language => 'زبان';

  @override
  String detailsTitle(String service) {
    return '$service کی تفصیل';
  }

  @override
  String vehicleNo(String plate) {
    return 'گاڑی نمبر: $plate';
  }

  @override
  String ratingCount(String count) {
    return '($count ریٹنگز)';
  }

  @override
  String distanceAway(String km) {
    return '$km کلومیٹر دور';
  }

  @override
  String get availableNow => 'ابھی دستیاب';

  @override
  String get offline => 'آف لائن';

  @override
  String get fareNote => 'کرایہ فون پر ڈرائیور سے طے کریں';
}
