# moonbit-exif-lite

纯 MoonBit 实现的 JPEG / TIFF EXIF 解析库，无第三方依赖。输入照片文件的原始字节，输出相机品牌与型号、镜头、光圈、快门、ISO、焦距、拍摄时间、像素尺寸和 GPS 坐标等常用拍摄参数。

A pure MoonBit EXIF parser for JPEG and TIFF data, with no third-party dependencies.

## 功能

- 扫描 JPEG 段结构，定位 APP1 `Exif\0\0` 段（自动跳过 JFIF、XMP 等其他段）
- 解析 TIFF 结构：小端（`II`）与大端（`MM`）两种字节序
- 遍历 IFD0、Exif 子 IFD、GPS 子 IFD
- 支持 ASCII、SHORT、LONG、RATIONAL、SRATIONAL 等字段类型，含内联值与偏移值两种存储方式
- 提取字段：品牌、型号、软件、方向、拍摄/数字化时间、曝光时间、光圈值、曝光补偿、ISO、曝光程序、测光模式、闪光灯、焦距、等效焦距、镜头品牌与型号、像素宽高、色彩空间、白平衡、GPS 经纬度与海拔
- 摄影友好的格式化：`1/250s`、`f/2.8`、`16mm`，小数格式化只用整数运算，避免浮点误差
- GPS 度分秒自动换算为十进制经纬度
- 全部读取做边界检查，损坏或截断的文件返回 `Err(...)`，不会崩溃

## 用法

```moonbit nocheck
match @lib.parse_jpeg_exif(photo_bytes) {
  Ok(info) => println(info.summary())
  Err(msg) => println("parse failed: \{msg}")
}
```

入口函数：

| 函数 | 说明 |
| --- | --- |
| `parse_jpeg_exif(data)` | 解析 JPEG 文件字节 |
| `parse_tiff_exif(data)` | 解析原始 TIFF 文件字节 |
| `parse_exif(data)` | 按魔数自动分发 JPEG / TIFF |

`data` 是 `Array[Int32]`，每个元素为一个字节值（0–255）。库本身不做 IO，读文件由调用方负责，这样同一份代码可以在 Wasm、原生和 JS 目标上运行。

解析结果 `ExifInfo` 的每个字段都是 `Option`，照片里没有的标签为 `None`。曝光时间、光圈、焦距以 `Rational`（分子/分母）原样保留，可用 `format_exposure_time`、`format_f_number`、`format_focal_length` 格式化，或用 `Rational::to_double` 转成浮点数。`info.latitude()` / `info.longitude()` 返回十进制 GPS 坐标。

## 运行演示

```bash
moon run cmd/main
```

演示程序解析一段内置的合成 JPEG（虚构的 Sony ZV-E10 II 拍摄参数），输出：

```text
moonbit-exif-lite demo
======================
Camera: SONY ILCE-ZV-E10M2
Lens: E 16mm F2.8
Exposure: 1/250s
Aperture: f/2.8
ISO: 400
Focal length: 16mm (24mm equiv.)
Dimensions: 6000 x 4000
Taken: 2026:12:25 10:29:58
GPS: 31.2, 121.46666666666667
```

## 测试

```bash
moon test
```

共 10 个测试，覆盖小端/大端两种字节序的完整字段解析、曝光补偿/镜头品牌/GPS 海拔等扩展字段、格式化函数、XMP 段跳过，以及非 JPEG、无 EXIF、截断、魔数损坏等错误输入。

## 项目结构

```text
.
├── exif.mbt          # 解析核心库（单文件，约 700 行）
├── exif_test.mbt     # 黑盒测试与合成 JPEG 夹具
├── cmd/main/         # 可运行演示程序
├── docs/             # 报名简介等文档
├── moon.mod
└── moon.pkg
```

## 许可证

MIT
