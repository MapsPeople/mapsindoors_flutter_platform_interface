import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapsindoors_platform_interface/platform_library.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final platform = MethodChannelDisplayRule();
  const id = MPDisplayRuleId("rule");

  // What the mocked platform hands back from every colour getter
  String? reply;
  final invokedMethods = <String>[];

  setUp(() {
    reply = null;
    invokedMethods.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(platform.displayRuleMethodChannel,
            (MethodCall call) async {
      invokedMethods.add(call.method);
      return reply;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(platform.displayRuleMethodChannel, null);
  });

  final getters = <String, Future<Color?> Function()>{
    "DRU_getPolygonFillColor": () => platform.getPolygonFillColor(id),
    "DRU_getPolygonStrokeColor": () => platform.getPolygonStrokeColor(id),
    "DRU_getExtrusionColor": () => platform.getExtrusionColor(id),
    "DRU_getWallColor": () => platform.getWallColor(id),
    "DRU_getBadgeFillColor": () => platform.getBadgeFillColor(id),
    "DRU_getBadgeStrokeColor": () => platform.getBadgeStrokeColor(id),
    "DRU_getLabelStyleHaloColor": () => platform.getLabelStyleHaloColor(id),
    "DRU_getLabelStyleTextColor": () => platform.getLabelStyleTextColor(id),
  };

  for (final entry in getters.entries) {
    final method = entry.key;
    final getter = entry.value;
    group(method, () {
      test("should decode a six digit colour as opaque", () async {
        reply = "#3071D9";
        expect(await getter(), const Color(0xFF3071D9));
        expect(invokedMethods.single, method);
      });

      test("should keep the alpha of an eight digit colour", () async {
        reply = "#803071D9";
        expect(await getter(), const Color(0x803071D9));
      });

      test("should return null when the platform has no colour", () async {
        expect(await getter(), isNull);
      });

      test("should return null rather than throw on a malformed colour",
          () async {
        reply = "#fff";
        expect(await getter(), isNull);
      });
    });
  }
}
