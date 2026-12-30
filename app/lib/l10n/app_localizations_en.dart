// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Esan Ride';

  @override
  String get otherLanguage => 'اردو';

  @override
  String get homeTitle => 'What do you need today?';

  @override
  String get homeSubtitle => 'Find a driver in Attock and call directly';

  @override
  String get noServices => 'No services are available right now';

  @override
  String get loadError => 'Could not load. Check your internet.';

  @override
  String get retry => 'Try again';

  @override
  String get driverMode => 'I am a driver';

  @override
  String get adminMode => 'Admin';

  @override
  String get liveNow => 'Live now';

  @override
  String updatedAgo(String minutes) {
    return 'updated $minutes min ago';
  }

  @override
  String get updatedJustNow => 'updated just now';

  @override
  String usuallyAt(String stop, String start, String end) {
    return 'Usually at $stop, $start to $end';
  }

  @override
  String get unknownStop => 'unknown stop';

  @override
  String distanceKm(String km) {
    return '$km km';
  }

  @override
  String get chooseStop => 'Choose a stop near you';

  @override
  String get locationOff =>
      'We could not find your location. Choose a stop instead.';

  @override
  String nearStop(String stop) {
    return 'Near $stop';
  }

  @override
  String get nearYou => 'Near you';

  @override
  String get change => 'Change';

  @override
  String get noDrivers => 'No drivers found';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String savedList(String time) {
    return 'No internet. Saved list from $time';
  }

  @override
  String get showMap => 'Map';

  @override
  String get showList => 'List';

  @override
  String seats(String count) {
    return '$count seats';
  }

  @override
  String capacity(String kg) {
    return '$kg kg';
  }

  @override
  String capacityFrom(String kg) {
    return '$kg kg or more';
  }

  @override
  String get helmet => 'Passenger helmet available';

  @override
  String get covered => 'Covered';

  @override
  String get openBody => 'Open';

  @override
  String get helper => 'Helper';

  @override
  String helpersCount(String count) {
    return '$count helpers';
  }

  @override
  String helpersFrom(String count) {
    return '$count+ helpers';
  }

  @override
  String get packing => 'Packing';

  @override
  String get vehiclePickup => 'Pickup';

  @override
  String get vehicleShehzore => 'Shehzore';

  @override
  String get vehicleTruck => 'Truck';

  @override
  String get sizeLabel => 'Size';

  @override
  String get areasLabel => 'Areas covered';

  @override
  String get plate => 'Number plate';

  @override
  String get driverPhoto => 'Driver photo';

  @override
  String get vehiclePhoto => 'Vehicle photo';

  @override
  String get noRating => 'No ratings yet';

  @override
  String get call => 'Call driver';

  @override
  String get report => 'Report a problem';

  @override
  String get demoCallTitle => 'Demo only';

  @override
  String get demoCallBody => 'In the real app, the phone dialer opens here.';

  @override
  String get cannotDial => 'Could not open the dialer. Call this number:';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get gotRide => 'Did you get the ride?';

  @override
  String get gotJob => 'Did the job get done?';

  @override
  String aboutDriver(String name) {
    return 'Your call to $name';
  }

  @override
  String get rateDriver => 'Rate the driver (optional)';

  @override
  String starLabel(String count) {
    return '$count out of 5';
  }

  @override
  String get comment => 'Comment (optional)';

  @override
  String get yourPhone => 'Your phone number';

  @override
  String get phoneWhy =>
      'Only the admin sees it, in case we need to check with you.';

  @override
  String get send => 'Send';

  @override
  String get done => 'Done';

  @override
  String get whatHappened => 'What happened?';

  @override
  String get reportSent => 'Thank you. The admin will check it.';

  @override
  String get required => 'Required';

  @override
  String get invalidPhone => 'Enter a mobile number like 0300 1234567';

  @override
  String get invalidPin => 'PIN must be at least 6 digits';

  @override
  String get invalidNumber => 'Enter a number';

  @override
  String get saveError => 'Could not save. Try again.';

  @override
  String get available => 'Available';

  @override
  String get busy => 'Busy';

  @override
  String get visibleNow => 'Customers can see you live';

  @override
  String get notLive => 'Customers see only your usual stop';

  @override
  String get notVisible => 'Not visible to customers. Check your internet.';

  @override
  String get myListing => 'My listing';

  @override
  String get askAdmin => 'To change anything, ask the admin.';

  @override
  String get demoLocation => 'Demo: your stop is used as your location.';

  @override
  String get tabDrivers => 'Drivers';

  @override
  String get tabStops => 'Stops';

  @override
  String get tabServices => 'Services';

  @override
  String get tabComplaints => 'Complaints';

  @override
  String get addDriver => 'Add driver';

  @override
  String get editDriver => 'Edit driver';

  @override
  String get addStop => 'Add stop';

  @override
  String get editStop => 'Edit stop';

  @override
  String get statusLabel => 'Status';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusHidden => 'Hidden';

  @override
  String get nameLabel => 'Name';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get stopLabel => 'Usual stop';

  @override
  String get startTime => 'Starts';

  @override
  String get endTime => 'Ends';

  @override
  String get servicesOffered => 'Services offered';

  @override
  String get seatsLabel => 'Number of seats';

  @override
  String get capacityLabel => 'Capacity (kg)';

  @override
  String get helpersLabel => 'Number of helpers';

  @override
  String get vehicleType => 'Vehicle type';

  @override
  String get consentDate => 'Signed consent date';

  @override
  String get notSigned => 'Not signed yet';

  @override
  String get consentRequired => 'Add the signed consent date before approving';

  @override
  String get chooseService => 'Choose at least one service';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get cameraError => 'Could not open the camera';

  @override
  String get setPin => 'Set login PIN';

  @override
  String get pinLabel => 'New PIN';

  @override
  String get pinSaved => 'PIN saved';

  @override
  String get save => 'Save';

  @override
  String get nameUrdu => 'Name in Urdu';

  @override
  String get nameEnglish => 'Name in English';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get noComplaints => 'No complaints';

  @override
  String get markResolved => 'Mark resolved';

  @override
  String get resolved => 'Resolved';

  @override
  String get locationFailed =>
      'Could not find your location. Check that location is on.';

  @override
  String get notApproved =>
      'Your listing is not approved yet, so customers cannot see you.';

  @override
  String get hello => 'Hello!';

  @override
  String get cityName => 'Attock';

  @override
  String get languageSwitch => 'اردو / EN';

  @override
  String get badgeRide => 'Quick ride';

  @override
  String get badgeBike => 'Solo ride';

  @override
  String get badgeCargo => 'Cargo & delivery';

  @override
  String get badgeMoving => 'House moving';

  @override
  String get badgeCar => 'Private ride';

  @override
  String get badgeBolan => 'Family & cargo';

  @override
  String get aboutRide => 'Fast, affordable local rides';

  @override
  String get aboutBike => 'Quick rides for one passenger';

  @override
  String get aboutCargo => 'Carry goods and heavy items';

  @override
  String get aboutMoving => 'Move a whole house or apartment';

  @override
  String get aboutCar => 'Comfortable private rides';

  @override
  String get aboutBolan => 'Spacious family & cargo van';

  @override
  String get driverPitch => 'Let customers see you are available';

  @override
  String get adminAccess => 'Admin access';

  @override
  String get navHome => 'Home';

  @override
  String get navCalls => 'My calls';

  @override
  String get navProfile => 'Profile';

  @override
  String get noCalls => 'Drivers you call will appear here';

  @override
  String get noLongerListed => 'No longer listed';

  @override
  String get language => 'Language';

  @override
  String detailsTitle(String service) {
    return '$service details';
  }

  @override
  String vehicleNo(String plate) {
    return 'Vehicle no: $plate';
  }

  @override
  String ratingCount(String count) {
    return '($count ratings)';
  }

  @override
  String distanceAway(String km) {
    return '$km km away';
  }

  @override
  String get availableNow => 'Available now';

  @override
  String get offline => 'Offline';

  @override
  String get fareNote => 'Agree the fare with the driver by phone';
}
