import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Esan Ride'**
  String get appName;

  /// No description provided for @otherLanguage.
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get otherLanguage;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you need today?'**
  String get homeTitle;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find a driver in Attock and call directly'**
  String get homeSubtitle;

  /// No description provided for @noServices.
  ///
  /// In en, this message translates to:
  /// **'No services are available right now'**
  String get noServices;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load. Check your internet.'**
  String get loadError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @driverMode.
  ///
  /// In en, this message translates to:
  /// **'I am a driver'**
  String get driverMode;

  /// No description provided for @adminMode.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminMode;

  /// No description provided for @liveNow.
  ///
  /// In en, this message translates to:
  /// **'Live now'**
  String get liveNow;

  /// No description provided for @updatedAgo.
  ///
  /// In en, this message translates to:
  /// **'updated {minutes} min ago'**
  String updatedAgo(String minutes);

  /// No description provided for @updatedJustNow.
  ///
  /// In en, this message translates to:
  /// **'updated just now'**
  String get updatedJustNow;

  /// No description provided for @usuallyAt.
  ///
  /// In en, this message translates to:
  /// **'Usually at {stop}, {start} to {end}'**
  String usuallyAt(String stop, String start, String end);

  /// No description provided for @unknownStop.
  ///
  /// In en, this message translates to:
  /// **'unknown stop'**
  String get unknownStop;

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKm(String km);

  /// No description provided for @chooseStop.
  ///
  /// In en, this message translates to:
  /// **'Choose a stop near you'**
  String get chooseStop;

  /// No description provided for @locationOff.
  ///
  /// In en, this message translates to:
  /// **'We could not find your location. Choose a stop instead.'**
  String get locationOff;

  /// No description provided for @nearStop.
  ///
  /// In en, this message translates to:
  /// **'Near {stop}'**
  String nearStop(String stop);

  /// No description provided for @nearYou.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get nearYou;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @noDrivers.
  ///
  /// In en, this message translates to:
  /// **'No drivers found'**
  String get noDrivers;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @savedList.
  ///
  /// In en, this message translates to:
  /// **'No internet. Saved list from {time}'**
  String savedList(String time);

  /// No description provided for @showMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get showMap;

  /// No description provided for @showList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get showList;

  /// No description provided for @seats.
  ///
  /// In en, this message translates to:
  /// **'{count} seats'**
  String seats(String count);

  /// No description provided for @capacity.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg'**
  String capacity(String kg);

  /// No description provided for @capacityFrom.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg or more'**
  String capacityFrom(String kg);

  /// No description provided for @helmet.
  ///
  /// In en, this message translates to:
  /// **'Passenger helmet available'**
  String get helmet;

  /// No description provided for @covered.
  ///
  /// In en, this message translates to:
  /// **'Covered'**
  String get covered;

  /// No description provided for @openBody.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openBody;

  /// No description provided for @helper.
  ///
  /// In en, this message translates to:
  /// **'Helper'**
  String get helper;

  /// No description provided for @helpersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} helpers'**
  String helpersCount(String count);

  /// No description provided for @helpersFrom.
  ///
  /// In en, this message translates to:
  /// **'{count}+ helpers'**
  String helpersFrom(String count);

  /// No description provided for @packing.
  ///
  /// In en, this message translates to:
  /// **'Packing'**
  String get packing;

  /// No description provided for @vehiclePickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get vehiclePickup;

  /// No description provided for @vehicleShehzore.
  ///
  /// In en, this message translates to:
  /// **'Shehzore'**
  String get vehicleShehzore;

  /// No description provided for @vehicleTruck.
  ///
  /// In en, this message translates to:
  /// **'Truck'**
  String get vehicleTruck;

  /// No description provided for @sizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get sizeLabel;

  /// No description provided for @areasLabel.
  ///
  /// In en, this message translates to:
  /// **'Areas covered'**
  String get areasLabel;

  /// No description provided for @plate.
  ///
  /// In en, this message translates to:
  /// **'Number plate'**
  String get plate;

  /// No description provided for @driverPhoto.
  ///
  /// In en, this message translates to:
  /// **'Driver photo'**
  String get driverPhoto;

  /// No description provided for @vehiclePhoto.
  ///
  /// In en, this message translates to:
  /// **'Vehicle photo'**
  String get vehiclePhoto;

  /// No description provided for @noRating.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get noRating;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call driver'**
  String get call;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get report;

  /// No description provided for @demoCallTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo only'**
  String get demoCallTitle;

  /// No description provided for @demoCallBody.
  ///
  /// In en, this message translates to:
  /// **'In the real app, the phone dialer opens here.'**
  String get demoCallBody;

  /// No description provided for @cannotDial.
  ///
  /// In en, this message translates to:
  /// **'Could not open the dialer. Call this number:'**
  String get cannotDial;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @gotRide.
  ///
  /// In en, this message translates to:
  /// **'Did you get the ride?'**
  String get gotRide;

  /// No description provided for @gotJob.
  ///
  /// In en, this message translates to:
  /// **'Did the job get done?'**
  String get gotJob;

  /// No description provided for @aboutDriver.
  ///
  /// In en, this message translates to:
  /// **'Your call to {name}'**
  String aboutDriver(String name);

  /// No description provided for @rateDriver.
  ///
  /// In en, this message translates to:
  /// **'Rate the driver (optional)'**
  String get rateDriver;

  /// No description provided for @starLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} out of 5'**
  String starLabel(String count);

  /// No description provided for @comment.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get comment;

  /// No description provided for @yourPhone.
  ///
  /// In en, this message translates to:
  /// **'Your phone number'**
  String get yourPhone;

  /// No description provided for @phoneWhy.
  ///
  /// In en, this message translates to:
  /// **'Only the admin sees it, in case we need to check with you.'**
  String get phoneWhy;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @whatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get whatHappened;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Thank you. The admin will check it.'**
  String get reportSent;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a mobile number like 0300 1234567'**
  String get invalidPhone;

  /// No description provided for @invalidPin.
  ///
  /// In en, this message translates to:
  /// **'PIN must be at least 6 digits'**
  String get invalidPin;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get invalidNumber;

  /// No description provided for @saveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Try again.'**
  String get saveError;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @busy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get busy;

  /// No description provided for @visibleNow.
  ///
  /// In en, this message translates to:
  /// **'Customers can see you live'**
  String get visibleNow;

  /// No description provided for @notLive.
  ///
  /// In en, this message translates to:
  /// **'Customers see only your usual stop'**
  String get notLive;

  /// No description provided for @notVisible.
  ///
  /// In en, this message translates to:
  /// **'Not visible to customers. Check your internet.'**
  String get notVisible;

  /// No description provided for @myListing.
  ///
  /// In en, this message translates to:
  /// **'My listing'**
  String get myListing;

  /// No description provided for @askAdmin.
  ///
  /// In en, this message translates to:
  /// **'To change anything, ask the admin.'**
  String get askAdmin;

  /// No description provided for @demoLocation.
  ///
  /// In en, this message translates to:
  /// **'Demo: your stop is used as your location.'**
  String get demoLocation;

  /// No description provided for @tabDrivers.
  ///
  /// In en, this message translates to:
  /// **'Drivers'**
  String get tabDrivers;

  /// No description provided for @tabStops.
  ///
  /// In en, this message translates to:
  /// **'Stops'**
  String get tabStops;

  /// No description provided for @tabServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get tabServices;

  /// No description provided for @tabComplaints.
  ///
  /// In en, this message translates to:
  /// **'Complaints'**
  String get tabComplaints;

  /// No description provided for @addDriver.
  ///
  /// In en, this message translates to:
  /// **'Add driver'**
  String get addDriver;

  /// No description provided for @editDriver.
  ///
  /// In en, this message translates to:
  /// **'Edit driver'**
  String get editDriver;

  /// No description provided for @addStop.
  ///
  /// In en, this message translates to:
  /// **'Add stop'**
  String get addStop;

  /// No description provided for @editStop.
  ///
  /// In en, this message translates to:
  /// **'Edit stop'**
  String get editStop;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApproved;

  /// No description provided for @statusHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get statusHidden;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// No description provided for @stopLabel.
  ///
  /// In en, this message translates to:
  /// **'Usual stop'**
  String get stopLabel;

  /// No description provided for @startTime.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get endTime;

  /// No description provided for @servicesOffered.
  ///
  /// In en, this message translates to:
  /// **'Services offered'**
  String get servicesOffered;

  /// No description provided for @seatsLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of seats'**
  String get seatsLabel;

  /// No description provided for @capacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Capacity (kg)'**
  String get capacityLabel;

  /// No description provided for @helpersLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of helpers'**
  String get helpersLabel;

  /// No description provided for @vehicleType.
  ///
  /// In en, this message translates to:
  /// **'Vehicle type'**
  String get vehicleType;

  /// No description provided for @consentDate.
  ///
  /// In en, this message translates to:
  /// **'Signed consent date'**
  String get consentDate;

  /// No description provided for @notSigned.
  ///
  /// In en, this message translates to:
  /// **'Not signed yet'**
  String get notSigned;

  /// No description provided for @consentRequired.
  ///
  /// In en, this message translates to:
  /// **'Add the signed consent date before approving'**
  String get consentRequired;

  /// No description provided for @chooseService.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one service'**
  String get chooseService;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @cameraError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera'**
  String get cameraError;

  /// No description provided for @setPin.
  ///
  /// In en, this message translates to:
  /// **'Set login PIN'**
  String get setPin;

  /// No description provided for @pinLabel.
  ///
  /// In en, this message translates to:
  /// **'New PIN'**
  String get pinLabel;

  /// No description provided for @pinSaved.
  ///
  /// In en, this message translates to:
  /// **'PIN saved'**
  String get pinSaved;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @nameUrdu.
  ///
  /// In en, this message translates to:
  /// **'Name in Urdu'**
  String get nameUrdu;

  /// No description provided for @nameEnglish.
  ///
  /// In en, this message translates to:
  /// **'Name in English'**
  String get nameEnglish;

  /// No description provided for @latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitude;

  /// No description provided for @longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @noComplaints.
  ///
  /// In en, this message translates to:
  /// **'No complaints'**
  String get noComplaints;

  /// No description provided for @markResolved.
  ///
  /// In en, this message translates to:
  /// **'Mark resolved'**
  String get markResolved;

  /// No description provided for @resolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get resolved;

  /// No description provided for @locationFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not find your location. Check that location is on.'**
  String get locationFailed;

  /// No description provided for @notApproved.
  ///
  /// In en, this message translates to:
  /// **'Your listing is not approved yet, so customers cannot see you.'**
  String get notApproved;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello!'**
  String get hello;

  /// No description provided for @cityName.
  ///
  /// In en, this message translates to:
  /// **'Attock'**
  String get cityName;

  /// No description provided for @languageSwitch.
  ///
  /// In en, this message translates to:
  /// **'اردو / EN'**
  String get languageSwitch;

  /// No description provided for @badgeRide.
  ///
  /// In en, this message translates to:
  /// **'Quick ride'**
  String get badgeRide;

  /// No description provided for @badgeBike.
  ///
  /// In en, this message translates to:
  /// **'Solo ride'**
  String get badgeBike;

  /// No description provided for @badgeCargo.
  ///
  /// In en, this message translates to:
  /// **'Cargo & delivery'**
  String get badgeCargo;

  /// No description provided for @badgeMoving.
  ///
  /// In en, this message translates to:
  /// **'House moving'**
  String get badgeMoving;

  /// No description provided for @badgeCar.
  ///
  /// In en, this message translates to:
  /// **'Private ride'**
  String get badgeCar;

  /// No description provided for @badgeBolan.
  ///
  /// In en, this message translates to:
  /// **'Family & cargo'**
  String get badgeBolan;

  /// No description provided for @aboutRide.
  ///
  /// In en, this message translates to:
  /// **'Fast, affordable local rides'**
  String get aboutRide;

  /// No description provided for @aboutBike.
  ///
  /// In en, this message translates to:
  /// **'Quick rides for one passenger'**
  String get aboutBike;

  /// No description provided for @aboutCargo.
  ///
  /// In en, this message translates to:
  /// **'Carry goods and heavy items'**
  String get aboutCargo;

  /// No description provided for @aboutMoving.
  ///
  /// In en, this message translates to:
  /// **'Move a whole house or apartment'**
  String get aboutMoving;

  /// No description provided for @aboutCar.
  ///
  /// In en, this message translates to:
  /// **'Comfortable private rides'**
  String get aboutCar;

  /// No description provided for @aboutBolan.
  ///
  /// In en, this message translates to:
  /// **'Spacious family & cargo van'**
  String get aboutBolan;

  /// No description provided for @driverPitch.
  ///
  /// In en, this message translates to:
  /// **'Let customers see you are available'**
  String get driverPitch;

  /// No description provided for @adminAccess.
  ///
  /// In en, this message translates to:
  /// **'Admin access'**
  String get adminAccess;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCalls.
  ///
  /// In en, this message translates to:
  /// **'My calls'**
  String get navCalls;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @noCalls.
  ///
  /// In en, this message translates to:
  /// **'Drivers you call will appear here'**
  String get noCalls;

  /// No description provided for @noLongerListed.
  ///
  /// In en, this message translates to:
  /// **'No longer listed'**
  String get noLongerListed;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @detailsTitle.
  ///
  /// In en, this message translates to:
  /// **'{service} details'**
  String detailsTitle(String service);

  /// No description provided for @vehicleNo.
  ///
  /// In en, this message translates to:
  /// **'Vehicle no: {plate}'**
  String vehicleNo(String plate);

  /// No description provided for @ratingCount.
  ///
  /// In en, this message translates to:
  /// **'({count} ratings)'**
  String ratingCount(String count);

  /// No description provided for @distanceAway.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String distanceAway(String km);

  /// No description provided for @availableNow.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get availableNow;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @fareNote.
  ///
  /// In en, this message translates to:
  /// **'Agree the fare with the driver by phone'**
  String get fareNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
