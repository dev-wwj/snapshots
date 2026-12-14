#include "text_ocr.h"

#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include <windows.h>

#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Globalization.h>
#include <winrt/Windows.Graphics.Imaging.h>
#include <winrt/Windows.Media.Ocr.h>
#include <winrt/Windows.Storage.Streams.h>

#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

namespace {

using winrt::Windows::Globalization::Language;
using winrt::Windows::Graphics::Imaging::BitmapAlphaMode;
using winrt::Windows::Graphics::Imaging::BitmapDecoder;
using winrt::Windows::Graphics::Imaging::BitmapPixelFormat;
using winrt::Windows::Media::Ocr::OcrEngine;
using winrt::Windows::Storage::Streams::DataWriter;
using winrt::Windows::Storage::Streams::InMemoryRandomAccessStream;

std::string WideToUtf8(std::wstring const& wide) {
  if (wide.empty()) {
    return {};
  }
  int const size = WideCharToMultiByte(CP_UTF8, 0, wide.c_str(),
                                       static_cast<int>(wide.size()), nullptr,
                                       0, nullptr, nullptr);
  std::string utf8(size, '\0');
  WideCharToMultiByte(CP_UTF8, 0, wide.c_str(), static_cast<int>(wide.size()),
                      utf8.data(), size, nullptr, nullptr);
  return utf8;
}

void EnsureApartment() {
  static std::once_flag once;
  std::call_once(once, [] {
    try {
      winrt::init_apartment(winrt::apartment_type::multi_threaded);
    } catch (winrt::hresult_error const&) {
    }
  });
}

flutter::EncodableList Recognize(std::vector<uint8_t> const& bytes) {
  EnsureApartment();
  Language const language{L"zh-Hans"};
  if (!OcrEngine::IsLanguageSupported(language)) {
    throw winrt::hresult_error(
        E_FAIL, L"Simplified Chinese OCR language pack is not installed");
  }
  auto const engine = OcrEngine::TryCreateFromLanguage(language);
  if (!engine) {
    throw winrt::hresult_error(E_FAIL, L"Windows OCR is unavailable");
  }

  InMemoryRandomAccessStream stream;
  DataWriter writer{stream};
  writer.WriteBytes(bytes);
  writer.StoreAsync().get();
  writer.DetachStream();
  stream.Seek(0);

  auto const decoder = BitmapDecoder::CreateAsync(stream).get();
  auto const bitmap =
      decoder
          .GetSoftwareBitmapAsync(BitmapPixelFormat::Bgra8,
                                  BitmapAlphaMode::Premultiplied)
          .get();
  auto const recognized = engine.RecognizeAsync(bitmap).get();

  flutter::EncodableList lines;
  for (auto const& line : recognized.Lines()) {
    lines.emplace_back(WideToUtf8(std::wstring(line.Text())));
  }
  return lines;
}

}  // namespace

void RegisterTextChannel(
    flutter::BinaryMessenger* messenger,
    std::function<void(std::function<void()>)> post_to_platform) {
  auto channel =
      std::make_shared<flutter::MethodChannel<flutter::EncodableValue>>(
          messenger, "snapshots/text",
          &flutter::StandardMethodCodec::GetInstance());
  channel->SetMethodCallHandler(
      [channel, post_to_platform](
          flutter::MethodCall<flutter::EncodableValue> const& call,
          std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
              result) {
        if (call.method_name() != "recognize") {
          result->NotImplemented();
          return;
        }
        auto const* bytes = std::get_if<std::vector<uint8_t>>(call.arguments());
        if (bytes == nullptr) {
          result->Error("ocr", "missing image");
          return;
        }
        auto shared = std::shared_ptr<
            flutter::MethodResult<flutter::EncodableValue>>(std::move(result));
        std::thread([copy = *bytes, shared, post_to_platform] {
          try {
            auto lines = Recognize(copy);
            post_to_platform([shared, lines = std::move(lines)]() mutable {
              shared->Success(flutter::EncodableValue(std::move(lines)));
            });
          } catch (winrt::hresult_error const& error) {
            auto message = WideToUtf8(std::wstring(error.message()));
            post_to_platform([shared, message = std::move(message)]() {
              shared->Error("unavailable", message);
            });
          } catch (...) {
            post_to_platform([shared] {
              shared->Error("unavailable", "Windows OCR failed");
            });
          }
        }).detach();
      });
}
