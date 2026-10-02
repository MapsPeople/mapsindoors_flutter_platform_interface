part of 'package:mapsindoors_platform_interface/platform_library.dart';

abstract class DirectionsRendererPlatform extends PlatformInterface {
  DirectionsRendererPlatform() : super(token: _token);

  static final Object _token = Object();

  static DirectionsRendererPlatform _instance =
      MethodChannelDirectionsRenderer();

  static DirectionsRendererPlatform get instance => _instance;

  static set instance(DirectionsRendererPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<void> clear();

  Future<int?> getSelectedLegFloorIndex();

  Future<void> nextLeg();

  Future<void> previousLeg();

  Future<void> selectLegIndex(int legIndex);

  @Deprecated(
      'Has no effect on iOS. Use setOptions(MPDirectionsRendererOptions(...)) with animationType, animationRepeating, animationSpeed and animationMinDuration instead')
  Future<void> setAnimatedPolyline(
      bool animated, bool repeating, int durationMs);

  // Unlike the other methods, these four carry a default body rather than being abstract, so that adding them does not break an existing subclass of this interface at compile time. Every implementation in this repository overrides them; the throw is only reached by an outside implementation that predates them.
  Future<void> setOptions(MPDirectionsRendererOptions options) {
    throw UnimplementedError('setOptions() has not been implemented.');
  }

  Future<MPDirectionsRendererOptions?> getOptions() {
    throw UnimplementedError('getOptions() has not been implemented.');
  }

  Future<void> clearOptions() {
    throw UnimplementedError('clearOptions() has not been implemented.');
  }

  Future<void> finishGuidance(double? usagePercentage) {
    throw UnimplementedError('finishGuidance() has not been implemented.');
  }

  Future<void> setCameraAnimationDuration(int durationMs);

  Future<void> setCameraViewFitMode(MPCameraViewFitMode mpCameraViewFitMode);

  Future<void> setOnLegSelectedListener(
      OnLegSelectedListener? onLegSelectedListener);

  @Deprecated('Use setOptions(MPDirectionsRendererOptions(...)) instead')
  Future<void> setPolyLineColors(Color foreground, Color background);

  Future<void> setRoute(
      MPRoute? route, Map<num, MPRouteStopIconConfigInterface>? stopIcons);

  Future<void> useContentOfNearbyLocations();

  Future<void> showRouteLegButtons(bool show);

  Future<void> setDefaultRouteStopIcon(MPRouteStopIconConfigInterface icon);
}
