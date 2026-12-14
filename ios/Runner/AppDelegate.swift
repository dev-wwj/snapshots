import Flutter
import MessageUI
import UIKit
import Vision

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var textChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "snapshots/text",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    textChannel = channel
    channel.setMethodCallHandler { call, result in
      guard call.method == "recognize",
            let data = call.arguments as? FlutterStandardTypedData else {
        result(FlutterMethodNotImplemented)
        return
      }
      recognizeText(data.data, result: result)
    }

    let share = FlutterMethodChannel(
      name: "snapshots/share",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    share.setMethodCallHandler { call, result in
      let args = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "list":
        result(iosShareTargets())
      case "share":
        let id = args["id"] as? String ?? ""
        iosShare(id: id, args: args, result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}

private func recognizeText(_ data: Data, result: @escaping FlutterResult) {
  DispatchQueue.global(qos: .userInitiated).async {
    var replied = false
    func reply(_ value: Any) {
      DispatchQueue.main.async {
        if replied { return }
        replied = true
        result(value)
      }
    }

    guard let image = UIImage(data: data), let cgImage = image.cgImage else {
      reply(FlutterError(code: "ocr", message: "unreadable image", details: nil))
      return
    }
    let request = VNRecognizeTextRequest { request, error in
      if let error {
        reply(FlutterError(code: "unavailable", message: error.localizedDescription, details: nil))
        return
      }
      let observations = request.results as? [VNRecognizedTextObservation] ?? []
      reply(observations.compactMap { observation -> [String: Any]? in
        guard let text = observation.topCandidates(1).first?.string else { return nil }
        let box = observation.boundingBox
        return [
          "text": text,
          "left": box.origin.x,
          "top": 1 - box.origin.y - box.size.height,
          "width": box.size.width,
          "height": box.size.height,
        ]
      })
    }
    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = true
    request.recognitionLanguages = ["zh-Hans", "en-US"]
    let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
    do {
      try handler.perform([request])
    } catch {
      reply(FlutterError(code: "unavailable", message: error.localizedDescription, details: nil))
    }
  }
}

private final class SnapshotShareComposer: NSObject, MFMailComposeViewControllerDelegate, MFMessageComposeViewControllerDelegate {
  static let shared = SnapshotShareComposer()

  func mailComposeController(
    _ controller: MFMailComposeViewController,
    didFinishWith result: MFMailComposeResult,
    error: Error?
  ) {
    controller.dismiss(animated: true)
  }

  func messageComposeViewController(
    _ controller: MFMessageComposeViewController,
    didFinishWith result: MessageComposeResult
  ) {
    controller.dismiss(animated: true)
  }
}

private struct IosShareTarget {
  let id: String
  let bundleId: String
  let fallback: String
  let symbol: String
}

private let iosShareCatalog = [
  IosShareTarget(id: "mail", bundleId: "com.apple.mobilemail", fallback: "Mail", symbol: "envelope"),
  IosShareTarget(id: "messages", bundleId: "com.apple.MobileSMS", fallback: "Messages", symbol: "message"),
]

private func iosShareTargets() -> [[String: Any]] {
  iosShareCatalog.map { target in
    var entry: [String: Any] = [
      "id": target.id,
      "title": hostAppName(bundleId: target.bundleId, fallback: target.fallback),
    ]
    if let icon = symbolPng(target.symbol) {
      entry["icon"] = icon
    }
    return entry
  }
}

private func hostAppName(bundleId: String, fallback: String) -> String {
  guard let bundle = Bundle(identifier: bundleId) else { return fallback }
  let keys = ["CFBundleDisplayName", "CFBundleName"]
  for key in keys {
    if let name = bundle.localizedInfoDictionary?[key] as? String, !name.isEmpty { return name }
    if let name = bundle.infoDictionary?[key] as? String, !name.isEmpty { return name }
  }
  return fallback
}

private func symbolPng(_ name: String) -> FlutterStandardTypedData? {
  let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .medium)
  guard let image = UIImage(systemName: name, withConfiguration: config) else { return nil }
  let tinted = image.withTintColor(.label, renderingMode: .alwaysOriginal)
  let renderer = UIGraphicsImageRenderer(size: CGSize(width: 48, height: 48))
  let rendered = renderer.image { _ in
    tinted.draw(in: CGRect(x: 12, y: 12, width: 24, height: 24))
  }
  guard let data = rendered.pngData() else { return nil }
  return FlutterStandardTypedData(bytes: data)
}

private func iosShare(id: String, args: [String: Any], result: @escaping FlutterResult) {
  let text = (args["text"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
  let path = (args["paths"] as? [String])?.first
  let file = path.flatMap { URL(fileURLWithPath: $0) }
  let data = file.flatMap { try? Data(contentsOf: $0) }
  let filename = file?.lastPathComponent ?? "snapshot.jpg"
  DispatchQueue.main.async {
    switch id {
    case "mail":
      presentMail(text: text, data: data, filename: filename, result: result)
    case "messages":
      presentMessages(text: text, data: data, filename: filename, result: result)
    default:
      result(false)
    }
  }
}

private func presentMail(text: String, data: Data?, filename: String, result: @escaping FlutterResult) {
  guard MFMailComposeViewController.canSendMail(), let host = topViewController() else {
    openUrl(mailto(text), result: result)
    return
  }
  let mail = MFMailComposeViewController()
  mail.mailComposeDelegate = SnapshotShareComposer.shared
  if !text.isEmpty { mail.setMessageBody(text, isHTML: false) }
  if let data { mail.addAttachmentData(data, mimeType: mimeType(filename), fileName: filename) }
  host.present(mail, animated: true)
  result(true)
}

private func presentMessages(text: String, data: Data?, filename: String, result: @escaping FlutterResult) {
  guard MFMessageComposeViewController.canSendText(), let host = topViewController() else {
    openUrl(sms(text), result: result)
    return
  }
  let message = MFMessageComposeViewController()
  message.messageComposeDelegate = SnapshotShareComposer.shared
  if !text.isEmpty { message.body = text }
  if let data, MFMessageComposeViewController.canSendAttachments() {
    message.addAttachmentData(data, typeIdentifier: uniformType(filename), filename: filename)
  }
  host.present(message, animated: true)
  result(true)
}

private func mailto(_ text: String) -> URL? {
  var parts = URLComponents()
  parts.scheme = "mailto"
  if !text.isEmpty {
    parts.queryItems = [URLQueryItem(name: "body", value: text)]
  }
  return parts.url
}

private func sms(_ text: String) -> URL? {
  var parts = URLComponents()
  parts.scheme = "sms"
  if !text.isEmpty {
    parts.queryItems = [URLQueryItem(name: "body", value: text)]
  }
  return parts.url
}

private func openUrl(_ url: URL?, result: @escaping FlutterResult) {
  guard let url, UIApplication.shared.canOpenURL(url) else {
    result(false)
    return
  }
  UIApplication.shared.open(url) { opened in
    result(opened)
  }
}

private func uniformType(_ filename: String) -> String {
  switch URL(fileURLWithPath: filename).pathExtension.lowercased() {
  case "png": return "public.png"
  case "gif": return "com.compuserve.gif"
  default: return "public.jpeg"
  }
}

private func mimeType(_ filename: String) -> String {
  switch URL(fileURLWithPath: filename).pathExtension.lowercased() {
  case "png": return "image/png"
  case "gif": return "image/gif"
  default: return "image/jpeg"
  }
}

private func topViewController() -> UIViewController? {
  let root = UIApplication.shared.connectedScenes
    .compactMap { $0 as? UIWindowScene }
    .flatMap(\.windows)
    .first(where: \.isKeyWindow)?
    .rootViewController
  var top = root
  while let presented = top?.presentedViewController {
    top = presented
  }
  return top
}
