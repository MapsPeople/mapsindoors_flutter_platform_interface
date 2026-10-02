part of 'package:mapsindoors_platform_interface/platform_library.dart';

/// The stroke pattern used when drawing a rendered route line.
enum MPStrokeStyle {
  /// An unbroken line. This is the built-in default on both platforms.
  solid("solid"),

  /// A dashed line.
  ///
  /// Google Maps on iOS has no native dashed-line primitive, so a route drawn with this style falls back to [solid] there.
  dashed("dashed"),

  /// A dotted line.
  dotted("dotted");

  final String value;
  const MPStrokeStyle(this.value);

  dynamic toJson() => value;

  /// Parses MPStrokeStyle value of the enum
  static MPStrokeStyle fromValue(String value) {
    switch (value) {
      case "solid":
        return MPStrokeStyle.solid;
      case "dashed":
        return MPStrokeStyle.dashed;
      case "dotted":
        return MPStrokeStyle.dotted;
      default:
        throw ArgumentError(
            "A MPStrokeStyle does not exist for the value $value");
    }
  }
}
