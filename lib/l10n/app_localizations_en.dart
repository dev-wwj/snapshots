// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Easy Snapshot';

  @override
  String get navRecords => 'Records';

  @override
  String get navCapture => 'Capture';

  @override
  String get navSettings => 'Settings';

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get more => 'More';

  @override
  String get readOnly => 'Read only';

  @override
  String get masked => 'Masked';

  @override
  String get captureMaterials => 'Capture documents';

  @override
  String get captureCertificate => 'Capture ID';

  @override
  String get captureReceipt => 'Capture receipt';

  @override
  String get flashOn => 'Turn flash on';

  @override
  String get flashOff => 'Turn flash off';

  @override
  String get shutter => 'Photo';

  @override
  String get album => 'Album';

  @override
  String get choosePhoto => 'Choose photo';

  @override
  String get switchCamera => 'Flip';

  @override
  String get switchedRear => 'Switched to the rear camera';

  @override
  String get switchedFront => 'Switched to the front camera';

  @override
  String get localOcrNotice => 'On-device OCR · Photos and results stay here';

  @override
  String get localProcessing => 'On device';

  @override
  String get localProcessingOff => 'On-device processing is off';

  @override
  String get captureHintTitle => 'Take a photo or choose one';

  @override
  String get captureHintSubtitle => 'Confirm the photo, then start recognition';

  @override
  String get captureHintFooter => 'Keep the document inside the frame';

  @override
  String get modeAuto => 'Auto';

  @override
  String get modeText => 'Text';

  @override
  String get modeIdCard => 'ID card';

  @override
  String get modePlate => 'Plate';

  @override
  String get modeAutoRecognition => 'Auto';

  @override
  String get reviewTitle => 'Confirm photo';

  @override
  String get selectedOnePhoto => '1 photo selected';

  @override
  String get photoPreview => 'Photo preview';

  @override
  String get cropDone =>
      'Pinch to zoom, rotate, or drag the image. Drag corners to select the region.';

  @override
  String get regionTooSmall =>
      'Selection is small. Enlarge the region or use a sharper photo.';

  @override
  String get regionSharpAngle =>
      'Perspective is steep. Align corners with the document edges.';

  @override
  String get regionNotConvex => 'Invalid quad. Keep corners from crossing.';

  @override
  String get fieldManuallyEdited => 'Edited manually';

  @override
  String get retake => 'Retake';

  @override
  String get reselectPhoto => 'Choose again';

  @override
  String get viewAllFields => 'View all fields';

  @override
  String get viewDetail => 'View details';

  @override
  String get captureStatusProcessing =>
      'Recognizing · perspective · on-device OCR';

  @override
  String get captureStatusComplete => 'Done · please review';

  @override
  String get frameSpec => 'Frame';

  @override
  String get desktopPickHint => 'Choose a photo from this computer';

  @override
  String get desktopChoose => 'Choose image';

  @override
  String get desktopPlatform => 'macOS / Windows';

  @override
  String get desktopNavCapture => 'Capture';

  @override
  String get desktopEmpty => 'No image yet';

  @override
  String get desktopSubtitle =>
      'Choose a local image. Recognition stays on this computer.';

  @override
  String get desktopSpecA4 => 'A4 document';

  @override
  String get desktopSpecId => 'ID card';

  @override
  String get desktopSpecPlate => 'License plate';

  @override
  String get chooseAnother => 'Choose another';

  @override
  String get confirmBeforeRecognize => 'Confirm the photo before recognition';

  @override
  String get startRecognition => 'Start recognition';

  @override
  String get saveCrop => 'Save';

  @override
  String get recognitionStaysLocal => 'Recognition stays on this device';

  @override
  String get processingTitle => 'Processing';

  @override
  String get processingPreview => 'Processing preview';

  @override
  String get originalSaved => 'Original photo saved';

  @override
  String get processingLocal => 'Processing on device';

  @override
  String get recognizing => 'Recognizing';

  @override
  String get processingDetail => 'Perspective correction · local OCR';

  @override
  String get stepOriginalSaved => 'Original saved';

  @override
  String get stepPreprocessed => 'Preprocess done';

  @override
  String get stepOcr => 'OCR in progress';

  @override
  String get cancelProcessing => 'Cancel recognition';

  @override
  String get noResult => 'No recognition result yet';

  @override
  String get resultTitle => 'Result';

  @override
  String pleaseCheck(String category) {
    return '$category · Check';
  }

  @override
  String get resultCaption =>
      'Recognized on device · Check low-confidence fields';

  @override
  String get fieldsHeading => 'Fields';

  @override
  String get saveRecord => 'Save record';

  @override
  String get recordSaveFailed => 'Could not save the record. Try again.';

  @override
  String get copyAll => 'Copy all text';

  @override
  String get copied => 'Copied';

  @override
  String get copiedLine => 'Copied';

  @override
  String get copy => 'Copy';

  @override
  String get save => 'Save';

  @override
  String get selectAll => 'Select all';

  @override
  String get recognizeAgain => 'Recognize again';

  @override
  String get originalRegion => 'Original';

  @override
  String get originalStaysLocal => 'The original stays on this device';

  @override
  String get documentPreview => 'Document preview';

  @override
  String get viewOriginal => 'View original';

  @override
  String get libraryTitle => 'My records';

  @override
  String librarySubtitle(int count) {
    return '$count items · On this device';
  }

  @override
  String get recentRecords => 'Recent';

  @override
  String get groupByTitle => 'Group by';

  @override
  String get groupByTime => 'Time';

  @override
  String get groupByType => 'Type';

  @override
  String get groupToday => 'Today';

  @override
  String get groupYesterday => 'Yesterday';

  @override
  String get maskedByDefault => 'Masked by default';

  @override
  String get shownInFull => 'Shown in full';

  @override
  String get noMatches => 'No matching records';

  @override
  String get captureNew => '+  Capture new';

  @override
  String get recordsStayLocal => 'Records stay on this device';

  @override
  String get searchHint => 'Search names or recognized text';

  @override
  String get recordMissing => 'Record not found';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle => 'Your records stay yours';

  @override
  String get privacySection => 'Privacy and security';

  @override
  String get maskTitle => 'Mask by default';

  @override
  String get maskSubtitle => 'Show only part of ID numbers and addresses';

  @override
  String get localTitle => 'On-device processing';

  @override
  String get localSubtitle => 'Photos and results are not uploaded';

  @override
  String get lockTitle => 'App lock';

  @override
  String get lockSubtitle => 'Protect records with Face ID or fingerprint';

  @override
  String get recognitionSection => 'Recognition';

  @override
  String get defaultRecognition => 'Default type';

  @override
  String get promiseTitle => 'Recognized here, kept here';

  @override
  String get promiseBody => 'You keep the original and the result.';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceSystem => 'System';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get country => 'Country';

  @override
  String get languageSystem => 'System';

  @override
  String get languageChinese => '简体中文';

  @override
  String get languageEnglish => 'English';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldGender => 'Sex';

  @override
  String get fieldEthnicity => 'Ethnicity';

  @override
  String get fieldBirthDate => 'Date of birth';

  @override
  String get fieldIdNumber => 'ID number';

  @override
  String get fieldAddress => 'Address';

  @override
  String get fieldIssuer => 'Issuing authority';

  @override
  String get fieldValidPeriod => 'Validity';

  @override
  String get fieldHouseholdRelation => 'Relation to householder';

  @override
  String get fieldPassportNumber => 'Passport number';

  @override
  String get fieldVehicleClass => 'Vehicle class';

  @override
  String get fieldCardNumber => 'Card number';

  @override
  String get fieldExpiry => 'Expiry';

  @override
  String get fieldVin => 'VIN';

  @override
  String get fieldPlateNumber => 'Plate number';

  @override
  String get fieldPlateColor => 'Plate color';

  @override
  String get fieldUnrecognized => 'Unrecognized';

  @override
  String get fieldRecognizedText => 'Text';

  @override
  String get fieldNote => 'Note';

  @override
  String get docIdTitle => 'Resident ID card';

  @override
  String get docPlateTitle => 'Vehicle plate';

  @override
  String get docTextTitle => 'Text';

  @override
  String get samplePersonName => '张三';

  @override
  String get sampleAddress => '北京市朝阳区';

  @override
  String get sampleIdMasked => '1101••••••••1234';

  @override
  String get samplePlate => '京A·12345';

  @override
  String get samplePlateMeta => 'Blue plate · Passenger car';

  @override
  String get sampleBluePlate => 'Blue plate';

  @override
  String get sampleGreenPlate => 'Green plate';

  @override
  String get sampleYellowPlate => 'Yellow plate';

  @override
  String get sampleMotoPlate => 'Motorcycle';

  @override
  String get sampleRoom => '会议室门牌';

  @override
  String get sampleCheckOriginal => 'Check the original';

  @override
  String get ocrUnavailable =>
      'This device cannot recognize text yet. Install the system Simplified Chinese recognition component.';

  @override
  String get timeJustNow => 'Just now';

  @override
  String get timeTodayMorning => 'Today 09:41';

  @override
  String get timeYesterdayEvening => 'Yesterday 18:20';

  @override
  String get timeJuly18 => 'Jul 18';

  @override
  String get categoryId => 'ID card';

  @override
  String get categoryPlate => 'Plate';

  @override
  String get categoryText => 'Text';

  @override
  String get groupFile => 'File';

  @override
  String get groupCertificate => 'ID document';

  @override
  String get groupPortrait => 'ID photo';

  @override
  String get groupPlate => 'Plate';

  @override
  String get groupReceipt => 'Receipt';

  @override
  String get groupCustom => 'Custom';

  @override
  String get frameA4 => 'A4';

  @override
  String get frameA3 => 'A3';

  @override
  String get frameA5 => 'A5';

  @override
  String get frameB5 => 'B5';

  @override
  String get frameLetter => 'Letter';

  @override
  String get frameCard => 'Business card';

  @override
  String get frameIdCard => 'ID card';

  @override
  String get frameHousehold => 'Household register';

  @override
  String get framePassport => 'Passport';

  @override
  String get frameLicense => 'Driver license';

  @override
  String get frameDriverLicense => 'Driver\'s license';

  @override
  String get frameNationalId => 'Identity card';

  @override
  String get frameLocalPlate => 'Plate';

  @override
  String get frameBank => 'Bank card';

  @override
  String get frameSocial => 'Social security card';

  @override
  String get frameVehicle => 'Vehicle license';

  @override
  String get framePhoto => 'One-inch';

  @override
  String get framePhotoSmall => 'Small one-inch';

  @override
  String get framePhotoLarge => 'Large one-inch';

  @override
  String get framePhoto2 => 'Two-inch';

  @override
  String get frameVisa => 'Visa';

  @override
  String get frameBlue => 'Blue plate';

  @override
  String get frameGreen => 'New energy';

  @override
  String get frameYellow => 'Yellow double-row';

  @override
  String get frameMoto => 'Motorcycle';

  @override
  String get frameInvoice => 'Invoice';

  @override
  String get frameSlip => 'Receipt slip';

  @override
  String get frameQr => 'QR code';

  @override
  String get frame11 => '1:1';

  @override
  String get frame34 => '3:4';

  @override
  String get frame43 => '4:3';

  @override
  String get frame23 => '2:3';

  @override
  String get frame32 => '3:2';

  @override
  String get frame916 => '9:16';

  @override
  String get frame169 => '16:9';

  @override
  String get allFrames => 'All frames';

  @override
  String get allFramesHint =>
      'Drag a category to reorder the capture tabs. Tap a frame to use it.';

  @override
  String get addRatio => 'Add ratio';

  @override
  String get ratioName => 'Name';

  @override
  String get ratioWidth => 'Width';

  @override
  String get ratioHeight => 'Height';

  @override
  String get saveRatio => 'Save ratio';

  @override
  String get defaultBadge => 'Default';

  @override
  String get dataSection => 'Data';

  @override
  String get clearCaptureData => 'Clear all capture data';

  @override
  String get clearCaptureDataSubtitle =>
      'Removes saved records and images; keeps your settings';

  @override
  String get clearCaptureDataConfirm =>
      'Clear all capture data on this device? This cannot be undone.';

  @override
  String get clearCaptureDataDone => 'Capture data cleared';

  @override
  String get deleteRecord => 'Delete record';

  @override
  String get deleteRecordConfirm => 'Delete this record and its images?';

  @override
  String get exportOriginal => 'Export original';

  @override
  String get exportCrop => 'Export crop';

  @override
  String get exportDone => 'Ready to share';

  @override
  String get savedToAlbum => 'Saved to Photos';

  @override
  String get saveToAlbum => 'Save to Photos';

  @override
  String get saveToPictures => 'Save to Pictures';

  @override
  String savedToPictures(String path) {
    return 'Saved to $path';
  }

  @override
  String get copyImage => 'Copy image';

  @override
  String get imageCopied => 'Image copied';

  @override
  String get imageClipboardUnsupported =>
      'This device cannot put an image on the clipboard';

  @override
  String get shareImage => 'Share';

  @override
  String get imageSaveFailed => 'Could not save to Photos';

  @override
  String get shareOpenFailed => 'Could not open this app';

  @override
  String get imagePreviewCrop => 'Crop';

  @override
  String get imagePreviewOriginal => 'Original';
}
