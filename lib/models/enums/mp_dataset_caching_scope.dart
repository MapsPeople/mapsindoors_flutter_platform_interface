part of 'package:mapsindoors_platform_interface/platform_library.dart';

/// How much of a dataset's content is cached on the device.
///
/// This governs MapsIndoors *content* - solution data, images and MapsIndoors floor tiles. It is independent of base-map tile caching, which is enabled separately and downloaded by `synchronizeBaseMapTiles`.
enum MPDataSetCachingScope {
  /// Solution data and images.
  basic("BASIC"),

  /// As [basic], plus externally hosted images.
  detailed("DETAILED"),

  /// As [detailed], plus MapsIndoors floor tiles.
  full("FULL");

  final String value;
  const MPDataSetCachingScope(this.value);

  dynamic toJson() => value;

  /// Parses MPDataSetCachingScope value of the enum
  static MPDataSetCachingScope fromValue(String value) {
    switch (value) {
      case "BASIC":
        return MPDataSetCachingScope.basic;
      case "DETAILED":
        return MPDataSetCachingScope.detailed;
      case "FULL":
        return MPDataSetCachingScope.full;
      default:
        throw ArgumentError(
            "A MPDataSetCachingScope does not exist for the value $value");
    }
  }
}
