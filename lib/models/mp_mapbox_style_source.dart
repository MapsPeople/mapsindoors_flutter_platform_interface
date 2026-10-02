part of 'package:mapsindoors_platform_interface/platform_library.dart';

/// Which Mapbox style's tiles are downloaded when base-map caching runs.
///
/// This must be the style the live map actually renders. Caching one style while displaying another succeeds silently, and only shows up as a blank base map once the device is offline.
///
/// Read on Android only. On iOS the SDK caches the style the map is set up to render, including one set with `MapsIndoorsWidget.mapStyleUri`, so this is ignored there.
class MPMapboxStyleSource extends MapsIndoorsObject {
  final String _type;
  final String? _styleUri;

  /// Cache the MapsIndoors-managed Mapbox style, which is the style the map renders unless `MapsIndoorsWidget.mapStyleUri` was set.
  const MPMapboxStyleSource.mapsIndoorsDefault()
      : _type = "mapsIndoorsDefault",
        _styleUri = null;

  /// Cache a custom Mapbox style, given as the same `mapbox://styles/...` URI the map is rendering.
  const MPMapboxStyleSource.custom(String styleUri)
      : _type = "custom",
        _styleUri = styleUri;

  @override
  Map<String, dynamic> toJson() => {
        "type": _type,
        if (_styleUri != null) "styleUri": _styleUri,
      };
}
