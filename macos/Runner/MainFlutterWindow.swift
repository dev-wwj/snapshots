import Cocoa
import FlutterMacOS
import Vision

class MainFlutterWindow: NSWindow {
  private var textChannel: FlutterMethodChannel?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)
    let registrar = flutterViewController.registrar(forPlugin: "SnapshotsText")
    let channel = FlutterMethodChannel(
      name: "snapshots/text",
      binaryMessenger: registrar.messenger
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
      binaryMessenger: registrar.messenger
    )
    share.setMethodCallHandler { call, result in
      let args = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "list":
        result(listShareTargets(args))
      case "share":
        let id = args["id"] as? String ?? ""
        result(performShareTarget(id: id, args: args))
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    super.awakeFromNib()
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

    guard let image = NSImage(data: data),
          let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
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

private func shareItems(from args: [String: Any]) -> [Any] {
  var items: [Any] = []
  if let paths = args["paths"] as? [String] {
    for path in paths where FileManager.default.fileExists(atPath: path) {
      items.append(URL(fileURLWithPath: path))
    }
  }
  if let text = args["text"] as? String {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    if !trimmed.isEmpty {
      items.append(trimmed)
    }
  }
  return items
}

private func sharingServiceId(_ service: NSSharingService) -> String {
  let text = String(describing: service)
  for marker in ["name: ", "name = ", "name="] {
    guard let range = text.range(of: marker) else { continue }
    let rest = text[range.upperBound...]
    let end = rest.firstIndex(where: { $0 == ">" || $0 == " " || $0 == "," || $0 == "}" }) ?? rest.endIndex
    let id = String(rest[..<end]).trimmingCharacters(in: .whitespacesAndNewlines)
    if !id.isEmpty { return id }
  }
  return service.title
}

private func shouldSkipShareService(id: String, title: String) -> Bool {
  let key = id.lowercased()
  let name = title.lowercased()
  let blocked = [
    "add-to-photos",
    "add-to-iphoto",
    "add-to-aperture",
    "set-desktop",
    "use-as-desktop",
    ".copy",
  ]
  if blocked.contains(where: { key.contains($0) }) { return true }
  return name == "copy" || name == "拷贝" || name == "复制"
}

private func sharingServiceIcon(_ image: NSImage?) -> FlutterStandardTypedData? {
  guard let image else { return nil }
  var rect = NSRect(origin: .zero, size: image.size)
  guard rect.width >= 1, rect.height >= 1,
        let cg = image.cgImage(forProposedRect: &rect, context: nil, hints: nil) else {
    return nil
  }
  let rep = NSBitmapImageRep(cgImage: cg)
  guard let png = rep.representation(using: .png, properties: [:]) else { return nil }
  return FlutterStandardTypedData(bytes: png)
}

private func listShareTargets(_ args: [String: Any]) -> [[String: Any]] {
  let items = shareItems(from: args)
  guard !items.isEmpty else { return [] }
  var seen = Set<String>()
  var targets: [[String: Any]] = []
  for service in NSSharingService.sharingServices(forItems: items) {
    let id = sharingServiceId(service)
    let title = service.title
    if title.isEmpty || seen.contains(id) || shouldSkipShareService(id: id, title: title) {
      continue
    }
    seen.insert(id)
    var entry: [String: Any] = ["id": id, "title": title]
    if let icon = sharingServiceIcon(service.image) {
      entry["icon"] = icon
    }
    targets.append(entry)
  }
  return targets
}

private func performShareTarget(id: String, args: [String: Any]) -> Bool {
  let items = shareItems(from: args)
  guard !items.isEmpty else { return false }
  guard let service = NSSharingService.sharingServices(forItems: items).first(where: {
    sharingServiceId($0) == id
  }) else {
    return false
  }
  return service.perform(withItems: items)
}
