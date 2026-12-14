/// Which bitmap was sent to the text engine; OCR line boxes are normalized to it.
enum OcrImageSpace {
  fullPhoto,
  warpedQuad,
  axisAlignedCrop,
}