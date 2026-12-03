part of 'package:mapsindoors_platform_interface/platform_library.dart';

/// The published version of this plugin. bump_versions.sh rewrites this line together with the pubspecs, and the unit tests fail if it disagrees with pubspec.yaml.
///
/// The load calls carry it so the native side can name this plugin as the component behind the MapsIndoors Insights session before that session starts. It is a constant rather than a value read at runtime because the load call has to be posted in the caller's own turn, and the only runtime source, the bundled pubspec, can only be read asynchronously.
const String _pluginVersion = "4.9.0";
