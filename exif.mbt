///|
/// moonbit-exif-lite: a pure MoonBit EXIF parser for JPEG and TIFF data.
///
/// The input is the raw file content as an array of byte values
/// (each element in `0..=255`). The parser walks the JPEG segment
/// structure to find the APP1 `Exif\0\0` segment, then parses the
/// embedded TIFF structure: byte order (little `II` / big `MM`),
/// IFD0, the Exif sub-IFD and the GPS sub-IFD. Every read is bounds
/// checked against the containing segment, so malformed or truncated
/// input returns `Err(...)` instead of crashing.

///|
/// A rational number as stored in EXIF (e.g. exposure time `1/250`,
/// f-number `28/10`). The raw numerator/denominator are preserved so
/// callers can format them exactly, without floating point noise.
#derive(Eq, Debug)
pub(all) struct Rational {
  numerator : Int32
  denominator : Int32
}

///|
/// Convert a rational to a `Double`. Returns `0.0` for a zero denominator.
pub fn Rational::to_double(self : Rational) -> Double {
  if self.denominator == 0 {
    0.0
  } else {
    self.numerator.to_double() / self.denominator.to_double()
  }
}

///|
/// The EXIF fields extracted by this library. Every field is optional:
/// a field is `None` when the corresponding tag is absent or unreadable.
pub(all) struct ExifInfo {
  /// Camera manufacturer, e.g. `"SONY"` (tag 0x010F).
  mut make : String?
  /// Camera model, e.g. `"ILCE-ZV-E10M2"` (tag 0x0110).
  mut model : String?
  /// Software that produced the image (tag 0x0131).
  mut software : String?
  /// Image orientation 1..8 (tag 0x0112).
  mut orientation : Int32?
  /// File change date/time `"YYYY:MM:DD HH:MM:SS"` (tag 0x0132).
  mut datetime : String?
  /// Original capture date/time (Exif tag 0x9003).
  mut datetime_original : String?
  /// Digitization date/time (Exif tag 0x9004).
  mut datetime_digitized : String?
  /// Exposure bias in EV as a signed rational, e.g. `-2/3` (tag 0x9204).
  mut exposure_bias : Rational?
  /// Exposure time in seconds as a rational, e.g. `1/250` (tag 0x829A).
  mut exposure_time : Rational?
  /// F-number as a rational, e.g. `28/10` for f/2.8 (tag 0x829D).
  mut f_number : Rational?
  /// ISO speed rating (tag 0x8827).
  mut iso : Int32?
  /// Exposure program (tag 0x8822).
  mut exposure_program : Int32?
  /// Metering mode (tag 0x9207).
  mut metering_mode : Int32?
  /// Flash status bitmask (tag 0x9209).
  mut flash : Int32?
  /// Focal length in millimetres as a rational (tag 0x920A).
  mut focal_length : Rational?
  /// 35mm-equivalent focal length in millimetres (tag 0xA405).
  mut focal_length_35mm : Int32?
  /// Lens manufacturer (tag 0xA433).
  mut lens_make : String?
  /// Lens model name (tag 0xA434).
  mut lens_model : String?
  /// Pixel width of the image (tag 0xA002).
  mut pixel_width : Int32?
  /// Pixel height of the image (tag 0xA003).
  mut pixel_height : Int32?
  /// Color space, 1 = sRGB (tag 0xA001).
  mut color_space : Int32?
  /// White balance, 0 = auto, 1 = manual (tag 0xA403).
  mut white_balance : Int32?
  /// GPS latitude reference, `"N"` or `"S"` (GPS tag 0x0001).
  mut gps_latitude_reference : String?
  /// GPS latitude as degrees/minutes/seconds rationals (GPS tag 0x0002).
  mut gps_latitude : Array[Rational]?
  /// GPS longitude reference, `"E"` or `"W"` (GPS tag 0x0003).
  mut gps_longitude_reference : String?
  /// GPS longitude as degrees/minutes/seconds rationals (GPS tag 0x0004).
  mut gps_longitude : Array[Rational]?
  /// GPS altitude reference: 0 = above sea level, 1 = below (GPS tag 0x0005).
  mut gps_altitude_reference : Int32?
  /// GPS altitude in metres as a rational (GPS tag 0x0006).
  mut gps_altitude : Rational?
}

///|
fn empty_info() -> ExifInfo {
  {
    make: None,
    model: None,
    software: None,
    orientation: None,
    datetime: None,
    datetime_original: None,
    datetime_digitized: None,
    exposure_bias: None,
    exposure_time: None,
    f_number: None,
    iso: None,
    exposure_program: None,
    metering_mode: None,
    flash: None,
    focal_length: None,
    focal_length_35mm: None,
    lens_make: None,
    lens_model: None,
    pixel_width: None,
    pixel_height: None,
    color_space: None,
    white_balance: None,
    gps_latitude_reference: None,
    gps_latitude: None,
    gps_longitude_reference: None,
    gps_longitude: None,
    gps_altitude_reference: None,
    gps_altitude: None,
  }
}

///|
fn abs32(x : Int32) -> Int32 {
  if x < 0 {
    -x
  } else {
    x
  }
}

///|
fn gcd32(a : Int32, b : Int32) -> Int32 {
  let mut x = abs32(a)
  let mut y = abs32(b)
  while y != 0 {
    let t = x % y
    x = y
    y = t
  }
  if x == 0 {
    1
  } else {
    x
  }
}

///|
/// Format a rational as a decimal string with the given number of
/// fractional digits, using integer arithmetic only (round half up).
/// Trailing zeros in the fraction are trimmed, so `28/10` with
/// `places = 1` becomes `"2.8"` and `16/1` becomes `"16"`.
pub fn format_decimal(r : Rational, places : Int32) -> String {
  if r.denominator == 0 {
    return "0"
  }
  let negative = (r.numerator < 0) != (r.denominator < 0)
  let num = abs32(r.numerator).to_int64()
  let den = abs32(r.denominator).to_int64()
  let mut scale : Int64 = 1L
  for _i = 0; _i < places; _i = _i + 1 {
    scale = scale * 10L
  }
  // scaled = round(num / den * scale)
  let scaled = (num * scale * 2L + den) / (den * 2L)
  let int_part = scaled / scale
  let mut frac_part = scaled % scale
  let mut result = if negative && scaled != 0L { "-" } else { "" }
  result = result + int_part.to_string()
  if places > 0 && frac_part != 0L {
    let mut frac = ""
    let mut divisor = scale / 10L
    while divisor >= 1L {
      let digit = frac_part / divisor
      frac = frac + digit.to_string()
      frac_part = frac_part % divisor
      divisor = divisor / 10L
    }
    // trim trailing zeros
    let mut end = frac.length()
    while end > 0 && frac[end - 1] == 48 { // '0'
      end = end - 1
    }
    if end > 0 {
      result = result + "." + frac[0:end].to_owned()
    }
  }
  result
}

///|
/// Format an exposure time the way photographers write it:
/// `1/250s` for fast shutter speeds, `2s` / `0.5s` for slow ones.
pub fn format_exposure_time(r : Rational) -> String {
  if r.denominator == 0 || r.numerator == 0 {
    return "0s"
  }
  let g = gcd32(r.numerator, r.denominator)
  let num = r.numerator / g
  let den = r.denominator / g
  if num == 1 && den > 1 {
    "1/\{den}s"
  } else if den == 1 {
    "\{num}s"
  } else if num < den {
    "1/\{format_decimal({ numerator: den, denominator: num }, 0)}s"
  } else {
    format_decimal(r, 1) + "s"
  }
}

///|
/// Format an f-number, e.g. `f/2.8`.
pub fn format_f_number(r : Rational) -> String {
  "f/" + format_decimal(r, 1)
}

///|
/// Format a focal length, e.g. `16mm`.
pub fn format_focal_length(r : Rational) -> String {
  format_decimal(r, 1) + "mm"
}

///|
fn gps_decimal(parts : Array[Rational], reference : String?) -> Double {
  let mut value = 0.0
  if parts.length() > 0 {
    value = value + parts[0].to_double()
  }
  if parts.length() > 1 {
    value = value + parts[1].to_double() / 60.0
  }
  if parts.length() > 2 {
    value = value + parts[2].to_double() / 3600.0
  }
  match reference {
    Some("S") | Some("W") => -value
    _ => value
  }
}

///|
/// GPS latitude in decimal degrees (negative for southern hemisphere),
/// or `None` when the photo has no GPS latitude.
pub fn ExifInfo::latitude(self : ExifInfo) -> Double? {
  match self.gps_latitude {
    Some(parts) => Some(gps_decimal(parts, self.gps_latitude_reference))
    None => None
  }
}

///|
/// GPS longitude in decimal degrees (negative for western hemisphere),
/// or `None` when the photo has no GPS longitude.
pub fn ExifInfo::longitude(self : ExifInfo) -> Double? {
  match self.gps_longitude {
    Some(parts) => Some(gps_decimal(parts, self.gps_longitude_reference))
    None => None
  }
}

///|
/// A human-readable multi-line summary of the fields that are present,
/// one `Label: value` pair per line. This is what the demo program prints.
pub fn ExifInfo::summary(self : ExifInfo) -> String {
  let lines : Array[String] = []
  match (self.make, self.model) {
    (Some(make), Some(model)) => lines.push("Camera: \{make} \{model}")
    (Some(make), None) => lines.push("Camera: \{make}")
    (None, Some(model)) => lines.push("Camera: \{model}")
    (None, None) => ()
  }
  match self.lens_model {
    Some(lens) => lines.push("Lens: \{lens}")
    None => ()
  }
  match self.exposure_time {
    Some(t) => lines.push("Exposure: \{format_exposure_time(t)}")
    None => ()
  }
  match self.f_number {
    Some(f) => lines.push("Aperture: \{format_f_number(f)}")
    None => ()
  }
  match self.iso {
    Some(iso) => lines.push("ISO: \{iso}")
    None => ()
  }
  match self.focal_length {
    Some(fl) =>
      match self.focal_length_35mm {
        Some(eq) =>
          lines.push(
            "Focal length: \{format_focal_length(fl)} (\{eq}mm equiv.)",
          )
        None => lines.push("Focal length: \{format_focal_length(fl)}")
      }
    None => ()
  }
  match (self.pixel_width, self.pixel_height) {
    (Some(w), Some(h)) => lines.push("Dimensions: \{w} x \{h}")
    _ => ()
  }
  match self.datetime_original {
    Some(dt) => lines.push("Taken: \{dt}")
    None =>
      match self.datetime {
        Some(dt) => lines.push("Taken: \{dt}")
        None => ()
      }
  }
  match (self.latitude(), self.longitude()) {
    (Some(lat), Some(lon)) => lines.push("GPS: \{lat}, \{lon}")
    _ => ()
  }
  let mut out = ""
  for i = 0; i < lines.length(); i = i + 1 {
    if i > 0 {
      out = out + "\n"
    }
    out = out + lines[i]
  }
  out
}

///|
/// Internal view of a TIFF block inside the input bytes.
/// `base` is where the TIFF header starts, `end` bounds every read.
priv struct Tiff {
  data : Array[Int32]
  base : Int32
  end : Int32
  little : Bool
}

///|
fn Tiff::u8(self : Tiff, offset : Int32) -> Int32? {
  let pos = self.base + offset
  if offset < 0 || pos < self.base || pos >= self.end {
    None
  } else {
    Some(self.data[pos])
  }
}

///|
fn Tiff::u16(self : Tiff, offset : Int32) -> Int32? {
  match (self.u8(offset), self.u8(offset + 1)) {
    (Some(a), Some(b)) =>
      if self.little {
        Some(a + b * 256)
      } else {
        Some(a * 256 + b)
      }
    _ => None
  }
}

///|
fn Tiff::u32(self : Tiff, offset : Int32) -> Int64? {
  match (self.u16(offset), self.u16(offset + 2)) {
    (Some(a), Some(b)) =>
      if self.little {
        Some(a.to_int64() + b.to_int64() * 65536L)
      } else {
        Some(a.to_int64() * 65536L + b.to_int64())
      }
    _ => None
  }
}

///|
fn Tiff::i32(self : Tiff, offset : Int32) -> Int32? {
  match self.u32(offset) {
    Some(v) =>
      if v >= 2147483648L {
        Some((v - 4294967296L).to_int())
      } else {
        Some(v.to_int())
      }
    None => None
  }
}

///|
/// Size in bytes of one value of a TIFF field type, 0 for unknown types.
fn type_size(field_type : Int32) -> Int32 {
  match field_type {
    1 | 2 | 6 | 7 => 1 // BYTE, ASCII, SBYTE, UNDEFINED
    3 | 8 => 2 // SHORT, SSHORT
    4 | 9 | 11 => 4 // LONG, SLONG, FLOAT
    5 | 10 | 12 => 8 // RATIONAL, SRATIONAL, DOUBLE
    _ => 0
  }
}

///|
/// Decode an ASCII field, stopping at the first NUL and trimming
/// trailing spaces. Non-printable bytes are replaced with `?`.
fn Tiff::ascii(self : Tiff, offset : Int32, count : Int32) -> String? {
  let mut out = ""
  let mut i = 0
  let mut ok = true
  while i < count && ok {
    match self.u8(offset + i) {
      Some(0) => i = count
      Some(b) => {
        if b >= 32 && b < 127 {
          out = out + b.unsafe_to_char().to_string()
        } else {
          out = out + "?"
        }
        i = i + 1
      }
      None => ok = false
    }
  }
  if !ok {
    return None
  }
  let mut end = out.length()
  while end > 0 && out[end - 1] == 32 { // trailing space
    end = end - 1
  }
  Some(out[0:end].to_owned())
}

///|
/// Read the first integer value of a field (BYTE/SHORT/LONG/SLONG).
fn Tiff::int_value(self : Tiff, offset : Int32, field_type : Int32) -> Int32? {
  match field_type {
    1 | 6 | 7 => self.u8(offset)
    3 => self.u16(offset)
    8 =>
      match self.u16(offset) {
        Some(v) => if v >= 32768 { Some(v - 65536) } else { Some(v) }
        None => None
      }
    4 =>
      match self.u32(offset) {
        Some(v) => if v <= 2147483647L { Some(v.to_int()) } else { None }
        None => None
      }
    9 => self.i32(offset)
    _ => None
  }
}

///|
/// Read one RATIONAL / SRATIONAL value at `offset`.
fn Tiff::rational_at(
  self : Tiff,
  offset : Int32,
  field_type : Int32,
) -> Rational? {
  if field_type == 5 {
    match (self.u32(offset), self.u32(offset + 4)) {
      (Some(n), Some(d)) =>
        if n <= 2147483647L && d <= 2147483647L && d != 0L {
          Some({ numerator: n.to_int(), denominator: d.to_int(), })
        } else {
          None
        }
      _ => None
    }
  } else if field_type == 10 {
    match (self.i32(offset), self.i32(offset + 4)) {
      (Some(n), Some(d)) =>
        if d != 0 {
          Some({ numerator: n, denominator: d, })
        } else {
          None
        }
      _ => None
    }
  } else {
    None
  }
}

///|
/// Read up to `count` rationals (used for GPS coordinates).
fn Tiff::rationals(
  self : Tiff,
  offset : Int32,
  field_type : Int32,
  count : Int32,
) -> Array[Rational]? {
  let out : Array[Rational] = []
  let mut i = 0
  let mut ok = true
  while i < count && ok {
    match self.rational_at(offset + i * 8, field_type) {
      Some(r) => {
        out.push(r)
        i = i + 1
      }
      None => ok = false
    }
  }
  if ok && out.length() > 0 {
    Some(out)
  } else {
    None
  }
}

///|
/// Which IFD a tag belongs to: 0 = IFD0, 1 = Exif, 2 = GPS.
fn apply_tag(
  info : ExifInfo,
  tiff : Tiff,
  kind : Int32,
  tag : Int32,
  field_type : Int32,
  count : Int32,
  value_offset : Int32,
) -> (Int32?, Int32?) {
  let mut exif_ptr : Int32? = None
  let mut gps_ptr : Int32? = None
  if kind == 0 {
    match tag {
      0x010F => info.make = tiff.ascii(value_offset, count)
      0x0110 => info.model = tiff.ascii(value_offset, count)
      0x0112 => info.orientation = tiff.int_value(value_offset, field_type)
      0x0131 => info.software = tiff.ascii(value_offset, count)
      0x0132 => info.datetime = tiff.ascii(value_offset, count)
      0x8769 =>
        exif_ptr = match tiff.u32(value_offset) {
          Some(v) => if v <= 2147483647L { Some(v.to_int()) } else { None }
          None => None
        }
      0x8825 =>
        gps_ptr = match tiff.u32(value_offset) {
          Some(v) => if v <= 2147483647L { Some(v.to_int()) } else { None }
          None => None
        }
      _ => ()
    }
  } else if kind == 1 {
    match tag {
      0x829A => info.exposure_time = tiff.rational_at(value_offset, field_type)
      0x829D => info.f_number = tiff.rational_at(value_offset, field_type)
      0x8822 => info.exposure_program = tiff.int_value(value_offset, field_type)
      0x8827 => info.iso = tiff.int_value(value_offset, field_type)
      0x9003 => info.datetime_original = tiff.ascii(value_offset, count)
      0x9004 => info.datetime_digitized = tiff.ascii(value_offset, count)
      0x9204 => info.exposure_bias = tiff.rational_at(value_offset, field_type)
      0x9207 => info.metering_mode = tiff.int_value(value_offset, field_type)
      0x9209 => info.flash = tiff.int_value(value_offset, field_type)
      0x920A => info.focal_length = tiff.rational_at(value_offset, field_type)
      0xA001 => info.color_space = tiff.int_value(value_offset, field_type)
      0xA002 => info.pixel_width = tiff.int_value(value_offset, field_type)
      0xA003 => info.pixel_height = tiff.int_value(value_offset, field_type)
      0xA403 => info.white_balance = tiff.int_value(value_offset, field_type)
      0xA405 =>
        info.focal_length_35mm = tiff.int_value(value_offset, field_type)
      0xA433 => info.lens_make = tiff.ascii(value_offset, count)
      0xA434 => info.lens_model = tiff.ascii(value_offset, count)
      _ => ()
    }
  } else {
    match tag {
      0x0001 => info.gps_latitude_reference = tiff.ascii(value_offset, count)
      0x0002 =>
        info.gps_latitude = tiff.rationals(value_offset, field_type, count)
      0x0003 => info.gps_longitude_reference = tiff.ascii(value_offset, count)
      0x0004 =>
        info.gps_longitude = tiff.rationals(value_offset, field_type, count)
      0x0005 =>
        info.gps_altitude_reference = tiff.int_value(value_offset, field_type)
      0x0006 => info.gps_altitude = tiff.rational_at(value_offset, field_type)
      _ => ()
    }
  }
  (exif_ptr, gps_ptr)
}

///|
/// Parse one IFD at `offset` (relative to the TIFF header).
/// Returns the Exif/GPS sub-IFD offsets found in it, if any.
fn parse_ifd(
  info : ExifInfo,
  tiff : Tiff,
  offset : Int32,
  kind : Int32,
) -> Result[(Int32?, Int32?), String] {
  let entry_count = match tiff.u16(offset) {
    Some(n) => n
    None => return Err("truncated IFD at offset \{offset}")
  }
  // Sanity cap: real cameras write a few dozen entries per IFD.
  if entry_count > 512 {
    return Err("implausible IFD entry count \{entry_count}")
  }
  let mut exif_ptr : Int32? = None
  let mut gps_ptr : Int32? = None
  for i = 0; i < entry_count; i = i + 1 {
    let entry = offset + 2 + i * 12
    let tag = tiff.u16(entry)
    let field_type = tiff.u16(entry + 2)
    let count = tiff.u32(entry + 4)
    match (tag, field_type, count) {
      (Some(tag), Some(field_type), Some(count)) => {
        let size = type_size(field_type)
        if size > 0 && count <= 1048576L {
          let total = size.to_int64() * count
          // Values of at most 4 bytes are stored inline in the entry;
          // larger values live at the offset stored in the entry.
          let value_offset : Int32? = if total <= 4L {
            Some(entry + 8)
          } else {
            match tiff.u32(entry + 8) {
              Some(v) => if v <= 2147483647L { Some(v.to_int()) } else { None }
              None => None
            }
          }
          match value_offset {
            Some(vo) => {
              let (e, g) = apply_tag(
                info,
                tiff,
                kind,
                tag,
                field_type,
                count.to_int(),
                vo,
              )
              if e is Some(_) {
                exif_ptr = e
              }
              if g is Some(_) {
                gps_ptr = g
              }
            }
            None => ()
          }
        }
      }
      _ => return Err("truncated IFD entry \{i} at offset \{offset}")
    }
  }
  Ok((exif_ptr, gps_ptr))
}

///|
/// Parse a TIFF block that starts at `base` and ends at `end`
/// (exclusive) inside `data`.
fn parse_tiff_block(
  data : Array[Int32],
  base : Int32,
  end : Int32,
) -> Result[ExifInfo, String] {
  if end - base < 8 {
    return Err("TIFF block too short")
  }
  let little = if data[base] == 0x49 && data[base + 1] == 0x49 {
    true // "II"
  } else if data[base] == 0x4D && data[base + 1] == 0x4D {
    false // "MM"
  } else {
    return Err("not a TIFF block: bad byte-order mark")
  }
  let tiff : Tiff = { data, base, end, little, }
  match tiff.u16(2) {
    Some(42) => ()
    _ => return Err("not a TIFF block: bad magic number")
  }
  let ifd0_offset = match tiff.u32(4) {
    Some(v) =>
      if v <= 2147483647L {
        v.to_int()
      } else {
        return Err("IFD0 offset out of range")
      }
    None => return Err("truncated TIFF header")
  }
  let info = empty_info()
  let (exif_ptr, gps_ptr) = match parse_ifd(info, tiff, ifd0_offset, 0) {
    Ok(pair) => pair
    Err(msg) => return Err(msg)
  }
  match exif_ptr {
    Some(offset) =>
      match parse_ifd(info, tiff, offset, 1) {
        Ok(_) => ()
        Err(msg) => return Err(msg)
      }
    None => ()
  }
  match gps_ptr {
    Some(offset) =>
      match parse_ifd(info, tiff, offset, 2) {
        Ok(_) => ()
        Err(msg) => return Err(msg)
      }
    None => ()
  }
  Ok(info)
}

///|
fn validate_bytes(data : Array[Int32]) -> Result[Unit, String] {
  for i = 0; i < data.length(); i = i + 1 {
    if data[i] < 0 || data[i] > 255 {
      return Err("byte value out of range at index \{i}: \{data[i]}")
    }
  }
  Ok(())
}

///|
/// Parse EXIF from a whole JPEG file. Scans the JPEG segments for the
/// APP1 `Exif\0\0` segment (skipping JFIF/XMP and other segments) and
/// parses the TIFF structure inside it.
pub fn parse_jpeg_exif(data : Array[Int32]) -> Result[ExifInfo, String] {
  match validate_bytes(data) {
    Ok(_) => ()
    Err(msg) => return Err(msg)
  }
  if data.length() < 4 || data[0] != 0xFF || data[1] != 0xD8 {
    return Err("not a JPEG file: missing SOI marker")
  }
  let mut pos = 2
  while pos + 4 <= data.length() {
    if data[pos] != 0xFF {
      return Err("corrupt JPEG: expected marker at offset \{pos}")
    }
    // Skip padding 0xFF bytes before the marker code.
    let mut marker_pos = pos + 1
    while marker_pos < data.length() && data[marker_pos] == 0xFF {
      marker_pos = marker_pos + 1
    }
    if marker_pos >= data.length() {
      break
    }
    let marker = data[marker_pos]
    if marker == 0xD9 || marker == 0xDA {
      break // EOI or SOS: metadata segments are over
    }
    if marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7) {
      pos = marker_pos + 1 // standalone marker, no length field
      continue
    }
    if marker_pos + 3 > data.length() {
      return Err("truncated JPEG segment at offset \{pos}")
    }
    let length = data[marker_pos + 1] * 256 + data[marker_pos + 2]
    if length < 2 {
      return Err("corrupt JPEG: bad segment length at offset \{pos}")
    }
    let segment_start = marker_pos + 3
    let segment_end = marker_pos + 1 + length
    if segment_end > data.length() {
      return Err("truncated JPEG segment at offset \{pos}")
    }
    if marker == 0xE1 && length >= 8 {
      // APP1: check for the "Exif\0\0" signature (XMP uses APP1 too).
      if data[segment_start] == 0x45 && // E
        data[segment_start + 1] == 0x78 && // x
        data[segment_start + 2] == 0x69 && // i
        data[segment_start + 3] == 0x66 && // f
        data[segment_start + 4] == 0 &&
        data[segment_start + 5] == 0 {
        return parse_tiff_block(data, segment_start + 6, segment_end)
      }
    }
    pos = segment_end
  }
  Err("no EXIF segment found in JPEG")
}

///|
/// Parse EXIF from a raw TIFF file (the TIFF header is at offset 0).
pub fn parse_tiff_exif(data : Array[Int32]) -> Result[ExifInfo, String] {
  match validate_bytes(data) {
    Ok(_) => ()
    Err(msg) => return Err(msg)
  }
  parse_tiff_block(data, 0, data.length())
}

///|
/// Parse EXIF from either a JPEG or a TIFF file, detected by magic bytes.
pub fn parse_exif(data : Array[Int32]) -> Result[ExifInfo, String] {
  if data.length() >= 2 && data[0] == 0xFF && data[1] == 0xD8 {
    parse_jpeg_exif(data)
  } else {
    parse_tiff_exif(data)
  }
}
