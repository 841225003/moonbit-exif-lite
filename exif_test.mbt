///|
/// Blackbox tests for the public API.
///
/// The two fixtures below are synthetic JPEG files (SOI + APP1 Exif
/// segment + EOI) generated for this project. They describe a fictional
/// shot from a Sony ZV-E10 II: 1/250s, f/2.8, ISO 400, 16mm lens,
/// 6000x4000, taken 2026:12:25 10:29:58, GPS 31.2N 121.4667E.
/// One fixture stores the TIFF block little-endian ("II"), the other
/// big-endian ("MM"); both must parse to the same values.

///|
fn sample_jpeg_little_endian() -> Array[Int32] {
  [
    255, 216, 255, 225, 1, 248, 69, 120, 105, 102, 0, 0, 73, 73, 42, 0, 8, 0, 0,
    0, 7, 0, 15, 1, 2, 0, 5, 0, 0, 0, 70, 1, 0, 0, 16, 1, 2, 0, 14, 0, 0, 0, 76,
    1, 0, 0, 18, 1, 3, 0, 1, 0, 0, 0, 1, 0, 0, 0, 49, 1, 2, 0, 25, 0, 0, 0, 90, 1,
    0, 0, 50, 1, 2, 0, 20, 0, 0, 0, 116, 1, 0, 0, 105, 135, 4, 0, 1, 0, 0, 0, 98,
    0, 0, 0, 37, 136, 4, 0, 1, 0, 0, 0, 16, 1, 0, 0, 0, 0, 0, 0, 14, 0, 154, 130,
    5, 0, 1, 0, 0, 0, 136, 1, 0, 0, 157, 130, 5, 0, 1, 0, 0, 0, 144, 1, 0, 0, 34,
    136, 3, 0, 1, 0, 0, 0, 3, 0, 0, 0, 39, 136, 3, 0, 1, 0, 0, 0, 144, 1, 0, 0, 3,
    144, 2, 0, 20, 0, 0, 0, 152, 1, 0, 0, 7, 146, 3, 0, 1, 0, 0, 0, 5, 0, 0, 0, 9,
    146, 3, 0, 1, 0, 0, 0, 16, 0, 0, 0, 10, 146, 5, 0, 1, 0, 0, 0, 172, 1, 0, 0,
    1, 160, 3, 0, 1, 0, 0, 0, 1, 0, 0, 0, 2, 160, 4, 0, 1, 0, 0, 0, 112, 23, 0, 0,
    3, 160, 4, 0, 1, 0, 0, 0, 160, 15, 0, 0, 3, 164, 3, 0, 1, 0, 0, 0, 0, 0, 0, 0,
    5, 164, 3, 0, 1, 0, 0, 0, 24, 0, 0, 0, 52, 164, 2, 0, 12, 0, 0, 0, 180, 1, 0,
    0, 0, 0, 0, 0, 4, 0, 1, 0, 2, 0, 2, 0, 0, 0, 78, 0, 0, 0, 2, 0, 5, 0, 3, 0, 0,
    0, 192, 1, 0, 0, 3, 0, 2, 0, 2, 0, 0, 0, 69, 0, 0, 0, 4, 0, 5, 0, 3, 0, 0, 0,
    216, 1, 0, 0, 0, 0, 0, 0, 83, 79, 78, 89, 0, 0, 73, 76, 67, 69, 45, 90, 86, 45,
    69, 49, 48, 77, 50, 0, 109, 111, 111, 110, 98, 105, 116, 45, 101, 120, 105, 102,
    45, 108, 105, 116, 101, 32, 115, 97, 109, 112, 108, 101, 0, 0, 50, 48, 50, 54,
    58, 49, 50, 58, 50, 53, 32, 49, 48, 58, 51, 48, 58, 48, 48, 0, 1, 0, 0, 0, 250,
    0, 0, 0, 28, 0, 0, 0, 10, 0, 0, 0, 50, 48, 50, 54, 58, 49, 50, 58, 50, 53, 32,
    49, 48, 58, 50, 57, 58, 53, 56, 0, 16, 0, 0, 0, 1, 0, 0, 0, 69, 32, 49, 54, 109,
    109, 32, 70, 50, 46, 56, 0, 31, 0, 0, 0, 1, 0, 0, 0, 12, 0, 0, 0, 1, 0, 0, 0,
    0, 0, 0, 0, 1, 0, 0, 0, 121, 0, 0, 0, 1, 0, 0, 0, 28, 0, 0, 0, 1, 0, 0, 0, 0,
    0, 0, 0, 1, 0, 0, 0, 255, 217,
  ]
}

///|
fn sample_jpeg_big_endian() -> Array[Int32] {
  [
    255, 216, 255, 225, 1, 248, 69, 120, 105, 102, 0, 0, 77, 77, 0, 42, 0, 0, 0,
    8, 0, 7, 1, 15, 0, 2, 0, 0, 0, 5, 0, 0, 1, 70, 1, 16, 0, 2, 0, 0, 0, 14, 0, 0,
    1, 76, 1, 18, 0, 3, 0, 0, 0, 1, 0, 1, 0, 0, 1, 49, 0, 2, 0, 0, 0, 25, 0, 0, 1,
    90, 1, 50, 0, 2, 0, 0, 0, 20, 0, 0, 1, 116, 135, 105, 0, 4, 0, 0, 0, 1, 0, 0,
    0, 98, 136, 37, 0, 4, 0, 0, 0, 1, 0, 0, 1, 16, 0, 0, 0, 0, 0, 14, 130, 154, 0,
    5, 0, 0, 0, 1, 0, 0, 1, 136, 130, 157, 0, 5, 0, 0, 0, 1, 0, 0, 1, 144, 136, 34,
    0, 3, 0, 0, 0, 1, 0, 3, 0, 0, 136, 39, 0, 3, 0, 0, 0, 1, 1, 144, 0, 0, 144, 3,
    0, 2, 0, 0, 0, 20, 0, 0, 1, 152, 146, 7, 0, 3, 0, 0, 0, 1, 0, 5, 0, 0, 146, 9,
    0, 3, 0, 0, 0, 1, 0, 16, 0, 0, 146, 10, 0, 5, 0, 0, 0, 1, 0, 0, 1, 172, 160,
    1, 0, 3, 0, 0, 0, 1, 0, 1, 0, 0, 160, 2, 0, 4, 0, 0, 0, 1, 0, 0, 23, 112, 160,
    3, 0, 4, 0, 0, 0, 1, 0, 0, 15, 160, 164, 3, 0, 3, 0, 0, 0, 1, 0, 0, 0, 0, 164,
    5, 0, 3, 0, 0, 0, 1, 0, 24, 0, 0, 164, 52, 0, 2, 0, 0, 0, 12, 0, 0, 1, 180, 0,
    0, 0, 0, 0, 4, 0, 1, 0, 2, 0, 0, 0, 2, 78, 0, 0, 0, 0, 2, 0, 5, 0, 0, 0, 3, 0,
    0, 1, 192, 0, 3, 0, 2, 0, 0, 0, 2, 69, 0, 0, 0, 0, 4, 0, 5, 0, 0, 0, 3, 0, 0,
    1, 216, 0, 0, 0, 0, 83, 79, 78, 89, 0, 0, 73, 76, 67, 69, 45, 90, 86, 45, 69,
    49, 48, 77, 50, 0, 109, 111, 111, 110, 98, 105, 116, 45, 101, 120, 105, 102,
    45, 108, 105, 116, 101, 32, 115, 97, 109, 112, 108, 101, 0, 0, 50, 48, 50, 54,
    58, 49, 50, 58, 50, 53, 32, 49, 48, 58, 51, 48, 58, 48, 48, 0, 0, 0, 0, 1, 0,
    0, 0, 250, 0, 0, 0, 28, 0, 0, 0, 10, 50, 48, 50, 54, 58, 49, 50, 58, 50, 53,
    32, 49, 48, 58, 50, 57, 58, 53, 56, 0, 0, 0, 0, 16, 0, 0, 0, 1, 69, 32, 49, 54,
    109, 109, 32, 70, 50, 46, 56, 0, 0, 0, 0, 31, 0, 0, 0, 1, 0, 0, 0, 12, 0, 0,
    0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 121, 0, 0, 0, 1, 0, 0, 0, 28, 0, 0, 0,
    1, 0, 0, 0, 0, 0, 0, 0, 1, 255, 217,
  ]
}

///|
fn unwrap_info(
  result : Result[@moonbit-exif-lite.ExifInfo, String],
) -> @moonbit-exif-lite.ExifInfo raise {
  match result {
    Ok(info) => info
    Err(msg) => {
      assert_true(false, msg~)
      empty_info_for_test()
    }
  }
}

///|
fn empty_info_for_test() -> @moonbit-exif-lite.ExifInfo {
  // Only reached after a failed assertion above.
  match @moonbit-exif-lite.parse_exif(sample_jpeg_little_endian()) {
    Ok(info) => info
    Err(_) => abort("unreachable")
  }
}

///|
fn check_sample(info : @moonbit-exif-lite.ExifInfo) -> Unit raise {
  assert_eq(info.make, Some("SONY"))
  assert_eq(info.model, Some("ILCE-ZV-E10M2"))
  assert_eq(info.software, Some("moonbit-exif-lite sample"))
  assert_eq(info.orientation, Some(1))
  assert_eq(info.datetime, Some("2026:12:25 10:30:00"))
  assert_eq(info.datetime_original, Some("2026:12:25 10:29:58"))
  assert_eq(info.exposure_time, Some({ numerator: 1, denominator: 250, }))
  assert_eq(info.f_number, Some({ numerator: 28, denominator: 10, }))
  assert_eq(info.iso, Some(400))
  assert_eq(info.exposure_program, Some(3))
  assert_eq(info.metering_mode, Some(5))
  assert_eq(info.flash, Some(16))
  assert_eq(info.focal_length, Some({ numerator: 16, denominator: 1, }))
  assert_eq(info.focal_length_35mm, Some(24))
  assert_eq(info.lens_model, Some("E 16mm F2.8"))
  assert_eq(info.pixel_width, Some(6000))
  assert_eq(info.pixel_height, Some(4000))
  assert_eq(info.color_space, Some(1))
  assert_eq(info.white_balance, Some(0))
  assert_eq(info.gps_latitude_reference, Some("N"))
  assert_eq(info.gps_longitude_reference, Some("E"))
  let lat = info.latitude()
  let lon = info.longitude()
  assert_true(lat is Some(_))
  assert_true(lon is Some(_))
  match (lat, lon) {
    (Some(lat), Some(lon)) => {
      assert_true(lat > 31.19 && lat < 31.21)
      assert_true(lon > 121.46 && lon < 121.47)
    }
    _ => assert_true(false)
  }
}

///|
test "parses little-endian EXIF from JPEG" {
  check_sample(
    unwrap_info(@moonbit-exif-lite.parse_jpeg_exif(sample_jpeg_little_endian())),
  )
}

///|
test "parses big-endian EXIF from JPEG" {
  check_sample(
    unwrap_info(@moonbit-exif-lite.parse_jpeg_exif(sample_jpeg_big_endian())),
  )
}

///|
test "parse_exif dispatches on magic bytes" {
  check_sample(
    unwrap_info(@moonbit-exif-lite.parse_exif(sample_jpeg_little_endian())),
  )
}

///|
test "summary contains the headline fields" {
  let info = unwrap_info(
    @moonbit-exif-lite.parse_jpeg_exif(sample_jpeg_little_endian()),
  )
  let summary = info.summary()
  assert_true(summary.contains("Camera: SONY ILCE-ZV-E10M2"))
  assert_true(summary.contains("Exposure: 1/250s"))
  assert_true(summary.contains("Aperture: f/2.8"))
  assert_true(summary.contains("ISO: 400"))
  assert_true(summary.contains("Focal length: 16mm (24mm equiv.)"))
  assert_true(summary.contains("Dimensions: 6000 x 4000"))
  assert_true(summary.contains("Taken: 2026:12:25 10:29:58"))
}

///|
test "formatters" {
  assert_eq(
    @moonbit-exif-lite.format_exposure_time({ numerator: 1, denominator: 250, }),
    "1/250s",
  )
  assert_eq(
    @moonbit-exif-lite.format_exposure_time({
      numerator: 10,
      denominator: 2500,
    }),
    "1/250s",
  )
  assert_eq(
    @moonbit-exif-lite.format_exposure_time({ numerator: 2, denominator: 1, }),
    "2s",
  )
  assert_eq(
    @moonbit-exif-lite.format_exposure_time({ numerator: 1, denominator: 2, }),
    "1/2s",
  )
  assert_eq(
    @moonbit-exif-lite.format_f_number({ numerator: 28, denominator: 10, }),
    "f/2.8",
  )
  assert_eq(
    @moonbit-exif-lite.format_f_number({ numerator: 18, denominator: 10, }),
    "f/1.8",
  )
  assert_eq(
    @moonbit-exif-lite.format_f_number({ numerator: 8, denominator: 1, }),
    "f/8",
  )
  assert_eq(
    @moonbit-exif-lite.format_focal_length({ numerator: 35, denominator: 1, }),
    "35mm",
  )
  assert_eq(
    @moonbit-exif-lite.format_decimal({ numerator: 1, denominator: 3, }, 2),
    "0.33",
  )
  assert_eq(
    @moonbit-exif-lite.format_decimal({ numerator: 2, denominator: 3, }, 2),
    "0.67",
  )
  assert_eq(
    @moonbit-exif-lite.format_decimal({ numerator: -15, denominator: 10, }, 1),
    "-1.5",
  )
  assert_eq(
    @moonbit-exif-lite.format_decimal({ numerator: 1, denominator: 0, }, 1),
    "0",
  )
}

///|
test "rejects non-JPEG input" {
  assert_true(@moonbit-exif-lite.parse_jpeg_exif([]) is Err(_))
  assert_true(
    @moonbit-exif-lite.parse_jpeg_exif([0x89, 0x50, 0x4E, 0x47]) is Err(_),
  )
  assert_true(@moonbit-exif-lite.parse_exif([1, 2, 3, 4]) is Err(_))
}

///|
test "rejects JPEG without EXIF segment" {
  // SOI + EOI only.
  assert_true(
    @moonbit-exif-lite.parse_jpeg_exif([0xFF, 0xD8, 0xFF, 0xD9]) is Err(_),
  )
  // SOI + JFIF APP0 + EOI.
  let jfif = [
    0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46, 0x00, 0x01, 0x01,
    0x00, 0x00, 0x01, 0x00, 0x01, 0x00, 0x00, 0xFF, 0xD9,
  ]
  assert_true(@moonbit-exif-lite.parse_jpeg_exif(jfif) is Err(_))
}

///|
test "rejects truncated and corrupt EXIF" {
  let sample = sample_jpeg_little_endian()
  // Truncate in the middle of the APP1 segment.
  let truncated : Array[Int32] = []
  for i = 0; i < 100; i = i + 1 {
    truncated.push(sample[i])
  }
  assert_true(@moonbit-exif-lite.parse_jpeg_exif(truncated) is Err(_))
  // Corrupt the TIFF magic number (42) at TIFF offset 2.
  let corrupt = sample_jpeg_little_endian()
  corrupt[14] = 0xFF
  corrupt[15] = 0xFF
  assert_true(@moonbit-exif-lite.parse_jpeg_exif(corrupt) is Err(_))
  // Byte values outside 0..=255 are rejected.
  assert_true(@moonbit-exif-lite.parse_jpeg_exif([0xFF, 0xD8, 300]) is Err(_))
}

///|
test "skips XMP APP1 segment before EXIF" {
  // SOI + APP1 with an XMP signature + the sample's EXIF segment + EOI.
  let sample = sample_jpeg_little_endian()
  let data : Array[Int32] = [0xFF, 0xD8]
  // XMP APP1: length 0x0010, payload "http://ns.adobe" truncated sample.
  let xmp = [
    0xFF, 0xE1, 0x00, 0x10, 0x68, 0x74, 0x74, 0x70, 0x3A, 0x2F, 0x2F, 0x6E, 0x73,
    0x2E, 0x61, 0x64, 0x6F, 0x62,
  ]
  for i = 0; i < xmp.length(); i = i + 1 {
    data.push(xmp[i])
  }
  for i = 2; i < sample.length(); i = i + 1 {
    data.push(sample[i])
  }
  check_sample(unwrap_info(@moonbit-exif-lite.parse_jpeg_exif(data)))
}

///|
test "parses exposure bias, lens make, digitized time and GPS altitude" {
  // Synthetic little-endian TIFF (no JPEG wrapper): IFD0 with Make plus
  // Exif/GPS sub-IFD pointers; Exif carries ExposureBiasValue (-2/3 EV,
  // SRATIONAL), DateTimeDigitized and LensMake; GPS carries altitude
  // reference 0 and altitude 15/2 m.
  let data : Array[Int32] = [
    73, 73, 42, 0, 8, 0, 0, 0, 3, 0, 15, 1, 2, 0, 5, 0, 0, 0, 122, 0, 0, 0,
    105, 135, 4, 0, 1, 0, 0, 0, 50, 0, 0, 0, 37, 136, 4, 0, 1, 0, 0, 0, 92, 0,
    0, 0, 0, 0, 0, 0, 3, 0, 4, 146, 10, 0, 1, 0, 0, 0, 154, 0, 0, 0, 4, 144,
    2, 0, 20, 0, 0, 0, 134, 0, 0, 0, 51, 164, 2, 0, 5, 0, 0, 0, 128, 0, 0, 0,
    0, 0, 0, 0, 2, 0, 5, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 6, 0, 5, 0, 1, 0, 0,
    0, 162, 0, 0, 0, 0, 0, 0, 0, 83, 79, 78, 89, 0, 0, 83, 79, 78, 89, 0, 0,
    50, 48, 50, 54, 58, 49, 50, 58, 50, 53, 32, 49, 48, 58, 50, 57, 58, 53, 57,
    0, 254, 255, 255, 255, 3, 0, 0, 0, 15, 0, 0, 0, 2, 0, 0, 0,
  ]
  let info = unwrap_info(@moonbit-exif-lite.parse_tiff_exif(data))
  assert_eq(info.make, Some("SONY"))
  assert_eq(info.exposure_bias, Some({ numerator: -2, denominator: 3, }))
  assert_eq(info.datetime_digitized, Some("2026:12:25 10:29:59"))
  assert_eq(info.lens_make, Some("SONY"))
  assert_eq(info.gps_altitude_reference, Some(0))
  assert_eq(info.gps_altitude, Some({ numerator: 15, denominator: 2, }))
}
