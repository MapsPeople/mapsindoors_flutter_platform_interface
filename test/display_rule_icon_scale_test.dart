import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapsindoors_platform_interface/platform_library.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final platform = MethodChannelDisplayRule();
  const id = MPDisplayRuleId("rule");

  // What the mocked platform hands back from every getter
  num? reply;
  final calls = <MethodCall>[];

  setUp(() {
    reply = null;
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(platform.displayRuleMethodChannel,
            (MethodCall call) async {
      calls.add(call);
      return reply;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(platform.displayRuleMethodChannel, null);
  });

  group("icon scale", () {
    test("getIconScale returns the platform's value", () async {
      reply = 1.5;
      expect(await platform.getIconScale(id), 1.5);
      expect(calls.single.method, "DRU_getIconScale");
      expect(calls.single.arguments, {"id": "rule"});
    });

    test("getIconScale returns 1 when the platform has no value", () async {
      expect(await platform.getIconScale(id), 1);
    });

    test("setIconScale sends the scale without a range check", () async {
      await platform.setIconScale(id, 10);
      expect(calls.single.method, "DRU_setIconScale");
      expect(calls.single.arguments, {"id": "rule", "scale": 10});
    });
  });

  group("icon zoom factor", () {
    test("getIconZoomFactor returns the platform's value", () async {
      reply = 2;
      expect(await platform.getIconZoomFactor(id), 2);
      expect(calls.single.method, "DRU_getIconZoomFactor");
      expect(calls.single.arguments, {"id": "rule"});
    });

    test("getIconZoomFactor returns 1 when the platform has no value",
        () async {
      expect(await platform.getIconZoomFactor(id), 1);
    });

    test("setIconZoomFactor sends a whole number as an int", () async {
      await platform.setIconZoomFactor(id, 2);
      expect(calls.single.method, "DRU_setIconZoomFactor");
      expect(calls.single.arguments, {"id": "rule", "factor": 2});
      expect(calls.single.arguments["factor"], isA<int>());
    });

    for (final factor in [0.0001, 1, 2.5, 4]) {
      test("setIconZoomFactor sends $factor", () async {
        await platform.setIconZoomFactor(id, factor);
        expect(calls.single.arguments["factor"], factor);
      });
    }

    for (final factor in [
      0,
      -1,
      4.0001,
      double.nan,
      double.infinity,
      double.negativeInfinity
    ]) {
      test("setIconZoomFactor ignores $factor", () async {
        await platform.setIconZoomFactor(id, factor);
        expect(calls, isEmpty);
      });
    }
  });

  test("MPDisplayRule reaches the channel", () async {
    final rule = MethodChannelMapsindoors().createDisplayRuleWithName("rule");
    reply = 3;
    await rule.setIconScale(1.5);
    await rule.setIconZoomFactor(3);
    expect(await rule.getIconScale(), 3);
    expect(await rule.getIconZoomFactor(), 3);
    expect(calls.map((c) => c.method), [
      "DRU_setIconScale",
      "DRU_setIconZoomFactor",
      "DRU_getIconScale",
      "DRU_getIconZoomFactor",
    ]);
  });
}
