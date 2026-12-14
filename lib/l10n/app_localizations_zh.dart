// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '随手拍';

  @override
  String get navRecords => '记录';

  @override
  String get navCapture => '拍摄';

  @override
  String get navSettings => '设置';

  @override
  String get back => '返回';

  @override
  String get close => '关闭';

  @override
  String get more => '更多';

  @override
  String get readOnly => '只读';

  @override
  String get masked => '脱敏';

  @override
  String get captureMaterials => '拍摄资料';

  @override
  String get captureCertificate => '拍摄证件';

  @override
  String get captureReceipt => '拍摄票据';

  @override
  String get flashOn => '打开闪光灯';

  @override
  String get flashOff => '关闭闪光灯';

  @override
  String get shutter => '拍照';

  @override
  String get album => '相册';

  @override
  String get choosePhoto => '选择照片';

  @override
  String get switchCamera => '切换';

  @override
  String get switchedRear => '已切换到后置摄像头';

  @override
  String get switchedFront => '已切换到前置摄像头';

  @override
  String get localOcrNotice => '本地 OCR · 不上传原图和识别结果';

  @override
  String get localProcessing => '本地处理';

  @override
  String get localProcessingOff => '未开启本地处理';

  @override
  String get captureHintTitle => '拍照或选择本地图片';

  @override
  String get captureHintSubtitle => '确认照片后，再手动开始识别';

  @override
  String get captureHintFooter => '将资料置于框内，保持清晰完整';

  @override
  String get modeAuto => '自动';

  @override
  String get modeText => '文字';

  @override
  String get modeIdCard => '身份证';

  @override
  String get modePlate => '车牌';

  @override
  String get modeAutoRecognition => '自动识别';

  @override
  String get reviewTitle => '确认照片';

  @override
  String get selectedOnePhoto => '已选择 1 张图片';

  @override
  String get photoPreview => '照片预览';

  @override
  String get cropDone => '双指缩放、旋转图片，单指拖动；拖四角框选识别区域';

  @override
  String get regionTooSmall => '识别区域偏小，建议放大选区或换一张更清晰的图片';

  @override
  String get regionSharpAngle => '透视角度较大，请尽量把四角对准证件边缘';

  @override
  String get regionNotConvex => '四角框不合法，请勿交叉拖动';

  @override
  String get fieldManuallyEdited => '已人工修改';

  @override
  String get retake => '重拍';

  @override
  String get reselectPhoto => '重选图片';

  @override
  String get viewAllFields => '查看全部字段';

  @override
  String get viewDetail => '查看详情';

  @override
  String get captureStatusProcessing => '正在识别 · 透视校正 · 本地 OCR';

  @override
  String get captureStatusComplete => '识别完成 · 请核对';

  @override
  String get frameSpec => '识别规格';

  @override
  String get desktopPickHint => '从电脑选择一张照片';

  @override
  String get desktopChoose => '选择图片';

  @override
  String get desktopPlatform => 'macOS / Windows';

  @override
  String get desktopNavCapture => '采集';

  @override
  String get desktopEmpty => '还没有图片';

  @override
  String get desktopSubtitle => '选择一张本地图片，在这台电脑上识别。照片不会上传。';

  @override
  String get desktopSpecA4 => 'A4 文档';

  @override
  String get desktopSpecId => '身份证';

  @override
  String get desktopSpecPlate => '车牌';

  @override
  String get chooseAnother => '选择其他';

  @override
  String get confirmBeforeRecognize => '确认照片无误后再开始识别';

  @override
  String get startRecognition => '开始识别';

  @override
  String get saveCrop => '保存';

  @override
  String get recognitionStaysLocal => '识别过程将在本地完成';

  @override
  String get processingTitle => '处理照片';

  @override
  String get processingPreview => '处理预览';

  @override
  String get originalSaved => '原图已安全保存';

  @override
  String get processingLocal => '本地处理中';

  @override
  String get recognizing => '正在识别';

  @override
  String get processingDetail => '透视校正 · 本地 OCR 识别中';

  @override
  String get stepOriginalSaved => '原图已保存';

  @override
  String get stepPreprocessed => '预处理完成';

  @override
  String get stepOcr => 'OCR 识别中';

  @override
  String get cancelProcessing => '取消识别';

  @override
  String get noResult => '还没有识别结果';

  @override
  String get resultTitle => '识别结果';

  @override
  String pleaseCheck(String category) {
    return '$category · 请核对';
  }

  @override
  String get resultCaption => '已完成本地识别 · 低置信度字段请核对';

  @override
  String get fieldsHeading => '识别字段';

  @override
  String get saveRecord => '保存记录';

  @override
  String get recordSaveFailed => '记录保存失败，请重试';

  @override
  String get copyAll => '复制全部文字';

  @override
  String get copied => '已复制全部文字';

  @override
  String get copiedLine => '已复制';

  @override
  String get copy => '复制';

  @override
  String get save => '保存';

  @override
  String get selectAll => '全选';

  @override
  String get recognizeAgain => '重新识别';

  @override
  String get originalRegion => '原图区域';

  @override
  String get originalStaysLocal => '原图仅保存在此设备';

  @override
  String get documentPreview => '证件预览';

  @override
  String get viewOriginal => '查看原图';

  @override
  String get libraryTitle => '我的记录';

  @override
  String librarySubtitle(int count) {
    return '$count 条资料 · 本地存储';
  }

  @override
  String get recentRecords => '最近资料';

  @override
  String get groupByTitle => '分组方式';

  @override
  String get groupByTime => '时间';

  @override
  String get groupByType => '类型';

  @override
  String get groupToday => '今天';

  @override
  String get groupYesterday => '昨天';

  @override
  String get maskedByDefault => '默认脱敏显示';

  @override
  String get shownInFull => '完整显示';

  @override
  String get noMatches => '没有匹配的资料';

  @override
  String get captureNew => '＋  拍摄新资料';

  @override
  String get recordsStayLocal => '资料仅保存在此设备';

  @override
  String get searchHint => '搜索资料名称或识别文字';

  @override
  String get recordMissing => '记录不存在';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsSubtitle => '让资料只属于你';

  @override
  String get privacySection => '隐私与安全';

  @override
  String get maskTitle => '默认脱敏显示';

  @override
  String get maskSubtitle => '身份证号和住址只显示部分内容';

  @override
  String get localTitle => '本地处理';

  @override
  String get localSubtitle => '不上传原图和识别结果';

  @override
  String get lockTitle => '应用锁';

  @override
  String get lockSubtitle => '使用 Face ID / 指纹保护资料';

  @override
  String get recognitionSection => '识别偏好';

  @override
  String get defaultRecognition => '默认识别类型';

  @override
  String get promiseTitle => '本地识别，安心留存';

  @override
  String get promiseBody => '原图与识别结果，由你掌控。';

  @override
  String get appearance => '外观';

  @override
  String get appearanceSystem => '跟随系统';

  @override
  String get appearanceLight => '浅色';

  @override
  String get appearanceDark => '深色';

  @override
  String get language => '语言';

  @override
  String get country => '国家';

  @override
  String get languageSystem => '跟随系统';

  @override
  String get languageChinese => '简体中文';

  @override
  String get languageEnglish => 'English';

  @override
  String get fieldName => '姓名';

  @override
  String get fieldGender => '性别';

  @override
  String get fieldEthnicity => '民族';

  @override
  String get fieldBirthDate => '出生';

  @override
  String get fieldIdNumber => '公民身份号码';

  @override
  String get fieldAddress => '住址';

  @override
  String get fieldIssuer => '签发机关';

  @override
  String get fieldValidPeriod => '有效期限';

  @override
  String get fieldHouseholdRelation => '户主或与户主关系';

  @override
  String get fieldPassportNumber => '护照号码';

  @override
  String get fieldVehicleClass => '准驾车型';

  @override
  String get fieldCardNumber => '卡号';

  @override
  String get fieldExpiry => '有效期';

  @override
  String get fieldVin => '车辆识别代号';

  @override
  String get fieldPlateNumber => '车牌号';

  @override
  String get fieldPlateColor => '号牌颜色';

  @override
  String get fieldUnrecognized => '未识别';

  @override
  String get fieldRecognizedText => '识别文字';

  @override
  String get fieldNote => '补充';

  @override
  String get docIdTitle => '居民身份证';

  @override
  String get docPlateTitle => '机动车号牌';

  @override
  String get docTextTitle => '文字资料';

  @override
  String get samplePersonName => '张三';

  @override
  String get sampleAddress => '北京市朝阳区';

  @override
  String get sampleIdMasked => '1101••••••••1234';

  @override
  String get samplePlate => '京A·12345';

  @override
  String get samplePlateMeta => '蓝牌 · 小型汽车';

  @override
  String get sampleBluePlate => '蓝牌';

  @override
  String get sampleGreenPlate => '绿牌';

  @override
  String get sampleYellowPlate => '黄牌';

  @override
  String get sampleMotoPlate => '摩托';

  @override
  String get sampleRoom => '会议室门牌';

  @override
  String get sampleCheckOriginal => '请核对原文';

  @override
  String get ocrUnavailable => '这台设备还不能识别文字。请安装系统的简体中文识别组件。';

  @override
  String get timeJustNow => '刚刚';

  @override
  String get timeTodayMorning => '今天 09:41';

  @override
  String get timeYesterdayEvening => '昨天 18:20';

  @override
  String get timeJuly18 => '7 月 18 日';

  @override
  String get categoryId => '身份证';

  @override
  String get categoryPlate => '车牌';

  @override
  String get categoryText => '文字';

  @override
  String get groupFile => '文件';

  @override
  String get groupCertificate => '证件';

  @override
  String get groupPortrait => '证件照';

  @override
  String get groupPlate => '车牌';

  @override
  String get groupReceipt => '票据';

  @override
  String get groupCustom => '自定义';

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
  String get frameCard => '名片';

  @override
  String get frameIdCard => '身份证';

  @override
  String get frameHousehold => '户口本';

  @override
  String get framePassport => '护照';

  @override
  String get frameLicense => '驾驶证';

  @override
  String get frameDriverLicense => '驾照';

  @override
  String get frameNationalId => '身份证';

  @override
  String get frameLocalPlate => '车牌';

  @override
  String get frameBank => '银行卡';

  @override
  String get frameSocial => '社保卡';

  @override
  String get frameVehicle => '行驶证';

  @override
  String get framePhoto => '一寸';

  @override
  String get framePhotoSmall => '小一寸';

  @override
  String get framePhotoLarge => '大一寸';

  @override
  String get framePhoto2 => '二寸';

  @override
  String get frameVisa => '签证';

  @override
  String get frameBlue => '蓝牌';

  @override
  String get frameGreen => '新能源';

  @override
  String get frameYellow => '黄牌双行';

  @override
  String get frameMoto => '摩托车';

  @override
  String get frameInvoice => '发票';

  @override
  String get frameSlip => '小票';

  @override
  String get frameQr => '二维码';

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
  String get allFrames => '全部框型';

  @override
  String get allFramesHint => '拖动分类可调整拍摄页顺序，点选框型后返回拍摄';

  @override
  String get addRatio => '添加比例';

  @override
  String get ratioName => '名称';

  @override
  String get ratioWidth => '宽';

  @override
  String get ratioHeight => '高';

  @override
  String get saveRatio => '保存比例';

  @override
  String get defaultBadge => '默认';

  @override
  String get dataSection => '数据管理';

  @override
  String get clearCaptureData => '清除全部采集资料';

  @override
  String get clearCaptureDataSubtitle => '删除已保存的记录、原图和裁剪图，保留你的设置';

  @override
  String get clearCaptureDataConfirm => '确定清除设备上的全部采集资料？此操作无法撤销。';

  @override
  String get clearCaptureDataDone => '采集资料已清除';

  @override
  String get deleteRecord => '删除记录';

  @override
  String get deleteRecordConfirm => '删除此条记录及其图片？';

  @override
  String get exportOriginal => '导出原图';

  @override
  String get exportCrop => '导出裁剪图';

  @override
  String get exportDone => '已准备好分享';

  @override
  String get savedToAlbum => '已保存到相册';

  @override
  String get saveToAlbum => '保存到相册';

  @override
  String get saveToPictures => '保存到图片';

  @override
  String savedToPictures(String path) {
    return '已保存到 $path';
  }

  @override
  String get copyImage => '复制图片';

  @override
  String get imageCopied => '图片已复制';

  @override
  String get imageClipboardUnsupported => '这台设备不能把图片放进剪切板';

  @override
  String get shareImage => '分享';

  @override
  String get imageSaveFailed => '无法保存到相册';

  @override
  String get shareOpenFailed => '无法打开这个应用';

  @override
  String get imagePreviewCrop => '裁剪图';

  @override
  String get imagePreviewOriginal => '原图';
}
