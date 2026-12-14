import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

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
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In zh, this message translates to:
  /// **'随手拍'**
  String get appTitle;

  /// No description provided for @navRecords.
  ///
  /// In zh, this message translates to:
  /// **'记录'**
  String get navRecords;

  /// No description provided for @navCapture.
  ///
  /// In zh, this message translates to:
  /// **'拍摄'**
  String get navCapture;

  /// No description provided for @navSettings.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get navSettings;

  /// No description provided for @back.
  ///
  /// In zh, this message translates to:
  /// **'返回'**
  String get back;

  /// No description provided for @close.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get close;

  /// No description provided for @more.
  ///
  /// In zh, this message translates to:
  /// **'更多'**
  String get more;

  /// No description provided for @readOnly.
  ///
  /// In zh, this message translates to:
  /// **'只读'**
  String get readOnly;

  /// No description provided for @masked.
  ///
  /// In zh, this message translates to:
  /// **'脱敏'**
  String get masked;

  /// No description provided for @captureMaterials.
  ///
  /// In zh, this message translates to:
  /// **'拍摄资料'**
  String get captureMaterials;

  /// No description provided for @captureCertificate.
  ///
  /// In zh, this message translates to:
  /// **'拍摄证件'**
  String get captureCertificate;

  /// No description provided for @captureReceipt.
  ///
  /// In zh, this message translates to:
  /// **'拍摄票据'**
  String get captureReceipt;

  /// No description provided for @flashOn.
  ///
  /// In zh, this message translates to:
  /// **'打开闪光灯'**
  String get flashOn;

  /// No description provided for @flashOff.
  ///
  /// In zh, this message translates to:
  /// **'关闭闪光灯'**
  String get flashOff;

  /// No description provided for @shutter.
  ///
  /// In zh, this message translates to:
  /// **'拍照'**
  String get shutter;

  /// No description provided for @album.
  ///
  /// In zh, this message translates to:
  /// **'相册'**
  String get album;

  /// No description provided for @choosePhoto.
  ///
  /// In zh, this message translates to:
  /// **'选择照片'**
  String get choosePhoto;

  /// No description provided for @switchCamera.
  ///
  /// In zh, this message translates to:
  /// **'切换'**
  String get switchCamera;

  /// No description provided for @switchedRear.
  ///
  /// In zh, this message translates to:
  /// **'已切换到后置摄像头'**
  String get switchedRear;

  /// No description provided for @switchedFront.
  ///
  /// In zh, this message translates to:
  /// **'已切换到前置摄像头'**
  String get switchedFront;

  /// No description provided for @localOcrNotice.
  ///
  /// In zh, this message translates to:
  /// **'本地 OCR · 不上传原图和识别结果'**
  String get localOcrNotice;

  /// No description provided for @localProcessing.
  ///
  /// In zh, this message translates to:
  /// **'本地处理'**
  String get localProcessing;

  /// No description provided for @localProcessingOff.
  ///
  /// In zh, this message translates to:
  /// **'未开启本地处理'**
  String get localProcessingOff;

  /// No description provided for @captureHintTitle.
  ///
  /// In zh, this message translates to:
  /// **'拍照或选择本地图片'**
  String get captureHintTitle;

  /// No description provided for @captureHintSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'确认照片后，再手动开始识别'**
  String get captureHintSubtitle;

  /// No description provided for @captureHintFooter.
  ///
  /// In zh, this message translates to:
  /// **'将资料置于框内，保持清晰完整'**
  String get captureHintFooter;

  /// No description provided for @modeAuto.
  ///
  /// In zh, this message translates to:
  /// **'自动'**
  String get modeAuto;

  /// No description provided for @modeText.
  ///
  /// In zh, this message translates to:
  /// **'文字'**
  String get modeText;

  /// No description provided for @modeIdCard.
  ///
  /// In zh, this message translates to:
  /// **'身份证'**
  String get modeIdCard;

  /// No description provided for @modePlate.
  ///
  /// In zh, this message translates to:
  /// **'车牌'**
  String get modePlate;

  /// No description provided for @modeAutoRecognition.
  ///
  /// In zh, this message translates to:
  /// **'自动识别'**
  String get modeAutoRecognition;

  /// No description provided for @reviewTitle.
  ///
  /// In zh, this message translates to:
  /// **'确认照片'**
  String get reviewTitle;

  /// No description provided for @selectedOnePhoto.
  ///
  /// In zh, this message translates to:
  /// **'已选择 1 张图片'**
  String get selectedOnePhoto;

  /// No description provided for @photoPreview.
  ///
  /// In zh, this message translates to:
  /// **'照片预览'**
  String get photoPreview;

  /// No description provided for @cropDone.
  ///
  /// In zh, this message translates to:
  /// **'双指缩放、旋转图片，单指拖动；拖四角框选识别区域'**
  String get cropDone;

  /// No description provided for @regionTooSmall.
  ///
  /// In zh, this message translates to:
  /// **'识别区域偏小，建议放大选区或换一张更清晰的图片'**
  String get regionTooSmall;

  /// No description provided for @regionSharpAngle.
  ///
  /// In zh, this message translates to:
  /// **'透视角度较大，请尽量把四角对准证件边缘'**
  String get regionSharpAngle;

  /// No description provided for @regionNotConvex.
  ///
  /// In zh, this message translates to:
  /// **'四角框不合法，请勿交叉拖动'**
  String get regionNotConvex;

  /// No description provided for @fieldManuallyEdited.
  ///
  /// In zh, this message translates to:
  /// **'已人工修改'**
  String get fieldManuallyEdited;

  /// No description provided for @retake.
  ///
  /// In zh, this message translates to:
  /// **'重拍'**
  String get retake;

  /// No description provided for @reselectPhoto.
  ///
  /// In zh, this message translates to:
  /// **'重选图片'**
  String get reselectPhoto;

  /// No description provided for @viewAllFields.
  ///
  /// In zh, this message translates to:
  /// **'查看全部字段'**
  String get viewAllFields;

  /// No description provided for @viewDetail.
  ///
  /// In zh, this message translates to:
  /// **'查看详情'**
  String get viewDetail;

  /// No description provided for @captureStatusProcessing.
  ///
  /// In zh, this message translates to:
  /// **'正在识别 · 透视校正 · 本地 OCR'**
  String get captureStatusProcessing;

  /// No description provided for @captureStatusComplete.
  ///
  /// In zh, this message translates to:
  /// **'识别完成 · 请核对'**
  String get captureStatusComplete;

  /// No description provided for @frameSpec.
  ///
  /// In zh, this message translates to:
  /// **'识别规格'**
  String get frameSpec;

  /// No description provided for @desktopPickHint.
  ///
  /// In zh, this message translates to:
  /// **'从电脑选择一张照片'**
  String get desktopPickHint;

  /// No description provided for @desktopChoose.
  ///
  /// In zh, this message translates to:
  /// **'选择图片'**
  String get desktopChoose;

  /// No description provided for @desktopPlatform.
  ///
  /// In zh, this message translates to:
  /// **'macOS / Windows'**
  String get desktopPlatform;

  /// No description provided for @desktopNavCapture.
  ///
  /// In zh, this message translates to:
  /// **'采集'**
  String get desktopNavCapture;

  /// No description provided for @desktopEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有图片'**
  String get desktopEmpty;

  /// No description provided for @desktopSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'选择一张本地图片，在这台电脑上识别。照片不会上传。'**
  String get desktopSubtitle;

  /// No description provided for @desktopSpecA4.
  ///
  /// In zh, this message translates to:
  /// **'A4 文档'**
  String get desktopSpecA4;

  /// No description provided for @desktopSpecId.
  ///
  /// In zh, this message translates to:
  /// **'身份证'**
  String get desktopSpecId;

  /// No description provided for @desktopSpecPlate.
  ///
  /// In zh, this message translates to:
  /// **'车牌'**
  String get desktopSpecPlate;

  /// No description provided for @chooseAnother.
  ///
  /// In zh, this message translates to:
  /// **'选择其他'**
  String get chooseAnother;

  /// No description provided for @confirmBeforeRecognize.
  ///
  /// In zh, this message translates to:
  /// **'确认照片无误后再开始识别'**
  String get confirmBeforeRecognize;

  /// No description provided for @startRecognition.
  ///
  /// In zh, this message translates to:
  /// **'开始识别'**
  String get startRecognition;

  /// No description provided for @saveCrop.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get saveCrop;

  /// No description provided for @recognitionStaysLocal.
  ///
  /// In zh, this message translates to:
  /// **'识别过程将在本地完成'**
  String get recognitionStaysLocal;

  /// No description provided for @processingTitle.
  ///
  /// In zh, this message translates to:
  /// **'处理照片'**
  String get processingTitle;

  /// No description provided for @processingPreview.
  ///
  /// In zh, this message translates to:
  /// **'处理预览'**
  String get processingPreview;

  /// No description provided for @originalSaved.
  ///
  /// In zh, this message translates to:
  /// **'原图已安全保存'**
  String get originalSaved;

  /// No description provided for @processingLocal.
  ///
  /// In zh, this message translates to:
  /// **'本地处理中'**
  String get processingLocal;

  /// No description provided for @recognizing.
  ///
  /// In zh, this message translates to:
  /// **'正在识别'**
  String get recognizing;

  /// No description provided for @processingDetail.
  ///
  /// In zh, this message translates to:
  /// **'透视校正 · 本地 OCR 识别中'**
  String get processingDetail;

  /// No description provided for @stepOriginalSaved.
  ///
  /// In zh, this message translates to:
  /// **'原图已保存'**
  String get stepOriginalSaved;

  /// No description provided for @stepPreprocessed.
  ///
  /// In zh, this message translates to:
  /// **'预处理完成'**
  String get stepPreprocessed;

  /// No description provided for @stepOcr.
  ///
  /// In zh, this message translates to:
  /// **'OCR 识别中'**
  String get stepOcr;

  /// No description provided for @cancelProcessing.
  ///
  /// In zh, this message translates to:
  /// **'取消识别'**
  String get cancelProcessing;

  /// No description provided for @noResult.
  ///
  /// In zh, this message translates to:
  /// **'还没有识别结果'**
  String get noResult;

  /// No description provided for @resultTitle.
  ///
  /// In zh, this message translates to:
  /// **'识别结果'**
  String get resultTitle;

  /// No description provided for @pleaseCheck.
  ///
  /// In zh, this message translates to:
  /// **'{category} · 请核对'**
  String pleaseCheck(String category);

  /// No description provided for @resultCaption.
  ///
  /// In zh, this message translates to:
  /// **'已完成本地识别 · 低置信度字段请核对'**
  String get resultCaption;

  /// No description provided for @fieldsHeading.
  ///
  /// In zh, this message translates to:
  /// **'识别字段'**
  String get fieldsHeading;

  /// No description provided for @saveRecord.
  ///
  /// In zh, this message translates to:
  /// **'保存记录'**
  String get saveRecord;

  /// No description provided for @recordSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'记录保存失败，请重试'**
  String get recordSaveFailed;

  /// No description provided for @copyAll.
  ///
  /// In zh, this message translates to:
  /// **'复制全部文字'**
  String get copyAll;

  /// No description provided for @copied.
  ///
  /// In zh, this message translates to:
  /// **'已复制全部文字'**
  String get copied;

  /// No description provided for @copiedLine.
  ///
  /// In zh, this message translates to:
  /// **'已复制'**
  String get copiedLine;

  /// No description provided for @copy.
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get copy;

  /// No description provided for @save.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get save;

  /// No description provided for @selectAll.
  ///
  /// In zh, this message translates to:
  /// **'全选'**
  String get selectAll;

  /// No description provided for @recognizeAgain.
  ///
  /// In zh, this message translates to:
  /// **'重新识别'**
  String get recognizeAgain;

  /// No description provided for @originalRegion.
  ///
  /// In zh, this message translates to:
  /// **'原图区域'**
  String get originalRegion;

  /// No description provided for @originalStaysLocal.
  ///
  /// In zh, this message translates to:
  /// **'原图仅保存在此设备'**
  String get originalStaysLocal;

  /// No description provided for @documentPreview.
  ///
  /// In zh, this message translates to:
  /// **'证件预览'**
  String get documentPreview;

  /// No description provided for @viewOriginal.
  ///
  /// In zh, this message translates to:
  /// **'查看原图'**
  String get viewOriginal;

  /// No description provided for @libraryTitle.
  ///
  /// In zh, this message translates to:
  /// **'我的记录'**
  String get libraryTitle;

  /// No description provided for @librarySubtitle.
  ///
  /// In zh, this message translates to:
  /// **'{count} 条资料 · 本地存储'**
  String librarySubtitle(int count);

  /// No description provided for @recentRecords.
  ///
  /// In zh, this message translates to:
  /// **'最近资料'**
  String get recentRecords;

  /// No description provided for @groupByTitle.
  ///
  /// In zh, this message translates to:
  /// **'分组方式'**
  String get groupByTitle;

  /// No description provided for @groupByTime.
  ///
  /// In zh, this message translates to:
  /// **'时间'**
  String get groupByTime;

  /// No description provided for @groupByType.
  ///
  /// In zh, this message translates to:
  /// **'类型'**
  String get groupByType;

  /// No description provided for @groupToday.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get groupToday;

  /// No description provided for @groupYesterday.
  ///
  /// In zh, this message translates to:
  /// **'昨天'**
  String get groupYesterday;

  /// No description provided for @maskedByDefault.
  ///
  /// In zh, this message translates to:
  /// **'默认脱敏显示'**
  String get maskedByDefault;

  /// No description provided for @shownInFull.
  ///
  /// In zh, this message translates to:
  /// **'完整显示'**
  String get shownInFull;

  /// No description provided for @noMatches.
  ///
  /// In zh, this message translates to:
  /// **'没有匹配的资料'**
  String get noMatches;

  /// No description provided for @captureNew.
  ///
  /// In zh, this message translates to:
  /// **'＋  拍摄新资料'**
  String get captureNew;

  /// No description provided for @recordsStayLocal.
  ///
  /// In zh, this message translates to:
  /// **'资料仅保存在此设备'**
  String get recordsStayLocal;

  /// No description provided for @searchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索资料名称或识别文字'**
  String get searchHint;

  /// No description provided for @recordMissing.
  ///
  /// In zh, this message translates to:
  /// **'记录不存在'**
  String get recordMissing;

  /// No description provided for @settingsTitle.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'让资料只属于你'**
  String get settingsSubtitle;

  /// No description provided for @privacySection.
  ///
  /// In zh, this message translates to:
  /// **'隐私与安全'**
  String get privacySection;

  /// No description provided for @maskTitle.
  ///
  /// In zh, this message translates to:
  /// **'默认脱敏显示'**
  String get maskTitle;

  /// No description provided for @maskSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'身份证号和住址只显示部分内容'**
  String get maskSubtitle;

  /// No description provided for @localTitle.
  ///
  /// In zh, this message translates to:
  /// **'本地处理'**
  String get localTitle;

  /// No description provided for @localSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'不上传原图和识别结果'**
  String get localSubtitle;

  /// No description provided for @lockTitle.
  ///
  /// In zh, this message translates to:
  /// **'应用锁'**
  String get lockTitle;

  /// No description provided for @lockSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'使用 Face ID / 指纹保护资料'**
  String get lockSubtitle;

  /// No description provided for @recognitionSection.
  ///
  /// In zh, this message translates to:
  /// **'识别偏好'**
  String get recognitionSection;

  /// No description provided for @defaultRecognition.
  ///
  /// In zh, this message translates to:
  /// **'默认识别类型'**
  String get defaultRecognition;

  /// No description provided for @promiseTitle.
  ///
  /// In zh, this message translates to:
  /// **'本地识别，安心留存'**
  String get promiseTitle;

  /// No description provided for @promiseBody.
  ///
  /// In zh, this message translates to:
  /// **'原图与识别结果，由你掌控。'**
  String get promiseBody;

  /// No description provided for @appearance.
  ///
  /// In zh, this message translates to:
  /// **'外观'**
  String get appearance;

  /// No description provided for @appearanceSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get appearanceSystem;

  /// No description provided for @appearanceLight.
  ///
  /// In zh, this message translates to:
  /// **'浅色'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In zh, this message translates to:
  /// **'深色'**
  String get appearanceDark;

  /// No description provided for @language.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get language;

  /// No description provided for @country.
  ///
  /// In zh, this message translates to:
  /// **'国家'**
  String get country;

  /// No description provided for @languageSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get languageSystem;

  /// No description provided for @languageChinese.
  ///
  /// In zh, this message translates to:
  /// **'简体中文'**
  String get languageChinese;

  /// No description provided for @languageEnglish.
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @fieldName.
  ///
  /// In zh, this message translates to:
  /// **'姓名'**
  String get fieldName;

  /// No description provided for @fieldGender.
  ///
  /// In zh, this message translates to:
  /// **'性别'**
  String get fieldGender;

  /// No description provided for @fieldEthnicity.
  ///
  /// In zh, this message translates to:
  /// **'民族'**
  String get fieldEthnicity;

  /// No description provided for @fieldBirthDate.
  ///
  /// In zh, this message translates to:
  /// **'出生'**
  String get fieldBirthDate;

  /// No description provided for @fieldIdNumber.
  ///
  /// In zh, this message translates to:
  /// **'公民身份号码'**
  String get fieldIdNumber;

  /// No description provided for @fieldAddress.
  ///
  /// In zh, this message translates to:
  /// **'住址'**
  String get fieldAddress;

  /// No description provided for @fieldIssuer.
  ///
  /// In zh, this message translates to:
  /// **'签发机关'**
  String get fieldIssuer;

  /// No description provided for @fieldValidPeriod.
  ///
  /// In zh, this message translates to:
  /// **'有效期限'**
  String get fieldValidPeriod;

  /// No description provided for @fieldHouseholdRelation.
  ///
  /// In zh, this message translates to:
  /// **'户主或与户主关系'**
  String get fieldHouseholdRelation;

  /// No description provided for @fieldPassportNumber.
  ///
  /// In zh, this message translates to:
  /// **'护照号码'**
  String get fieldPassportNumber;

  /// No description provided for @fieldVehicleClass.
  ///
  /// In zh, this message translates to:
  /// **'准驾车型'**
  String get fieldVehicleClass;

  /// No description provided for @fieldCardNumber.
  ///
  /// In zh, this message translates to:
  /// **'卡号'**
  String get fieldCardNumber;

  /// No description provided for @fieldExpiry.
  ///
  /// In zh, this message translates to:
  /// **'有效期'**
  String get fieldExpiry;

  /// No description provided for @fieldVin.
  ///
  /// In zh, this message translates to:
  /// **'车辆识别代号'**
  String get fieldVin;

  /// No description provided for @fieldPlateNumber.
  ///
  /// In zh, this message translates to:
  /// **'车牌号'**
  String get fieldPlateNumber;

  /// No description provided for @fieldPlateColor.
  ///
  /// In zh, this message translates to:
  /// **'号牌颜色'**
  String get fieldPlateColor;

  /// No description provided for @fieldUnrecognized.
  ///
  /// In zh, this message translates to:
  /// **'未识别'**
  String get fieldUnrecognized;

  /// No description provided for @fieldRecognizedText.
  ///
  /// In zh, this message translates to:
  /// **'识别文字'**
  String get fieldRecognizedText;

  /// No description provided for @fieldNote.
  ///
  /// In zh, this message translates to:
  /// **'补充'**
  String get fieldNote;

  /// No description provided for @docIdTitle.
  ///
  /// In zh, this message translates to:
  /// **'居民身份证'**
  String get docIdTitle;

  /// No description provided for @docPlateTitle.
  ///
  /// In zh, this message translates to:
  /// **'机动车号牌'**
  String get docPlateTitle;

  /// No description provided for @docTextTitle.
  ///
  /// In zh, this message translates to:
  /// **'文字资料'**
  String get docTextTitle;

  /// No description provided for @samplePersonName.
  ///
  /// In zh, this message translates to:
  /// **'张三'**
  String get samplePersonName;

  /// No description provided for @sampleAddress.
  ///
  /// In zh, this message translates to:
  /// **'北京市朝阳区'**
  String get sampleAddress;

  /// No description provided for @sampleIdMasked.
  ///
  /// In zh, this message translates to:
  /// **'1101••••••••1234'**
  String get sampleIdMasked;

  /// No description provided for @samplePlate.
  ///
  /// In zh, this message translates to:
  /// **'京A·12345'**
  String get samplePlate;

  /// No description provided for @samplePlateMeta.
  ///
  /// In zh, this message translates to:
  /// **'蓝牌 · 小型汽车'**
  String get samplePlateMeta;

  /// No description provided for @sampleBluePlate.
  ///
  /// In zh, this message translates to:
  /// **'蓝牌'**
  String get sampleBluePlate;

  /// No description provided for @sampleGreenPlate.
  ///
  /// In zh, this message translates to:
  /// **'绿牌'**
  String get sampleGreenPlate;

  /// No description provided for @sampleYellowPlate.
  ///
  /// In zh, this message translates to:
  /// **'黄牌'**
  String get sampleYellowPlate;

  /// No description provided for @sampleMotoPlate.
  ///
  /// In zh, this message translates to:
  /// **'摩托'**
  String get sampleMotoPlate;

  /// No description provided for @sampleRoom.
  ///
  /// In zh, this message translates to:
  /// **'会议室门牌'**
  String get sampleRoom;

  /// No description provided for @sampleCheckOriginal.
  ///
  /// In zh, this message translates to:
  /// **'请核对原文'**
  String get sampleCheckOriginal;

  /// No description provided for @ocrUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'这台设备还不能识别文字。请安装系统的简体中文识别组件。'**
  String get ocrUnavailable;

  /// No description provided for @timeJustNow.
  ///
  /// In zh, this message translates to:
  /// **'刚刚'**
  String get timeJustNow;

  /// No description provided for @timeTodayMorning.
  ///
  /// In zh, this message translates to:
  /// **'今天 09:41'**
  String get timeTodayMorning;

  /// No description provided for @timeYesterdayEvening.
  ///
  /// In zh, this message translates to:
  /// **'昨天 18:20'**
  String get timeYesterdayEvening;

  /// No description provided for @timeJuly18.
  ///
  /// In zh, this message translates to:
  /// **'7 月 18 日'**
  String get timeJuly18;

  /// No description provided for @categoryId.
  ///
  /// In zh, this message translates to:
  /// **'身份证'**
  String get categoryId;

  /// No description provided for @categoryPlate.
  ///
  /// In zh, this message translates to:
  /// **'车牌'**
  String get categoryPlate;

  /// No description provided for @categoryText.
  ///
  /// In zh, this message translates to:
  /// **'文字'**
  String get categoryText;

  /// No description provided for @groupFile.
  ///
  /// In zh, this message translates to:
  /// **'文件'**
  String get groupFile;

  /// No description provided for @groupCertificate.
  ///
  /// In zh, this message translates to:
  /// **'证件'**
  String get groupCertificate;

  /// No description provided for @groupPortrait.
  ///
  /// In zh, this message translates to:
  /// **'证件照'**
  String get groupPortrait;

  /// No description provided for @groupPlate.
  ///
  /// In zh, this message translates to:
  /// **'车牌'**
  String get groupPlate;

  /// No description provided for @groupReceipt.
  ///
  /// In zh, this message translates to:
  /// **'票据'**
  String get groupReceipt;

  /// No description provided for @groupCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get groupCustom;

  /// No description provided for @frameA4.
  ///
  /// In zh, this message translates to:
  /// **'A4'**
  String get frameA4;

  /// No description provided for @frameA3.
  ///
  /// In zh, this message translates to:
  /// **'A3'**
  String get frameA3;

  /// No description provided for @frameA5.
  ///
  /// In zh, this message translates to:
  /// **'A5'**
  String get frameA5;

  /// No description provided for @frameB5.
  ///
  /// In zh, this message translates to:
  /// **'B5'**
  String get frameB5;

  /// No description provided for @frameLetter.
  ///
  /// In zh, this message translates to:
  /// **'Letter'**
  String get frameLetter;

  /// No description provided for @frameCard.
  ///
  /// In zh, this message translates to:
  /// **'名片'**
  String get frameCard;

  /// No description provided for @frameIdCard.
  ///
  /// In zh, this message translates to:
  /// **'身份证'**
  String get frameIdCard;

  /// No description provided for @frameHousehold.
  ///
  /// In zh, this message translates to:
  /// **'户口本'**
  String get frameHousehold;

  /// No description provided for @framePassport.
  ///
  /// In zh, this message translates to:
  /// **'护照'**
  String get framePassport;

  /// No description provided for @frameLicense.
  ///
  /// In zh, this message translates to:
  /// **'驾驶证'**
  String get frameLicense;

  /// No description provided for @frameDriverLicense.
  ///
  /// In zh, this message translates to:
  /// **'驾照'**
  String get frameDriverLicense;

  /// No description provided for @frameNationalId.
  ///
  /// In zh, this message translates to:
  /// **'身份证'**
  String get frameNationalId;

  /// No description provided for @frameLocalPlate.
  ///
  /// In zh, this message translates to:
  /// **'车牌'**
  String get frameLocalPlate;

  /// No description provided for @frameBank.
  ///
  /// In zh, this message translates to:
  /// **'银行卡'**
  String get frameBank;

  /// No description provided for @frameSocial.
  ///
  /// In zh, this message translates to:
  /// **'社保卡'**
  String get frameSocial;

  /// No description provided for @frameVehicle.
  ///
  /// In zh, this message translates to:
  /// **'行驶证'**
  String get frameVehicle;

  /// No description provided for @framePhoto.
  ///
  /// In zh, this message translates to:
  /// **'一寸'**
  String get framePhoto;

  /// No description provided for @framePhotoSmall.
  ///
  /// In zh, this message translates to:
  /// **'小一寸'**
  String get framePhotoSmall;

  /// No description provided for @framePhotoLarge.
  ///
  /// In zh, this message translates to:
  /// **'大一寸'**
  String get framePhotoLarge;

  /// No description provided for @framePhoto2.
  ///
  /// In zh, this message translates to:
  /// **'二寸'**
  String get framePhoto2;

  /// No description provided for @frameVisa.
  ///
  /// In zh, this message translates to:
  /// **'签证'**
  String get frameVisa;

  /// No description provided for @frameBlue.
  ///
  /// In zh, this message translates to:
  /// **'蓝牌'**
  String get frameBlue;

  /// No description provided for @frameGreen.
  ///
  /// In zh, this message translates to:
  /// **'新能源'**
  String get frameGreen;

  /// No description provided for @frameYellow.
  ///
  /// In zh, this message translates to:
  /// **'黄牌双行'**
  String get frameYellow;

  /// No description provided for @frameMoto.
  ///
  /// In zh, this message translates to:
  /// **'摩托车'**
  String get frameMoto;

  /// No description provided for @frameInvoice.
  ///
  /// In zh, this message translates to:
  /// **'发票'**
  String get frameInvoice;

  /// No description provided for @frameSlip.
  ///
  /// In zh, this message translates to:
  /// **'小票'**
  String get frameSlip;

  /// No description provided for @frameQr.
  ///
  /// In zh, this message translates to:
  /// **'二维码'**
  String get frameQr;

  /// No description provided for @frame11.
  ///
  /// In zh, this message translates to:
  /// **'1:1'**
  String get frame11;

  /// No description provided for @frame34.
  ///
  /// In zh, this message translates to:
  /// **'3:4'**
  String get frame34;

  /// No description provided for @frame43.
  ///
  /// In zh, this message translates to:
  /// **'4:3'**
  String get frame43;

  /// No description provided for @frame23.
  ///
  /// In zh, this message translates to:
  /// **'2:3'**
  String get frame23;

  /// No description provided for @frame32.
  ///
  /// In zh, this message translates to:
  /// **'3:2'**
  String get frame32;

  /// No description provided for @frame916.
  ///
  /// In zh, this message translates to:
  /// **'9:16'**
  String get frame916;

  /// No description provided for @frame169.
  ///
  /// In zh, this message translates to:
  /// **'16:9'**
  String get frame169;

  /// No description provided for @allFrames.
  ///
  /// In zh, this message translates to:
  /// **'全部框型'**
  String get allFrames;

  /// No description provided for @allFramesHint.
  ///
  /// In zh, this message translates to:
  /// **'拖动分类可调整拍摄页顺序，点选框型后返回拍摄'**
  String get allFramesHint;

  /// No description provided for @addRatio.
  ///
  /// In zh, this message translates to:
  /// **'添加比例'**
  String get addRatio;

  /// No description provided for @ratioName.
  ///
  /// In zh, this message translates to:
  /// **'名称'**
  String get ratioName;

  /// No description provided for @ratioWidth.
  ///
  /// In zh, this message translates to:
  /// **'宽'**
  String get ratioWidth;

  /// No description provided for @ratioHeight.
  ///
  /// In zh, this message translates to:
  /// **'高'**
  String get ratioHeight;

  /// No description provided for @saveRatio.
  ///
  /// In zh, this message translates to:
  /// **'保存比例'**
  String get saveRatio;

  /// No description provided for @defaultBadge.
  ///
  /// In zh, this message translates to:
  /// **'默认'**
  String get defaultBadge;

  /// No description provided for @dataSection.
  ///
  /// In zh, this message translates to:
  /// **'数据管理'**
  String get dataSection;

  /// No description provided for @clearCaptureData.
  ///
  /// In zh, this message translates to:
  /// **'清除全部采集资料'**
  String get clearCaptureData;

  /// No description provided for @clearCaptureDataSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'删除已保存的记录、原图和裁剪图，保留你的设置'**
  String get clearCaptureDataSubtitle;

  /// No description provided for @clearCaptureDataConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定清除设备上的全部采集资料？此操作无法撤销。'**
  String get clearCaptureDataConfirm;

  /// No description provided for @clearCaptureDataDone.
  ///
  /// In zh, this message translates to:
  /// **'采集资料已清除'**
  String get clearCaptureDataDone;

  /// No description provided for @deleteRecord.
  ///
  /// In zh, this message translates to:
  /// **'删除记录'**
  String get deleteRecord;

  /// No description provided for @deleteRecordConfirm.
  ///
  /// In zh, this message translates to:
  /// **'删除此条记录及其图片？'**
  String get deleteRecordConfirm;

  /// No description provided for @exportOriginal.
  ///
  /// In zh, this message translates to:
  /// **'导出原图'**
  String get exportOriginal;

  /// No description provided for @exportCrop.
  ///
  /// In zh, this message translates to:
  /// **'导出裁剪图'**
  String get exportCrop;

  /// No description provided for @exportDone.
  ///
  /// In zh, this message translates to:
  /// **'已准备好分享'**
  String get exportDone;

  /// No description provided for @savedToAlbum.
  ///
  /// In zh, this message translates to:
  /// **'已保存到相册'**
  String get savedToAlbum;

  /// No description provided for @saveToAlbum.
  ///
  /// In zh, this message translates to:
  /// **'保存到相册'**
  String get saveToAlbum;

  /// No description provided for @saveToPictures.
  ///
  /// In zh, this message translates to:
  /// **'保存到图片'**
  String get saveToPictures;

  /// No description provided for @savedToPictures.
  ///
  /// In zh, this message translates to:
  /// **'已保存到 {path}'**
  String savedToPictures(String path);

  /// No description provided for @copyImage.
  ///
  /// In zh, this message translates to:
  /// **'复制图片'**
  String get copyImage;

  /// No description provided for @imageCopied.
  ///
  /// In zh, this message translates to:
  /// **'图片已复制'**
  String get imageCopied;

  /// No description provided for @imageClipboardUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'这台设备不能把图片放进剪切板'**
  String get imageClipboardUnsupported;

  /// No description provided for @shareImage.
  ///
  /// In zh, this message translates to:
  /// **'分享'**
  String get shareImage;

  /// No description provided for @imageSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法保存到相册'**
  String get imageSaveFailed;

  /// No description provided for @shareOpenFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法打开这个应用'**
  String get shareOpenFailed;

  /// No description provided for @imagePreviewCrop.
  ///
  /// In zh, this message translates to:
  /// **'裁剪图'**
  String get imagePreviewCrop;

  /// No description provided for @imagePreviewOriginal.
  ///
  /// In zh, this message translates to:
  /// **'原图'**
  String get imagePreviewOriginal;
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
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
