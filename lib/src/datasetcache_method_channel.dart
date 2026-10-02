part of 'package:mapsindoors_platform_interface/platform_library.dart';

/// An implementation of [DataSetCachePlatform] that uses method channels.
class MethodChannelDataSetCache extends DataSetCachePlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final dataSetCacheMethodChannel =
      const MethodChannel('DataSetCacheMethodChannel');

  OnBaseMapCacheProgressListener? _onProgressListener;

  bool _isSynchronizing = false;

  MethodChannelDataSetCache() {
    dataSetCacheMethodChannel
        .setMethodCallHandler((call) => _listenerHandler(call));
  }

  Future<dynamic> _listenerHandler(MethodCall call) async {
    switch (call.method) {
      case "onBaseMapCacheProgress":
        {
          final double fraction =
              (call.arguments["fraction"] as num).toDouble();
          _onProgressListener?.call(fraction);
        }
    }
  }

  @override
  Future<bool> isBaseMapCachingSupported() async =>
      await dataSetCacheMethodChannel
          .invokeMethod<bool>("DSC_isBaseMapCachingSupported") ??
      false;

  @override
  Future<MPError?> enableBaseMapCaching(
      MPMapboxStyleSource styleSource, MPDataSetCachingScope scope) async {
    final error = await dataSetCacheMethodChannel.invokeMethod(
        "DSC_enableBaseMapCaching",
        {"styleSource": styleSource._jsonEncode(), "scope": scope.value});
    return MPError.fromJson(error);
  }

  @override
  Future<MPError?> synchronizeBaseMapTiles(
      OnBaseMapCacheProgressListener? onProgress) async {
    if (_isSynchronizing) {
      throw StateError(
          "A base-map tile synchronization is already running. Await the previous synchronizeBaseMapTiles call before starting another.");
    }
    _isSynchronizing = true;
    _onProgressListener = onProgress;
    try {
      final error = await dataSetCacheMethodChannel
          .invokeMethod("DSC_synchronizeBaseMapTiles");
      return MPError.fromJson(error);
    } finally {
      _onProgressListener = null;
      _isSynchronizing = false;
    }
  }
}
