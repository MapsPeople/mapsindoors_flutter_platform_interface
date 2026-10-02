part of 'package:mapsindoors_platform_interface/platform_library.dart';

/// The animation drawn on top of a rendered route line.
///
/// The animated overlay is styled independently of the base line, through the `animatedOverlay*` properties of [MPDirectionsRendererOptions].
enum MPRouteAnimationType {
  /// The route is drawn without an animated overlay.
  none("none"),

  /// A highlight that travels along the route in the direction of travel. This is the built-in default on both platforms.
  flow("flow"),

  /// The route line pulses in place.
  pulse("pulse"),

  /// A travelling highlight with a trailing fade behind it.
  comet("comet");

  final String value;
  const MPRouteAnimationType(this.value);

  dynamic toJson() => value;

  /// Parses MPRouteAnimationType value of the enum
  static MPRouteAnimationType fromValue(String value) {
    switch (value) {
      case "none":
        return MPRouteAnimationType.none;
      case "flow":
        return MPRouteAnimationType.flow;
      case "pulse":
        return MPRouteAnimationType.pulse;
      case "comet":
        return MPRouteAnimationType.comet;
      default:
        throw ArgumentError(
            "A MPRouteAnimationType does not exist for the value $value");
    }
  }
}
