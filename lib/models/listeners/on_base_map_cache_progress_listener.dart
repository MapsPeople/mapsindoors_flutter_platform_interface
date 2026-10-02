part of 'package:mapsindoors_platform_interface/platform_library.dart';

/// Listener that reports the progress of a base-map tile download started by `synchronizeBaseMapTiles`.
///
/// [fraction] runs from 0.0 to 1.0. It is never invoked on the Google Maps flavour, which cannot cache base-map tiles.
typedef OnBaseMapCacheProgressListener = void Function(double fraction);
