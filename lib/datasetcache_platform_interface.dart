part of 'package:mapsindoors_platform_interface/platform_library.dart';

abstract class DataSetCachePlatform extends PlatformInterface {
  /// Constructs a DataSetCachePlatform.
  DataSetCachePlatform() : super(token: _token);

  static final Object _token = Object();

  static DataSetCachePlatform _instance = MethodChannelDataSetCache();

  /// The default instance of [DataSetCachePlatform] to use.
  ///
  /// Defaults to [MethodChannelDataSetCache].
  static DataSetCachePlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [DataSetCachePlatform] when
  /// they register themselves.
  static set instance(DataSetCachePlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<bool> isBaseMapCachingSupported();

  Future<MPError?> enableBaseMapCaching(
      MPMapboxStyleSource styleSource, MPDataSetCachingScope scope);

  Future<MPError?> synchronizeBaseMapTiles(
      OnBaseMapCacheProgressListener? onProgress);
}
