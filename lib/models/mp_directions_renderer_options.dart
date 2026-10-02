part of 'package:mapsindoors_platform_interface/platform_library.dart';

/// Style and behaviour options for a rendered route.
///
/// Every property is optional, and `null` means **unset**. Only the properties you set are sent to the native SDK, so unset properties keep inheriting the solution-level wayfinding style configured in the MapsIndoors CMS, or the SDK's built-in default when the solution configures nothing.
///
/// [MPDirectionsRenderer.setOptions] **replaces** the previous runtime override rather than merging into it. To change one property of an override you already applied, read it back and copy it:
///
/// ```dart
/// final current = await renderer.getOptions() ?? const MPDirectionsRendererOptions();
/// await renderer.setOptions(current.copyWith(strokeColor: Colors.red));
/// ```
///
/// Use [MPDirectionsRenderer.clearOptions] to drop the runtime override entirely and fall back to the CMS style again.
///
/// ## Things worth knowing
///
/// * **Colour alpha is ignored.** Only the RGB channels of a [Color] are sent. Use [strokeOpacity], [haloOpacity] and [animatedOverlayOpacity] instead.
/// * **Setting any animation property replaces the whole CMS animation block on Android.** [animationType], [animationSpeed], [animationMinDuration], [forceAnimation] and the `animatedOverlay*` properties travel together, so setting one of them means the others fall back to their built-in defaults rather than to the CMS values. Set all the animation properties you care about in the same call. The line and halo properties do not behave this way — those merge with the CMS style field by field.
/// * **[fitBounds] and [fitBoundsPadding] are iOS only** and are ignored on Android.
/// * **Halo defaults differ between the Android map engines.** With Mapbox the halo is drawn unless it is explicitly disabled; with Google Maps it is drawn only when it is explicitly enabled. Set [haloEnabled] explicitly whenever the halo matters.
/// * **[MPStrokeStyle.dashed] falls back to [MPStrokeStyle.solid] on Google Maps on iOS**, which has no native dashed-line primitive.
class MPDirectionsRendererOptions extends MapsIndoorsObject {
  /// The colour of the always-visible base line. Alpha is ignored, use [strokeOpacity].
  final Color? strokeColor;

  /// The opacity of the base line, from 0.0 to 1.0.
  final double? strokeOpacity;

  /// The width of the base line, in points (iOS) or density-independent pixels (Android).
  final double? strokeWeight;

  /// The stroke pattern of the base line.
  final MPStrokeStyle? strokeStyle;

  /// Whether to draw a halo (an outline, or casing) behind the base line.
  ///
  /// The two Android map engines disagree on the default, so set this explicitly whenever the halo matters. See the class documentation.
  final bool? haloEnabled;

  /// The colour of the halo. Alpha is ignored, use [haloOpacity].
  final Color? haloColor;

  /// The opacity of the halo, from 0.0 to 1.0.
  final double? haloOpacity;

  /// The width of the halo, in points (iOS) or density-independent pixels (Android). This is the width added on each side of the base line.
  final double? haloWeight;

  /// The animation drawn on top of the base line.
  ///
  /// Note that this travels with the other animation properties on Android — see the class documentation.
  final MPRouteAnimationType? animationType;

  /// The speed of the animated overlay.
  ///
  /// **The unit is not the same on both platforms**, because the two native SDKs disagree and this cannot be reconciled from here. On iOS it is metres per second. On Android it is *pixels* per second: the duration is derived from the route's length in pixels at the current zoom and latitude, so the same value animates a route more slowly the further in you are zoomed, doubling for every zoom level. At zoom 20 and latitude 55.7 a value of 300 covers the route at roughly 25 metres per second, not 300.
  ///
  /// The animation covers the route at this speed, so the duration depends on how long the route is, floored by [animationMinDuration]. The default is 300 on both platforms, so the difference only shows once this is set.
  final double? animationSpeed;

  /// The shortest the animated overlay may take to cover a route, in seconds.
  ///
  /// This keeps the animation visible on very short routes, where [animationSpeed] alone would finish it almost instantly.
  final double? animationMinDuration;

  /// Whether the animated overlay restarts once it reaches the end of the route.
  ///
  /// **Setting this has a lasting side effect on Android.** It is the one property applied through the native `setOptions`, which permanently switches the renderer to speed-based animation timing. A duration set earlier through the deprecated [MPDirectionsRenderer.setAnimatedPolyline] is discarded, and the animation re-times from [animationSpeed] and [animationMinDuration], or from their built-in defaults where those are unset. [MPDirectionsRenderer.clearOptions] does not undo it; only calling `setAnimatedPolyline` again does.
  final bool? animationRepeating;

  /// Whether to animate the route even when the operating system reports that the user prefers reduced motion.
  ///
  /// Animation is normally suppressed in that case. Set this to true for unattended displays such as kiosks, where there is no user to have a preference.
  final bool? forceAnimation;

  /// The colour of the animated overlay drawn on top of the base line. Alpha is ignored, use [animatedOverlayOpacity].
  final Color? animatedOverlayColor;

  /// The opacity of the animated overlay, from 0.0 to 1.0.
  final double? animatedOverlayOpacity;

  /// The width of the animated overlay, in points (iOS) or density-independent pixels (Android).
  final double? animatedOverlayWeight;

  /// Whether the camera moves to fit the route when it is rendered.
  ///
  /// **iOS only.** Ignored on Android.
  final bool? fitBounds;

  /// The closest the camera may zoom in when fitting the route.
  final double? fitBoundsMaxZoom;

  /// The padding left around the route when fitting the camera to it.
  ///
  /// **iOS only.** Ignored on Android.
  final EdgeInsets? fitBoundsPadding;

  /// Creates a set of renderer options. Every property is optional, and the ones left out keep inheriting the CMS or built-in style.
  const MPDirectionsRendererOptions({
    this.strokeColor,
    this.strokeOpacity,
    this.strokeWeight,
    this.strokeStyle,
    this.haloEnabled,
    this.haloColor,
    this.haloOpacity,
    this.haloWeight,
    this.animationType,
    this.animationSpeed,
    this.animationMinDuration,
    this.animationRepeating,
    this.forceAnimation,
    this.animatedOverlayColor,
    this.animatedOverlayOpacity,
    this.animatedOverlayWeight,
    this.fitBounds,
    this.fitBoundsMaxZoom,
    this.fitBoundsPadding,
  });

  /// Returns a copy of these options with the given properties replaced.
  ///
  /// Properties left out keep their current value. Like Flutter's own `copyWith` methods this cannot set a property back to unset — build a new [MPDirectionsRendererOptions], or call [MPDirectionsRenderer.clearOptions], to drop an override.
  MPDirectionsRendererOptions copyWith({
    Color? strokeColor,
    double? strokeOpacity,
    double? strokeWeight,
    MPStrokeStyle? strokeStyle,
    bool? haloEnabled,
    Color? haloColor,
    double? haloOpacity,
    double? haloWeight,
    MPRouteAnimationType? animationType,
    double? animationSpeed,
    double? animationMinDuration,
    bool? animationRepeating,
    bool? forceAnimation,
    Color? animatedOverlayColor,
    double? animatedOverlayOpacity,
    double? animatedOverlayWeight,
    bool? fitBounds,
    double? fitBoundsMaxZoom,
    EdgeInsets? fitBoundsPadding,
  }) {
    return MPDirectionsRendererOptions(
      strokeColor: strokeColor ?? this.strokeColor,
      strokeOpacity: strokeOpacity ?? this.strokeOpacity,
      strokeWeight: strokeWeight ?? this.strokeWeight,
      strokeStyle: strokeStyle ?? this.strokeStyle,
      haloEnabled: haloEnabled ?? this.haloEnabled,
      haloColor: haloColor ?? this.haloColor,
      haloOpacity: haloOpacity ?? this.haloOpacity,
      haloWeight: haloWeight ?? this.haloWeight,
      animationType: animationType ?? this.animationType,
      animationSpeed: animationSpeed ?? this.animationSpeed,
      animationMinDuration: animationMinDuration ?? this.animationMinDuration,
      animationRepeating: animationRepeating ?? this.animationRepeating,
      forceAnimation: forceAnimation ?? this.forceAnimation,
      animatedOverlayColor: animatedOverlayColor ?? this.animatedOverlayColor,
      animatedOverlayOpacity:
          animatedOverlayOpacity ?? this.animatedOverlayOpacity,
      animatedOverlayWeight:
          animatedOverlayWeight ?? this.animatedOverlayWeight,
      fitBounds: fitBounds ?? this.fitBounds,
      fitBoundsMaxZoom: fitBoundsMaxZoom ?? this.fitBoundsMaxZoom,
      fitBoundsPadding: fitBoundsPadding ?? this.fitBoundsPadding,
    );
  }

  /// Converts the options to a JSON representation that can be parsed by the MapsIndoors Platform SDKs.
  ///
  /// Unset properties are omitted rather than sent as null, so that they keep inheriting the CMS style natively.
  @override
  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      "strokeColor": strokeColor?.toRGBString(),
      "strokeOpacity": strokeOpacity,
      "strokeWeight": strokeWeight,
      "strokeStyle": strokeStyle?.toJson(),
      "haloEnabled": haloEnabled,
      "haloColor": haloColor?.toRGBString(),
      "haloOpacity": haloOpacity,
      "haloWeight": haloWeight,
      "animationType": animationType?.toJson(),
      "animationSpeed": animationSpeed,
      "animationMinDuration": animationMinDuration,
      "animationRepeating": animationRepeating,
      "forceAnimation": forceAnimation,
      "animatedOverlayColor": animatedOverlayColor?.toRGBString(),
      "animatedOverlayOpacity": animatedOverlayOpacity,
      "animatedOverlayWeight": animatedOverlayWeight,
      "fitBounds": fitBounds,
      "fitBoundsMaxZoom": fitBoundsMaxZoom,
      "fitBoundsPadding": fitBoundsPadding == null
          ? null
          : {
              "top": fitBoundsPadding!.top,
              "left": fitBoundsPadding!.left,
              "bottom": fitBoundsPadding!.bottom,
              "right": fitBoundsPadding!.right,
            },
    };
    json.removeWhere((key, value) => value == null);
    return json;
  }

  /// Attempts to build a [MPDirectionsRendererOptions] from a JSON object, this method will decode the object if needed
  static MPDirectionsRendererOptions? fromJson(json) {
    if (json == null || json == "null") {
      return null;
    }
    final data = json is String ? jsonDecode(json) : json;
    return data is Map ? MPDirectionsRendererOptions._fromJson(data) : null;
  }

  MPDirectionsRendererOptions._fromJson(data)
      : strokeColor = _colorFromHex(data["strokeColor"]),
        strokeOpacity = _doubleFromJson(data["strokeOpacity"]),
        strokeWeight = _doubleFromJson(data["strokeWeight"]),
        strokeStyle = _strokeStyleFromJson(data["strokeStyle"]),
        haloEnabled = _boolFromJson(data["haloEnabled"]),
        haloColor = _colorFromHex(data["haloColor"]),
        haloOpacity = _doubleFromJson(data["haloOpacity"]),
        haloWeight = _doubleFromJson(data["haloWeight"]),
        animationType = _animationTypeFromJson(data["animationType"]),
        animationSpeed = _doubleFromJson(data["animationSpeed"]),
        animationMinDuration = _doubleFromJson(data["animationMinDuration"]),
        animationRepeating = _boolFromJson(data["animationRepeating"]),
        forceAnimation = _boolFromJson(data["forceAnimation"]),
        animatedOverlayColor = _colorFromHex(data["animatedOverlayColor"]),
        animatedOverlayOpacity =
            _doubleFromJson(data["animatedOverlayOpacity"]),
        animatedOverlayWeight = _doubleFromJson(data["animatedOverlayWeight"]),
        fitBounds = _boolFromJson(data["fitBounds"]),
        fitBoundsMaxZoom = _doubleFromJson(data["fitBoundsMaxZoom"]),
        fitBoundsPadding = _paddingFromJson(data["fitBoundsPadding"]);

  // Every helper below returns null for anything it does not recognise, rather than throwing. This
  // is a public factory, so it can be handed a persisted or hand-built map, and one bad field should
  // cost that field rather than the whole object.
  static double? _doubleFromJson(value) =>
      value is num ? value.toDouble() : null;

  static bool? _boolFromJson(value) => value is bool ? value : null;

  static MPStrokeStyle? _strokeStyleFromJson(value) {
    if (value is! String) {
      return null;
    }
    try {
      return MPStrokeStyle.fromValue(value);
    } on ArgumentError {
      return null;
    }
  }

  static MPRouteAnimationType? _animationTypeFromJson(value) {
    if (value is! String) {
      return null;
    }
    try {
      return MPRouteAnimationType.fromValue(value);
    } on ArgumentError {
      return null;
    }
  }

  static EdgeInsets? _paddingFromJson(value) {
    if (value is! Map) {
      return null;
    }
    return EdgeInsets.only(
      top: _doubleFromJson(value["top"]) ?? 0,
      left: _doubleFromJson(value["left"]) ?? 0,
      bottom: _doubleFromJson(value["bottom"]) ?? 0,
      right: _doubleFromJson(value["right"]) ?? 0,
    );
  }

  @override
  bool operator ==(Object other) => (other is MPDirectionsRendererOptions &&
      other.runtimeType == runtimeType &&
      other.strokeColor == strokeColor &&
      other.strokeOpacity == strokeOpacity &&
      other.strokeWeight == strokeWeight &&
      other.strokeStyle == strokeStyle &&
      other.haloEnabled == haloEnabled &&
      other.haloColor == haloColor &&
      other.haloOpacity == haloOpacity &&
      other.haloWeight == haloWeight &&
      other.animationType == animationType &&
      other.animationSpeed == animationSpeed &&
      other.animationMinDuration == animationMinDuration &&
      other.animationRepeating == animationRepeating &&
      other.forceAnimation == forceAnimation &&
      other.animatedOverlayColor == animatedOverlayColor &&
      other.animatedOverlayOpacity == animatedOverlayOpacity &&
      other.animatedOverlayWeight == animatedOverlayWeight &&
      other.fitBounds == fitBounds &&
      other.fitBoundsMaxZoom == fitBoundsMaxZoom &&
      other.fitBoundsPadding == fitBoundsPadding);

  @override
  int get hashCode => Object.hashAll([
        strokeColor,
        strokeOpacity,
        strokeWeight,
        strokeStyle,
        haloEnabled,
        haloColor,
        haloOpacity,
        haloWeight,
        animationType,
        animationSpeed,
        animationMinDuration,
        animationRepeating,
        forceAnimation,
        animatedOverlayColor,
        animatedOverlayOpacity,
        animatedOverlayWeight,
        fitBounds,
        fitBoundsMaxZoom,
        fitBoundsPadding,
      ]);
}
