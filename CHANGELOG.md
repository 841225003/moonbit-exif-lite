# Changelog

## 0.2.0

- 新增字段：`datetime_digitized`（0x9004）、`exposure_bias`（0x9204，SRATIONAL）、
  `lens_make`（0xA433）、`gps_altitude_reference`（GPS 0x0005）、
  `gps_altitude`（GPS 0x0006）。
- 新增合成 TIFF 测试覆盖上述字段，测试总数 9 → 10。

## 0.1.0

- 首个版本：纯 MoonBit JPEG/TIFF EXIF 解析，IFD0 / Exif / GPS 子 IFD，
  大小端两种字节序，摄影友好的格式化函数，9 个测试。
