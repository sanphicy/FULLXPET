// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class SEn extends S {
  SEn([String locale = 'en']) : super(locale);

  @override
  String get login => 'Log In';

  @override
  String get register => 'Sign Up';

  @override
  String get createAccount => 'Create Account';

  @override
  String get forgotPassword => 'Forgot Password';

  @override
  String get phoneLogin => 'Phone';

  @override
  String get emailLogin => 'Email';

  @override
  String get emailHint => 'Enter account / email / phone';

  @override
  String get passwordHint => 'Enter password';

  @override
  String get newPasswordHint => 'Set new password';

  @override
  String get confirmPasswordHint => 'Confirm password';

  @override
  String get enterCode => 'Enter code';

  @override
  String get sendCode => 'Get Code';

  @override
  String get emptyAccountOrPassword => 'Please fill in all fields';

  @override
  String get invalidAccountFormat => 'Invalid account format';

  @override
  String get passwordMismatch => 'Passwords do not match';

  @override
  String get resetPasswordSuccess =>
      'Password reset successfully, please log in';

  @override
  String get hasAccountGoLogin => 'Already have an account? Log In';

  @override
  String get rememberPasswordGoLogin => 'Remember password? Log In';

  @override
  String get tokenParseError => 'Failed to parse login token, please try again';

  @override
  String get selectCountry => 'Select Country/Region';

  @override
  String get accountPasswordNotEmpty => 'Account and password cannot be empty';

  @override
  String get accountNotEmpty => 'Account cannot be empty';

  @override
  String get agreePrefix => 'I have read and agree to ';

  @override
  String get userAgreement => 'User Agreement';

  @override
  String get andText => ' and ';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get privacySheetTitle => 'Service Agreement & Privacy Policy';

  @override
  String get privacyWelcome =>
      'Welcome to FULLX PET!\n\nPlease read and agree before using our services';

  @override
  String get privacySuffix =>
      '. We strictly protect your personal information.';

  @override
  String get userAgreementTitle => 'User Agreement';

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String get disagree => 'Disagree';

  @override
  String get agreeAndContinue => 'Agree & Continue';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get done => 'Done';

  @override
  String get nextStep => 'Next Step';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Retry';

  @override
  String get reload => 'Reload';

  @override
  String get copy => 'Copy';

  @override
  String get copySuccess => 'Copied';

  @override
  String get clear => 'Clear';

  @override
  String get stop => 'Stop';

  @override
  String get preview => 'Preview';

  @override
  String get loadMore => 'Load more';

  @override
  String get loading => 'Loading...';

  @override
  String get notSet => 'Not set';

  @override
  String get unknown => 'Unknown';

  @override
  String get all => 'All';

  @override
  String get optional => 'Optional';

  @override
  String get iUnderstand => 'Got it';

  @override
  String get chooseFromGallery => 'Choose from Gallery';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get operationSuccess => 'Success';

  @override
  String get operationFailed => 'Operation failed';

  @override
  String get savingPleaseWait => 'Saving, please wait';

  @override
  String get webViewDefaultTitle => 'Web Page';

  @override
  String get webViewLoadFailed =>
      'Page failed to load. Please check your network';

  @override
  String get imageLoadFailed => 'Image failed to load';

  @override
  String get imageUploadFailed => 'Image upload failed, please try again later';

  @override
  String get homeInfoFailed => 'Valid home info not found';

  @override
  String get serverFormatError =>
      'Unexpected server response, please try again later';

  @override
  String get networkError => 'Network Error';

  @override
  String get networkTimeout => 'Network timeout, please try again later';

  @override
  String get sessionExpired => 'Session expired, please log in again';

  @override
  String get noPermission => 'No permission to access';

  @override
  String serverError(Object code) {
    return 'Server error ($code)';
  }

  @override
  String get networkUnavailable =>
      'Network unavailable. Please check network settings';

  @override
  String get requestCancelled => 'Request cancelled';

  @override
  String get networkRequestFailed =>
      'Network request failed, please try again later';

  @override
  String get dataParseError => 'Data parse error';

  @override
  String get unknownError => 'Unknown error';

  @override
  String get requestFailed => 'Request failed';

  @override
  String get timesUnit => 'times';

  @override
  String get secondsUnit => 's';

  @override
  String get minutesUnit => 'mins';

  @override
  String get minuteUnit => 'min';

  @override
  String get gramUnit => 'g';

  @override
  String get kgUnit => 'kg';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get tabDevice => 'Devices';

  @override
  String get tabUsage => 'Statistics';

  @override
  String get tabUser => 'User';

  @override
  String get wifiConfigTitle => 'Configure Device Network';

  @override
  String get selectWifiTitle => 'Select Device Wi-Fi';

  @override
  String get wifiConfigDesc => 'Select a Wi-Fi network and enter the password.';

  @override
  String get wifiPasswordHint => 'Enter Wi-Fi password';

  @override
  String get searchingLabel => 'Searching for devices';

  @override
  String get startConfig => 'Start Configuration';

  @override
  String get configProgress => 'Configuring...';

  @override
  String get configStep1 => 'Sending network info to device';

  @override
  String get configStep2 => 'Device connecting to router';

  @override
  String get configStep3 => 'Registering device to cloud';

  @override
  String get configSuccess => 'Device added successfully!';

  @override
  String get autoSearching => 'Auto searching for available devices...';

  @override
  String get noDeviceFoundDesc => 'No device connected. Tap below to connect.';

  @override
  String get searchingAvailable => 'Searching for available devices';

  @override
  String get basicNetworkConfig => 'Basic & Network';

  @override
  String get wifiInfo => 'Wi-Fi Information';

  @override
  String get wifiInfoTitle => 'Wi-Fi Info';

  @override
  String get networkGood => 'Device network connection is good';

  @override
  String get networkUnstable => 'Device network is unstable or weak';

  @override
  String get wlanName => 'Wi-Fi Name (SSID)';

  @override
  String get wlanStrength => 'Signal Strength (RSSI)';

  @override
  String get ipAddress => 'IP Address';

  @override
  String get macAddress => 'MAC Address';

  @override
  String get resetWifi => 'Reset Wi-Fi';

  @override
  String get resetWifiSuccess =>
      'Reset Wi-Fi command sent, device entering pairing mode';

  @override
  String get resetWifiFailed => 'Failed to send reset network command';

  @override
  String get networkParamsReset => 'Network & Reset';

  @override
  String get wifiName => 'Wi-Fi Name';

  @override
  String get signalStrength => 'Signal Strength';

  @override
  String get networkChannel => 'Channel';

  @override
  String get hardwareAddress => 'Hardware Address';

  @override
  String get resetDeviceNetwork => 'Reset Device Network';

  @override
  String get resetNetworkConfirm =>
      'Resetting will disconnect current Wi-Fi and enter pairing mode. Continue?';

  @override
  String get confirmReset => 'Confirm Reset';

  @override
  String get bleDisconnected =>
      'Bluetooth disconnected. Ensure the device is powered on and nearby';

  @override
  String get bleTurnedOff => 'Bluetooth is off. Please enable it and try again';

  @override
  String get reconnectFailed =>
      'Reconnect failed. Make sure the device is on and near your phone';

  @override
  String get bluetoothPermissionDenied => 'Bluetooth permission not granted';

  @override
  String get enableBluetooth => 'Please make sure Bluetooth is enabled';

  @override
  String get scanFailed => 'Scan failed';

  @override
  String get wifiOrPasswordEmpty => 'Wi-Fi name or password cannot be empty';

  @override
  String get cloudConfigFailed => 'Failed to get cloud configuration';

  @override
  String get bindTimeout => 'Device binding timed out or failed, please retry';

  @override
  String get bindNoProductId =>
      'No valid product ID matched; cannot bind device';

  @override
  String get bindFailed => 'Failed to bind device, please retry';

  @override
  String get wifiPasswordError => 'Incorrect Wi-Fi password, please re-enter';

  @override
  String get networkInterrupted => 'Network connection interrupted';

  @override
  String get provisionErrorOrTimeout => 'Provisioning error or timeout';

  @override
  String get deviceHelpStep1 => 'Make sure the device is powered on';

  @override
  String get deviceHelpStep2 =>
      'Follow the manual to put the device into pairing mode';

  @override
  String get deviceHelpStep3 =>
      'Enable Bluetooth and keep the phone within 1 m of the device';

  @override
  String get wifiApNotFound =>
      'Wi-Fi network not found. Check the name or ensure the router is on';

  @override
  String get wifiWeakSignal =>
      'Wi-Fi signal is too weak. Move the device closer to the router';

  @override
  String get wifiConnectFailed =>
      'Failed to connect to the router. Check router network or DHCP settings';

  @override
  String get deviceNoResponse =>
      'Device not responding. Ensure it is powered on and in pairing mode';

  @override
  String get routerConnectTimeout =>
      'Timed out connecting to router. Check Wi-Fi signal and password';

  @override
  String get refreshWifi => 'Refresh';

  @override
  String get scanningNearbyWifi => 'Scanning...';

  @override
  String get bleDisconnectedHint =>
      'Disconnected. Tap below to reconnect automatically';

  @override
  String get cantFindDevice => 'Can\'t find the device?';

  @override
  String get rescan => 'Rescan';

  @override
  String discoveredNearbyDevices(Object count) {
    return 'Found $count nearby devices, tap to add';
  }

  @override
  String discoveredDevicesRescan(Object count) {
    return 'Found $count devices, tap above to rescan';
  }

  @override
  String get scanStoppedRescan => 'Scan stopped. Tap above to rescan';

  @override
  String get enableBluetoothPermission =>
      'Enable Bluetooth and grant permission, then retry';

  @override
  String get powerOnDeviceNearby =>
      'Power on the device and keep it near the phone';

  @override
  String get noNearbyDevice => 'No nearby devices found';

  @override
  String get redetect => 'Detect again';

  @override
  String get searchProvisionSettings => 'Search & Provisioning Settings';

  @override
  String get filterUnknownDevices => 'Filter unknown devices';

  @override
  String get filterUnknownSubtitle => 'Hide unnamed Bluetooth devices';

  @override
  String get autoFetchWifi => 'Auto-fetch nearby Wi-Fi';

  @override
  String get autoFetchWifiSubtitle =>
      'When off, the device won\'t be asked to scan; the phone\'s current Wi-Fi will be used';

  @override
  String get preciseFilter => 'Precise Filter';

  @override
  String get filterHint => 'Separate names with commas, e.g. FULLXPET, junvine';

  @override
  String get saveAndRescan => 'Save & Rescan';

  @override
  String get abortProvisionTitle => 'Abort provisioning?';

  @override
  String get abortProvisionContent =>
      'The device is being configured. Exiting now will interrupt provisioning.';

  @override
  String get continueProvision => 'Continue';

  @override
  String get confirmExit => 'Exit';

  @override
  String get backToReselect => 'Back to reselect';

  @override
  String get reconnectingDevice => 'Reconnecting device...';

  @override
  String get connectingDevice => 'Connecting device...';

  @override
  String get tapToReconnect => 'Tap to reconnect';

  @override
  String get reconfigure => 'Reconfigure';

  @override
  String get selectEnterWifiPassword =>
      'Select and enter your home Wi-Fi password';

  @override
  String get switchWifi => 'Switch';

  @override
  String get autoFilledPassword => 'Auto-filled last saved password';

  @override
  String get rememberWifiPassword => 'Remember this Wi-Fi password';

  @override
  String get enterWifiNamePassword => 'Please enter Wi-Fi name and password';

  @override
  String get keepPhoneNearDevice => 'Keep the phone near the device';

  @override
  String get addSuccess => 'Added successfully';

  @override
  String get enterDevice => 'Open Device';

  @override
  String provisionLogTitle(Object count) {
    return 'Provisioning Logs ($count)';
  }

  @override
  String get bleCharacteristicNotFound =>
      'Bluetooth communication channel not found, please pair again';

  @override
  String get blePayloadTooLarge =>
      'Configuration data is too long for Bluetooth protocol';

  @override
  String get logCopied => 'All logs copied';

  @override
  String get emptyLogs => 'No logs';

  @override
  String get selectNearbyWifi => 'Select Nearby Wi-Fi';

  @override
  String get myDevices => 'My Devices';

  @override
  String get addDevice => 'Add Device';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get rename => 'Rename';

  @override
  String get delete => 'Delete';

  @override
  String get renameDevice => 'Rename Device';

  @override
  String get deleteDevice => 'Delete Device';

  @override
  String deleteDeviceConfirm(Object name) {
    return 'Are you sure you want to remove device \"$name\"? You will lose control after unbinding.';
  }

  @override
  String get deleteSuccess => 'Device unlinked successfully';

  @override
  String get deleteFailed => 'Failed to delete, please try again';

  @override
  String get deleting => 'Deleting...';

  @override
  String get enterNewDeviceName => 'Enter new device name';

  @override
  String get nameUpdated => 'Device name updated';

  @override
  String get renameFailed => 'Rename failed';

  @override
  String get categoryAll => 'All';

  @override
  String get subProductAll => 'All Models';

  @override
  String get quickFilterTitle => 'Quick Filter';

  @override
  String get quickFilterSubtitle => 'Pick a category to jump to devices';

  @override
  String deviceUnit(Object count) {
    return '$count';
  }

  @override
  String get noDeviceBoundEmpty =>
      'No smart devices bound. Tap \"+\" in the top right to add';

  @override
  String get useGuide => 'User Guide';

  @override
  String get guideStep1 => '1. Ensure device is powered on and connected';

  @override
  String get guideStep2 => '2. Tap top-right + button to pair a new device';

  @override
  String get guideStep3 =>
      '3. Tap a device card and go to settings to rename or delete';

  @override
  String get guideStep4 => '4. Pull down to refresh device status';

  @override
  String get deviceUnsupportedTitle => 'Device Not Supported';

  @override
  String get deviceUnsupportedDesc =>
      'This device model is not supported yet. Please upgrade the app and try again.';

  @override
  String get deviceSetting => 'Device Settings';

  @override
  String get firmwareVersion => 'Firmware Version';

  @override
  String get serialNumber => 'Serial Number';

  @override
  String get timezoneSetting => 'Time Zone';

  @override
  String get timeZoneTitle => 'Device Time Zone';

  @override
  String get searchTimezoneHint => 'Search timezone (e.g. Asia/Shanghai)...';

  @override
  String useSystemTimezone(Object timezone) {
    return 'Use system timezone ($timezone)';
  }

  @override
  String get timezoneSetSuccess => 'Time zone updated';

  @override
  String get modeAndParams => 'Modes & Configurations';

  @override
  String get moreTools => 'Tools & Support';

  @override
  String get helpAndSupport => 'Help & Support';

  @override
  String get firmwareUpgrade => 'Firmware Upgrade';

  @override
  String get firmwareUpgrading => 'Upgrading...';

  @override
  String get upgrading => 'Upgrading';

  @override
  String get latestVersion => 'Latest';

  @override
  String get mcuFirmware => 'MCU Firmware';

  @override
  String get moduleFirmware => 'Module Firmware';

  @override
  String get deviceFirmware => 'Device Firmware';

  @override
  String newVersionFound(Object version) {
    return 'New version $version';
  }

  @override
  String newFirmwareFound(Object version) {
    return 'New version ($version) detected. Upgrade now? The process takes 1-2 minutes.';
  }

  @override
  String get otaReleaseNoteFallback => 'Bug fixes and stability improvements.';

  @override
  String get updateContentLabel => 'Update details:';

  @override
  String get confirmUpgrade => 'Upgrade';

  @override
  String get upgradeDispatched => 'Upgrade command sent. Detecting status...';

  @override
  String get upgradeSuccess => 'Firmware upgrade completed!';

  @override
  String get upgradeTimeout => 'OTA upgrade timed out, please check device';

  @override
  String get noFirmwareToUpgrade => 'No firmware to upgrade';

  @override
  String get firmwareDispatchFailed => 'Failed to dispatch firmware upgrade';

  @override
  String get deviceOfflineError => 'Device is offline';

  @override
  String get deviceOffline => 'Device offline';

  @override
  String get deviceOperatingError => 'Device is operating, please wait';

  @override
  String get actionIdle => 'Idle';

  @override
  String get actionAddLitter => 'Add Litter';

  @override
  String get actionEmptyLitter => 'Empty Litter';

  @override
  String get actionResetting => 'Resetting';

  @override
  String get actionClean => 'Clean';

  @override
  String get actionSmooth => 'Smooth';

  @override
  String get actionDeodorize => 'Deodorize';

  @override
  String get actionChildLock => 'Lock';

  @override
  String get todayToilet => 'Today Visits';

  @override
  String get averageDuration => 'Last Duration';

  @override
  String get autoMode => 'Auto\nMode';

  @override
  String get dndMode => 'DND\nMode';

  @override
  String get timerMode => 'Timer\nMode';

  @override
  String get manualMode => 'Manual\nMode';

  @override
  String get modeTimerLabel => 'Timer Mode';

  @override
  String get modeManualLabel => 'Manual Mode';

  @override
  String get modeAutoLabel => 'Auto Mode';

  @override
  String get autoModeDelay => 'Auto Delay';

  @override
  String get dndTimeRange => 'DND Time Range';

  @override
  String get timerSchedule => 'Timer Schedule';

  @override
  String get noTimerRecord => 'No timer record';

  @override
  String get addTimer => 'Add Timer';

  @override
  String get selectExecutionTime => 'Select Execution Time';

  @override
  String get timerAlreadyExists => 'This timer already exists';

  @override
  String get saveTimersSuccess =>
      'Timers saved and synced to device successfully';

  @override
  String get saveTimersFailed => 'Failed to save timers, please check device';

  @override
  String get todayLogs => 'Today\'s Activity';

  @override
  String get noLogs => 'No activity recorded';

  @override
  String get allLogsShown => 'All of today\'s activity shown';

  @override
  String catToiletLog(Object seconds) {
    return 'Cat toilet visit: ${seconds}s';
  }

  @override
  String get catEntryLog => 'Cat entered';

  @override
  String todayTimesCount(Object times) {
    return '$times times today';
  }

  @override
  String remainingLitter(Object weight) {
    return 'Litter left $weight';
  }

  @override
  String wasteBinGrams(Object grams) {
    return 'Waste bin ${grams}g';
  }

  @override
  String get paused => 'Paused';

  @override
  String get running => 'Running';

  @override
  String dndPeriod(Object range) {
    return 'DND period: $range';
  }

  @override
  String autoDelayMinutesText(Object minutes) {
    return 'Auto delay: $minutes min';
  }

  @override
  String timerCleanGroups(Object count) {
    return 'Scheduled clean: $count groups';
  }

  @override
  String get manualOnlyClean => 'Manual clean only';

  @override
  String get buckleFastened => 'Buckle fastened';

  @override
  String get buckleLoose => 'Buckle loose';

  @override
  String get buckleStatus => 'Buckle Status';

  @override
  String get deodorizing => 'Deodorizing';

  @override
  String get workMode => 'Work Mode';

  @override
  String get deodorizeOn => 'Deodorize On';

  @override
  String get locked => 'Locked';

  @override
  String get plasmaDeodorizeMode => 'Plasma Deodorize Mode';

  @override
  String get alwaysOnMode => 'Always On';

  @override
  String get cycleMode => 'Cycle Mode';

  @override
  String timerGroupsSet(Object count) {
    return '$count groups set';
  }

  @override
  String get litterLow => 'Low';

  @override
  String get litterHigh => 'High';

  @override
  String get litterNormal => 'Normal';

  @override
  String get deviceWeight => 'Device Weight';

  @override
  String get litterRemaining => 'Litter Remaining';

  @override
  String get wasteBin => 'Waste Bin';

  @override
  String get plasmaWorkMode => 'Plasma Work Mode';

  @override
  String get alwaysOnSubtitle => 'Runs continuously until manually turned off';

  @override
  String get cycleSubtitle => 'Runs for the set time then rests, repeating';

  @override
  String get fineTuneSeconds => 'Fine-tune (to the second)';

  @override
  String get runTime => 'Run Time';

  @override
  String get restTime => 'Rest Time';

  @override
  String get shortCycleWarning =>
      'Cycles shorter than 30s may wear out the deodorizer';

  @override
  String get weighingCalibration => 'Scale Calibration';

  @override
  String get scaleCalibrationTitle => 'Scale Calibration';

  @override
  String get scaleStep1Title => 'Preparation';

  @override
  String get scaleStep1Desc =>
      '· Ensure no obstacles around the litter box\n· Ensure the device is placed on a hard, flat floor\n· After tapping Next, the device will enter calibration preparation';

  @override
  String get scaleStep2Title => 'Choose Reference Weight';

  @override
  String get scaleStep2Desc =>
      '· Recommended reference weight is 1000g - 5000g (for reference only)\n· Make sure the object you place matches the entered weight closely, otherwise weighing accuracy may be affected';

  @override
  String get enterWeightInGrams => 'Enter weight in grams';

  @override
  String get scaleStep3Title => 'Place Reference Object';

  @override
  String get scaleStep3Desc =>
      '· Place the reference object steadily in the center of the chamber without touching the sides\n· Double-check that its weight closely matches the entered value before tapping Next';

  @override
  String get scaleStep4Title => 'Calibration Completed';

  @override
  String get scaleStep4Desc =>
      'Calibration data sent. Please remove the reference object from the chamber after the device beeps stop.';

  @override
  String get invalidWeightError => 'Please enter a valid weight (> 0g)';

  @override
  String get scalePrepareBeepTip =>
      'The device will beep at ~1s intervals when ready. If you didn\'t hear it, tap Resend.';

  @override
  String get scaleFinishBeepTip =>
      'The device will beep at ~1s intervals after receiving the data. Remove the object once the beeps stop. If you didn\'t hear it, tap Resend.';

  @override
  String get scaleResendCommand => 'Didn\'t hear it? Resend';

  @override
  String get scaleResendSuccess =>
      'Command resent. Please listen for the device beeps';

  @override
  String scaleCurrentWeightLabel(Object weight) {
    return 'Entered reference weight: ${weight}g';
  }

  @override
  String get scaleRemoveObjectTip =>
      'Be sure to remove the reference object after the beeps stop';

  @override
  String todayFeedTimes(Object times) {
    return '$times meals today';
  }

  @override
  String get feederModeFaceAi => 'Recognition Mode';

  @override
  String get feederModeInfrared => 'Sensing Mode';

  @override
  String get feederModeTimerOpen => 'Timer + Open';

  @override
  String get feederModeOpen => 'Open Mode';

  @override
  String get pushRod => 'Push Rod';

  @override
  String get pushedOut => 'Pushed Out';

  @override
  String get retracted => 'Retracted';

  @override
  String get manualPushOnlyInOpenMode => 'Manual control only in Open Mode';

  @override
  String get childLockProtection => 'Child Lock';

  @override
  String get childLockSubtitle =>
      'Locks physical buttons to prevent accidental touches';

  @override
  String get timerModeNoticeTitle => 'Timer Mode Notice';

  @override
  String get timerModeNoticeContent =>
      'Timer only works in Open Mode. Enabling it will also enable Open Mode. Continue?';

  @override
  String get agreeAndEnable => 'Agree & Enable';

  @override
  String get timerOpenModeEnabled => 'Timer and Open Mode enabled';

  @override
  String get videoSettings => 'Video Settings';

  @override
  String get videoFlip => 'Flip Video';

  @override
  String get motionDetection => 'Motion Detection';

  @override
  String get deviceEvents => 'Device Events';

  @override
  String get eventViewAll => 'View All';

  @override
  String get eventLoading => 'Loading...';

  @override
  String get eventToday => 'Today';

  @override
  String get eventFilterAll => 'All';

  @override
  String get eventFilterRecognized => 'Recognized';

  @override
  String get eventRecognizedBadge => 'Recognized';

  @override
  String get eventUnrecognizedBadge => 'Unrecognized';

  @override
  String get eventTypeMotion => 'Motion Detected';

  @override
  String get eventTypeRolling => 'Captured Event';

  @override
  String get eventTypeSnapshot => 'Device Snapshot';

  @override
  String get eventTypeVideo => 'Video Clip';

  @override
  String get eventEmptyToday => 'No events today';

  @override
  String get eventEmptyDate => 'No events on this day';

  @override
  String get eventEmptyRecognized => 'No recognized events on this day';

  @override
  String get eventEmptySubtitle =>
      'Photos or videos captured in Recognition Mode will appear here';

  @override
  String get eventAllShown => 'All events for this day shown';

  @override
  String get eventRetry => 'Retry';

  @override
  String get eventPlayFailed => 'Failed to play video, please retry';

  @override
  String get eventUrlExpired =>
      'Media link expired, please pull to refresh and retry';

  @override
  String get selectEventDate => 'Select Event Date';

  @override
  String get fullscreen => 'Fullscreen';

  @override
  String get exitFullscreen => 'Exit';

  @override
  String get setMotionDetectionFailed => 'Failed to set motion detection';

  @override
  String get timeWatermark => 'Time Watermark';

  @override
  String get timerModeLabel => 'Timer Mode';

  @override
  String get timerEnabledHint => 'Enabled · Tap to configure period';

  @override
  String get timerOnlyOpenMode => 'Only works in Open Mode';

  @override
  String get feedingTimerRange => 'Feeding Timer Period';

  @override
  String timerRangeDisplay(Object start, Object end) {
    return '$start to $end';
  }

  @override
  String get playOnDevice => 'Play';

  @override
  String get pausePlay => 'Pause';

  @override
  String get resumePlay => 'Resume';

  @override
  String get devicePlaying => 'Playing on device';

  @override
  String get devicePaused => 'Paused on device';

  @override
  String get audioNotSyncedYet => 'Recording not synced to device yet';

  @override
  String get devicePlayFailed => 'Failed to play on device';

  @override
  String get devicePlaySent => 'Sent to device';

  @override
  String get intercom => 'Talk';

  @override
  String get holdToTalk => 'Hold to Talk';

  @override
  String get releaseToEndTalk => 'Talking... Release to end';

  @override
  String get holdToTalkHint => 'Hold the button to talk, release to end';

  @override
  String get micPermissionGrantedHoldToTalk =>
      'Microphone granted, hold again to talk';

  @override
  String get intercomStartFailed => 'Failed to start talk, please retry';

  @override
  String get deviceVolume => 'Device Volume';

  @override
  String get setVolumeFailed => 'Failed to set device volume';

  @override
  String get callRecording => 'Call Recording';

  @override
  String get renameRecording => 'Rename Recording';

  @override
  String get enterNewRecordingName => 'Enter new name';

  @override
  String get recordingRenamed => 'Name updated';

  @override
  String get deleteRecording => 'Delete Recording';

  @override
  String deleteRecordingConfirm(Object name) {
    return 'Delete \"$name\"? The command will be synced to the feeder.';
  }

  @override
  String get deleteSubmittedSyncing => 'Delete submitted, syncing device';

  @override
  String get recordNewAudio => 'Record New Audio';

  @override
  String get noRecording => 'No recordings';

  @override
  String get noRecordingSubtitle =>
      'Record 1-30s voice and sync to feeder to call your pet at feeding';

  @override
  String get unnamedRecording => 'Unnamed recording';

  @override
  String get syncing => 'Syncing';

  @override
  String get synced => 'Synced';

  @override
  String get syncFailed => 'Sync failed';

  @override
  String get audioUploadFailed =>
      'Audio upload failed: no valid asset id returned';

  @override
  String get audioPlayFailed => 'Audio playback failed, please try again later';

  @override
  String get switchModeFailed =>
      'Failed to switch mode. Check device online status';

  @override
  String get enableTimerFailed =>
      'Failed to enable timer mode. Check device online status';

  @override
  String get disableTimerFailed => 'Failed to disable timer mode';

  @override
  String get controlRodFailed => 'Failed to control push rod';

  @override
  String get setChildLockFailed => 'Failed to set child lock';

  @override
  String get setWatermarkFailed => 'Failed to set time watermark';

  @override
  String get setFlipFailed => 'Failed to set video flip';

  @override
  String get setTimerRangeFailed => 'Failed to set timer period';

  @override
  String get clearTimerFailed => 'Failed to clear timer';

  @override
  String get liveParamFailed => 'Failed to load video';

  @override
  String get workModeHelpTitle => 'Work Mode Guide';

  @override
  String get openModeHelp =>
      'Only this mode supports manual push/pull control on this page.';

  @override
  String get infraredModeHelp =>
      'Pushes out automatically when the pet approaches and retracts after; manual control not supported.';

  @override
  String get faceAiModeHelp =>
      'Pushes out when the camera recognizes the target pet and retracts after; manual control not supported.';

  @override
  String get timerModeHelp => 'Timer Mode (configured in settings)';

  @override
  String get timerModeHelpDesc =>
      'Requires Open Mode; pushes out at the set time and retracts at the end.';

  @override
  String timerBadge(Object range) {
    return 'Timer $range';
  }

  @override
  String get timerEnabled => 'Timer On';

  @override
  String get noTimerPlan => 'No timer plan. Tap the top-right icon to add';

  @override
  String get timerDesc => 'Pushes out at the set time and retracts at the end';

  @override
  String get selectFeedStartTime => 'Select feeding start time';

  @override
  String get selectFeedEndTime => 'Select feeding end time';

  @override
  String recordingNameAuto(Object index) {
    return 'Call Recording $index';
  }

  @override
  String get grantMicPermission => 'Please grant microphone permission first';

  @override
  String get recordingTooShort => 'Recording must be at least 1 second';

  @override
  String get recordingReachedLimit =>
      'Reached the 30s limit, recording stopped';

  @override
  String get previewFailed => 'Preview failed';

  @override
  String get recordFirst => 'Please record 1-30s voice first';

  @override
  String get enterRecordingName => 'Please enter a recording name';

  @override
  String get uploadedSyncing => 'Uploaded, syncing to device';

  @override
  String get recordCallVoice => 'Record Call Voice';

  @override
  String get recordingInProgress => 'Recording... tap the button below to stop';

  @override
  String get recordingDone => 'Recording done. Preview or record again';

  @override
  String get recordingHint => 'Supports 1-30s voice. Tap the mic to start';

  @override
  String get stopRecording => 'Stop';

  @override
  String get rerecord => 'Record Again';

  @override
  String get startRecording => 'Start';

  @override
  String get recordingName => 'Recording Name';

  @override
  String get uploadAndSync => 'Upload & Sync to Device';

  @override
  String get videoConnectFailed => 'Video connection failed';

  @override
  String get liveFetchFailed => 'Failed to load video';

  @override
  String tapRetry(Object tip) {
    return '$tip, tap to retry';
  }

  @override
  String get muted => 'Muted';

  @override
  String get sound => 'Sound';

  @override
  String get screenshot => 'Screenshot';

  @override
  String get grantAlbumPermission =>
      'Grant album permission to save screenshot';

  @override
  String get screenshotTimeout => 'Screenshot timed out, please retry';

  @override
  String get screenshotFailed => 'Screenshot failed, please try again later';

  @override
  String screenshotFailedCode(Object code) {
    return 'Screenshot failed ($code)';
  }

  @override
  String get screenshotSaved => 'Screenshot saved to album';

  @override
  String get saveAlbumFailed => 'Failed to save to album, check permission';

  @override
  String get petDeleted => 'Pet deleted';

  @override
  String get petSexFemale => 'Female';

  @override
  String get petSexMale => 'Male';

  @override
  String get petSexNeuteredFemale => 'Spayed Female';

  @override
  String get petSexNeuteredMale => 'Neutered Male';

  @override
  String get activenessLow => 'Inactive';

  @override
  String get activenessNormal => 'Normal';

  @override
  String get activenessHigh => 'Very Active';

  @override
  String get ageUnderMonth => 'Under 1 month';

  @override
  String ageMonths(Object months) {
    return '$months months';
  }

  @override
  String ageYearsMonths(Object months, Object years) {
    return '$years yr $months mo';
  }

  @override
  String ageYears(Object years) {
    return '$years years';
  }

  @override
  String get deletePet => 'Delete Pet';

  @override
  String deletePetConfirm(Object name) {
    return 'Delete \"$name\" profile? This cannot be undone.';
  }

  @override
  String get petArchive => 'Pet Profiles';

  @override
  String get noPetEmpty => 'No pet profile yet. Tap the top-right icon to add';

  @override
  String get addPet => 'Add Pet';

  @override
  String petBreedWeight(Object breed, Object weight) {
    return 'Breed: $breed · Weight: ${weight}kg';
  }

  @override
  String petAgeActiveness(Object activeness, Object age) {
    return 'Age: $age · Activity: $activeness';
  }

  @override
  String aiPhotosTooManyHint(Object count) {
    return 'Feeder linked. Keep $count clear side & back photos for faster recognition';
  }

  @override
  String maxPhotosHint(Object count) {
    return 'Up to $count pet photos';
  }

  @override
  String get editPet => 'Edit Pet';

  @override
  String get aiAvatarHint =>
      'Upload a clear front photo (head & forelegs) for recognition';

  @override
  String get avatarHint => 'Upload a clear front photo (head & forelegs)';

  @override
  String get frontAvatarSlot => 'Front / Avatar';

  @override
  String get frontAvatarBadge => 'Avatar';

  @override
  String get frontAvatarTag => 'Front Avatar';

  @override
  String uploadLeftSidePhoto(Object pet) {
    return 'Upload $pet left side photo';
  }

  @override
  String uploadRightSidePhoto(Object pet) {
    return 'Upload $pet right side photo';
  }

  @override
  String uploadBackPhoto(Object pet) {
    return 'Upload $pet back full-body photo';
  }

  @override
  String get guideTipLeftSide => 'Pet facing left, showing full left body';

  @override
  String get guideTipRightSide => 'Pet facing right, showing full right body';

  @override
  String get guideTipBackPose =>
      'Shoot slightly from above behind, showing full back and tail';

  @override
  String get cat => 'Cat';

  @override
  String get dog => 'Dog';

  @override
  String get nameLabel => 'Name';

  @override
  String get enterPetName => 'Enter pet name';

  @override
  String get breed => 'Breed';

  @override
  String get selectBreed => 'Select breed';

  @override
  String get weightKgLabel => 'Weight (kg)';

  @override
  String get weightExample => 'e.g. 4.5';

  @override
  String get birthday => 'Birthday';

  @override
  String get selectBirthday => 'Select birthday';

  @override
  String get selectBirthDate => 'Select pet birth date';

  @override
  String get gender => 'Gender';

  @override
  String get activenessLabel => 'Activity Level';

  @override
  String get remarkInfo => 'Remarks';

  @override
  String get remarkHint => 'Optional, e.g. diet, allergies';

  @override
  String get boundDevices => 'Bound Devices';

  @override
  String get selectDevice => 'Select Device';

  @override
  String get modifyBinding => 'Change Binding';

  @override
  String get noBoundDevice => 'No smart device bound. Tap to select';

  @override
  String get pendingSave => 'Pending';

  @override
  String get primaryDevice => 'Primary Device';

  @override
  String get defaultPet => 'Default Pet';

  @override
  String boundOn(Object date) {
    return 'Bound on $date';
  }

  @override
  String get deviceIdCopied => 'Device ID copied';

  @override
  String get selectBoundDevices => 'Select bound devices (multi-select)';

  @override
  String get multiDeviceSubtitle => 'You can link multiple smart devices';

  @override
  String get noBindableDevice => 'No smart devices to bind';

  @override
  String get confirmNoBind => 'OK (no binding)';

  @override
  String confirmSelectedDevices(Object count) {
    return 'OK ($count selected)';
  }

  @override
  String get aiTrimPhotosHint =>
      'Feeder linked. Trim photos to 3 for faster recognition';

  @override
  String get aiCompletePhotosHint =>
      'Feeder linked. Add a front avatar and 3 side/back full-body photos';

  @override
  String get photoCountNotice => 'Photo Count Notice';

  @override
  String get photoOverLimitContent =>
      'Feeder linked. More than 3 photos may slow recognition. Trim to 3 clear left/right side and back full-body photos?';

  @override
  String get saveAnyway => 'Save Anyway';

  @override
  String get goTrim => 'Trim Photos';

  @override
  String get photoSupplementNotice => 'Photo Supplement Notice';

  @override
  String get missingBothHint =>
      'Feeder linked. Missing front avatar and side/back full-body photos may affect recognition. Add now?';

  @override
  String get missingAvatarHint =>
      'A feeder is currently linked, but no pet profile avatar has been uploaded. (Tip: A clear front-facing avatar improves device recognition.) Would you like to add one now?';

  @override
  String get missingPhotoHint =>
      'Feeder linked. Missing side/back full-body photos may affect recognition. Add now?';

  @override
  String get uploadLater => 'Later';

  @override
  String get goUpload => 'Upload';

  @override
  String get uploadingImage => 'Uploading image, please wait';

  @override
  String get enterPetNickname => 'Enter pet nickname';

  @override
  String get selectPetBreed => 'Select pet breed';

  @override
  String get saveFailed => 'Save failed';

  @override
  String get selectDogBreed => 'Select Dog Breed';

  @override
  String get selectCatBreed => 'Select Cat Breed';

  @override
  String get searchBreed => 'Search breed name or initial';

  @override
  String get noBreedFound => 'No matching breed';

  @override
  String get petAvatar => 'Pet Avatar';

  @override
  String get deletePhoto => 'Delete Photo';

  @override
  String get replaceAvatar => 'Replace Avatar';

  @override
  String uploadFrontAvatar(Object pet) {
    return 'Upload $pet front avatar';
  }

  @override
  String uploadSidePhoto(Object pet) {
    return 'Upload $pet side / full-body photo';
  }

  @override
  String get aiAvatarSubtitle =>
      'A clear front photo (head & forelegs) helps the feeder recognize your pet';

  @override
  String get avatarSubtitle =>
      'Use a clear front photo (head & forelegs) to identify your pet';

  @override
  String get aiPhotoSubtitle =>
      'Upload left/right side and back photos (4 total with front avatar) for better recognition';

  @override
  String get photoSubtitle =>
      'Add clear left/right side photos to record fur and body';

  @override
  String get guideTipFront => 'Front view, full head and forelegs';

  @override
  String get guideTipLight => 'Good natural light, single pet';

  @override
  String get guideTipDistance =>
      'Keep distance to capture the full side or back body';

  @override
  String get guideTipSidePose =>
      'Clear left/right side and back poses, centered';

  @override
  String get guideTipBadBacklight => 'Backlit, blurry, or blocked';

  @override
  String get guideTipBadMulti => 'Multiple pets, subject unclear';

  @override
  String get guideTipBadCloseup => 'Close-up only or body blocked';

  @override
  String get guideTipBadMultiBlur => 'Multiple pets, blurry or reflective';

  @override
  String get suggestComposition => 'Suggested Composition';

  @override
  String get avoidTips => 'Avoid';

  @override
  String get leftSidePhoto => 'Left Side Photo';

  @override
  String get rightSidePhoto => 'Right Side Photo';

  @override
  String get addMorePhoto => 'Add Photo';

  @override
  String get petPhotos => 'Pet Photos';

  @override
  String get shootingGuide => 'Photo Guide';

  @override
  String get leftSideFull => 'Left Side Full';

  @override
  String get rightSideFull => 'Right Side Full';

  @override
  String get backPhoto => 'Back Photo';

  @override
  String get backFull => 'Back Full';

  @override
  String get frontFull => 'Front Full';

  @override
  String aiOverLimitHint(Object count) {
    return 'Feeder linked. Too many photos may slow recognition. Keep 1 front avatar + $count clear side/back photos.';
  }

  @override
  String aiPhotoHint(Object count) {
    return 'Feeder linked. Upload $count clear multi-angle photos (front avatar + left/right side + back, single pet):';
  }

  @override
  String defaultPhotoHint(Object count) {
    return 'Upload a front avatar and clear side/back photos to record fur and body (up to $count total):';
  }

  @override
  String photoFull(Object count) {
    return '$count photos full. Tap a photo to preview or delete';
  }

  @override
  String get dataStatistics => 'Data Statistics';

  @override
  String get toiletTimes => 'Toilet Visits';

  @override
  String get toiletDuration => 'Toilet Duration';

  @override
  String get timesTrend => 'Visits Trend';

  @override
  String get durationTrend => 'Duration Trend';

  @override
  String get mon => 'Mon';

  @override
  String get tue => 'Tue';

  @override
  String get wed => 'Wed';

  @override
  String get thu => 'Thu';

  @override
  String get fri => 'Fri';

  @override
  String get sat => 'Sat';

  @override
  String get sun => 'Sun';

  @override
  String get healthStats => 'Health Statistics';

  @override
  String get noStatsDevice => 'No smart devices with statistics yet';

  @override
  String get noStatsDeviceSubtitle =>
      'Bind a litter box or feeder to view daily/weekly/monthly/yearly usage trends';

  @override
  String get goAddDevice => 'Add Device';

  @override
  String get latestWeight => 'Latest Weight';

  @override
  String get totalFeedAmount => 'Total Feed';

  @override
  String get feedCount => 'Feed Count';

  @override
  String attributedFeed(Object grams) {
    return 'Attributed to pet ${grams}g';
  }

  @override
  String unattributedFeed(Object grams) {
    return 'Unattributed ${grams}g';
  }

  @override
  String get todayHourlyDistribution => 'Today\'s Hourly Distribution';

  @override
  String periodTrend(Object period) {
    return '$period Trend';
  }

  @override
  String get feedAmount => 'Feed Amount';

  @override
  String get countLabel => 'Count';

  @override
  String get hourlyOnlyToday =>
      'Only today\'s 24-hour distribution is available; past dates show daily totals';

  @override
  String get flat => 'flat';

  @override
  String get noTrendData => 'No trend data for this period';

  @override
  String get periodDay => 'Day';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodYear => 'Year';

  @override
  String get baselinePrevDay => 'vs yesterday';

  @override
  String get baselinePrevWeekAvg => 'vs last week daily avg';

  @override
  String get baselinePrevWeek => 'vs last week';

  @override
  String get baselinePrevMonthAvg => 'vs last month daily avg';

  @override
  String get baselinePrevMonth => 'vs last month';

  @override
  String get baselinePrevYear => 'vs last year';

  @override
  String get baselinePrevPeriod => 'vs previous period';

  @override
  String yearFormat(Object year) {
    return '$year';
  }

  @override
  String yearMonthFormat(Object month, Object year) {
    return '$year-$month';
  }

  @override
  String monthFormat(Object month) {
    return '$month';
  }

  @override
  String get selectDate => 'Select Date';

  @override
  String get selectWeek => 'Select Week';

  @override
  String get selectMonth => 'Select Month';

  @override
  String get selectYear => 'Select Year';

  @override
  String get thisYear => 'This Year';

  @override
  String get thisMonth => 'This Month';

  @override
  String get today => 'Today';

  @override
  String get weekdaySun => 'Sun';

  @override
  String get weekdayMon => 'Mon';

  @override
  String get weekdayTue => 'Tue';

  @override
  String get weekdayWed => 'Wed';

  @override
  String get weekdayThu => 'Thu';

  @override
  String get weekdayFri => 'Fri';

  @override
  String get weekdaySat => 'Sat';

  @override
  String get switchDevice => 'Switch Device';

  @override
  String totalDevices(Object count) {
    return '$count in total';
  }

  @override
  String allDevicesCount(Object count) {
    return 'All ($count)';
  }

  @override
  String litterBoxFilter(Object count) {
    return 'Litter Box ($count)';
  }

  @override
  String feederFilter(Object count) {
    return 'Feeder ($count)';
  }

  @override
  String get smartDevice => 'Smart Device';

  @override
  String get smartFeeder => 'Smart Feeder';

  @override
  String get smartLitterBox => 'Smart Litter Box';

  @override
  String get current => 'Current';

  @override
  String get feedbackKindGeneral => 'General Feedback';

  @override
  String get feedbackKindDevice => 'Device Issue';

  @override
  String get feedbackStatusPending => 'Pending';

  @override
  String get feedbackStatusProcessing => 'Processing';

  @override
  String get feedbackStatusResolved => 'Resolved';

  @override
  String get feedbackStatusClosed => 'Closed';

  @override
  String get feedbackDetailFailed => 'Failed to get feedback detail';

  @override
  String get selectProblemDevice => 'Select Problem Device';

  @override
  String get notSelect => 'Not select';

  @override
  String get noDeviceAvailable => 'No bound devices';

  @override
  String get enterFeedbackTitle => 'Enter a title';

  @override
  String get enterFeedbackDesc => 'Enter a description';

  @override
  String get feedbackSubmitted => 'Submitted. Thanks for your feedback';

  @override
  String get deviceFeedbackHint =>
      'Describe the issue, when it happened, and steps to reproduce';

  @override
  String get generalFeedbackHint =>
      'Describe your issue or suggestion in detail';

  @override
  String get feedbackRecords => 'Feedback History';

  @override
  String get feedbackType => 'Feedback Type';

  @override
  String get relatedDevice => 'Related Device';

  @override
  String get feedbackContent => 'Feedback Content';

  @override
  String get feedbackTitleHint =>
      'Summarize your issue or suggestion in one sentence';

  @override
  String get feedbackImages => 'Screenshots / Photos';

  @override
  String get addImage => 'Add Image';

  @override
  String get submitFeedback => 'Submit';

  @override
  String get noFeedback => 'No feedback yet';

  @override
  String get noFeedbackSubtitle => 'Tell us about any issues or suggestions';

  @override
  String get goSubmitFeedback => 'Submit Feedback';

  @override
  String noFeedbackStatus(Object status) {
    return 'No \"$status\" feedback';
  }

  @override
  String get continueLoadMore => 'Load more';

  @override
  String get viewAll => 'View All';

  @override
  String get allRecordsShown => 'All records shown';

  @override
  String get untitledFeedback => 'Untitled feedback';

  @override
  String get replied => 'Replied';

  @override
  String get feedbackDetail => 'Feedback Detail';

  @override
  String get feedbackNotFound => 'Feedback not found';

  @override
  String get feedbackReply => 'Feedback Reply';

  @override
  String get emptyReplyResolved => 'This feedback has been resolved.';

  @override
  String get emptyReplyClosed => 'This feedback has been closed.';

  @override
  String get emptyReplyProcessing => 'Our team is processing it. Please wait.';

  @override
  String get emptyReplyPending =>
      'We\'ve received your feedback and will review it soon.';

  @override
  String get user => 'User';

  @override
  String get personalInfo => 'Personal Info';

  @override
  String get avatar => 'Avatar';

  @override
  String get nickname => 'Nickname';

  @override
  String get editNickname => 'Edit Nickname';

  @override
  String get enterNewNickname => 'Enter new nickname';

  @override
  String get nicknameUpdated => 'Nickname updated successfully';

  @override
  String get accountLabel => 'Account';

  @override
  String get emailLabel => 'Email';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get notBound => 'Not Bound';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get logout => 'Log Out';

  @override
  String get language => 'Language';

  @override
  String get followSystem => 'Follow System';

  @override
  String get appVersion => 'Version';

  @override
  String get feedback => 'Feedback';

  @override
  String get aboutUs => 'About Us';

  @override
  String petCountLabel(Object count) {
    return '$count pets';
  }

  @override
  String get notAdded => 'Not added';

  @override
  String get simplifiedChinese => 'Simplified Chinese';

  @override
  String get english => 'English';

  @override
  String get accountNotAvailable => 'Unable to get current account';

  @override
  String get logoutConfirm => 'Log out of the current account?';

  @override
  String get avatarUploadError => 'Avatar upload returned invalid data';

  @override
  String get sendCodeFailed => 'Failed to send code';

  @override
  String deleteAccountConfirm(Object account) {
    return 'Account data will be permanently deleted and cannot be recovered. A code will be sent to $account.';
  }

  @override
  String get confirmDeleteAccount => 'Confirm Delete';

  @override
  String get aboutUsIntro =>
      'We are a company dedicated to the design and innovation of smart pet products, committed to improving the quality of life for pets and their owners through cutting-edge technology. Our product line covers pet health monitoring devices, smart feeders, automatic litter boxes, pet wearables, and more, aiming to provide convenient, comfortable, and reassuring experiences for pet families worldwide.';

  @override
  String get aboutUsMissionTitle => 'Our Mission';

  @override
  String get aboutUsMissionDesc =>
      'We believe that leveraging advanced AI technology can create a more harmonious living environment for pets and their owners. Our products analyze pet behavior and health in real time, helping owners detect abnormalities early and take timely action. From climate-customized air-conditioned pet houses to personalized pet care solutions, we strive to make technology a bridge connecting pets and families.';

  @override
  String get aboutUsWhyTitle => 'Why Choose Us?';

  @override
  String get aboutUsFeature1Title => 'Full-Category Product Line';

  @override
  String get aboutUsFeature1Desc =>
      'Our products cover every aspect of pet life, including feeding, health, cleaning, and entertainment. For example, our smart feeders monitor eating habits while dispensing scheduled portions; automatic litter boxes analyze excretion data and provide early health alerts.';

  @override
  String get aboutUsFeature2Title => 'Global Reach, Local Touch';

  @override
  String get aboutUsFeature2Desc =>
      'Serving over 40 countries and regions, we tailor products to different market needs. Whether it is high-aesthetic designs for Thailand or innovative features like the world\'s first pet smartphone (PetPhone), we ensure solutions resonate with global users.';

  @override
  String get aboutUsFeature3Title => 'Continuous Innovation';

  @override
  String get aboutUsFeature3Desc =>
      'We integrate AI, machine learning, and cloud technologies to redefine pet care standards. Our goal is to make pet parenting smarter, easier, and more enjoyable.';

  @override
  String get aboutUsFutureTitle => 'Co-Creating the Future With Us';

  @override
  String get aboutUsFutureDesc =>
      'With the growing demand for smart pet products—projected to reach \$10.73 billion globally by 2028—we are ready to lead this transformative industry. Let\'s work together to create a better future for pets and their families!';

  @override
  String get aboutUsContact1 =>
      'If you have any questions about our products or services, please feel free to contact us. We look forward to cooperating with you!';

  @override
  String get aboutUsContact2 =>
      'If you have any questions or suggestions, welcome to reach out to us anytime:';

  @override
  String get aboutUsEmailLabel => 'Email: ';

  @override
  String get aboutUsWebsiteLabel => 'Official Website: ';
}
