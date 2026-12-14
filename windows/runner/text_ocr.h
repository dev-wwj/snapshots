#ifndef RUNNER_TEXT_OCR_H_
#define RUNNER_TEXT_OCR_H_

#include <flutter/binary_messenger.h>

#include <functional>

void RegisterTextChannel(
    flutter::BinaryMessenger* messenger,
    std::function<void(std::function<void()>)> post_to_platform);

#endif  // RUNNER_TEXT_OCR_H_
