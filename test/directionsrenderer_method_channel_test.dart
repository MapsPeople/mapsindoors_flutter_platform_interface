import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapsindoors_platform_interface/platform_library.dart';

/// Test suite for [MethodChannelDirectionsRenderer] platform interface implementation.
///
/// This test suite validates the functionality of the MapsIndoors DirectionsRenderer
/// platform methods, including route rendering, polyline animation, camera controls,
/// leg navigation, and event handling.
///
/// Tests use mock method channels to simulate platform responses and verify
/// proper argument passing and result handling.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MethodChannelDirectionsRenderer platform;
  late MockMethodChannel mockMethodChannel;

  // Test data constants
  const testLegIndex = 2;
  const testFloorIndex = 1;
  const testDurationMs = 3000;
  const testShow = true;
  const testAnimated = true;
  const testRepeating = false;
  const testUsagePercentage = 75.0;

  // Serialized options the mocked platform hands back from DRE_getOptions
  const testOptionsJson = '{"strokeColor":"#ff0000","strokeWeight":6.0,'
      '"strokeStyle":"dashed","animationType":"pulse",'
      '"animationRepeating":false,'
      '"fitBoundsPadding":{"top":8.0,"left":4.0,"bottom":8.0,"right":4.0}}';

  // Color constants for testing
  final testForegroundColor = Color.fromRGBO(255, 0, 0, 1.0); // Red
  final testBackgroundColor = Color.fromRGBO(0, 0, 255, 1.0); // Blue

  // Reusable test objects
  final testRoute = MPRoute.fromJson({
    "legs": [
      {
        "duration": {"value": 300, "text": "5 min", "time_zone": null},
        "distance": {"value": 150, "text": "150 m", "time_zone": null},
        "startAddress": "Start Location",
        "endAddress": "End Location",
        "startLocation": {
          "lat": 57.0580,
          "lng": 9.9501,
          "zLevel": 0,
          "floorName": "Ground Floor"
        },
        "endLocation": {
          "lat": 57.0590,
          "lng": 9.9511,
          "zLevel": 0,
          "floorName": "Ground Floor"
        },
        "steps": []
      }
    ]
  });

  // Mock stop icons map for testing
  final testStopIcons = <num, MPRouteStopIconConfigInterface>{
    0: MockRouteStopIconConfig("start_icon"),
    1: MockRouteStopIconConfig("end_icon"),
  };

  final testDefaultIcon = MockRouteStopIconConfig("default_icon");

  // Helper functions
  void expectMethodCall(String methodName, [Map<String, dynamic>? arguments]) {
    expect(mockMethodChannel.invokedMethods.last, methodName);
    if (arguments != null) {
      expect(mockMethodChannel.lastArguments, arguments);
    }
  }

  setUp(() {
    platform = MethodChannelDirectionsRenderer();
    mockMethodChannel = MockMethodChannel();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('DirectionsRendererMethodChannel'),
      (MethodCall call) async {
        mockMethodChannel.invokedMethods.add(call.method);
        // Store arguments as-is without casting in setup
        mockMethodChannel.lastArguments = call.arguments != null
            ? Map<String, dynamic>.from(call.arguments as Map)
            : null;

        switch (call.method) {
          case "DRE_clear":
            return null;

          case "DRE_finishGuidance":
            return null;

          case "DRE_nextLeg":
            return null;

          case "DRE_previousLeg":
            return null;

          case "DRE_setRoute":
            return null;

          case "DRE_setAnimatedPolyline":
            return null;

          case "DRE_setPolyLineColors":
            return null;

          case "DRE_setOptions":
            return null;

          case "DRE_getOptions":
            return testOptionsJson;

          case "DRE_clearOptions":
            return null;

          case "DRE_selectLegIndex":
            return null;

          case "DRE_getSelectedLegFloorIndex":
            return testFloorIndex;

          case "DRE_setCameraAnimationDuration":
            return null;

          case "DRE_setCameraViewFitMode":
            return null;

          case "DRE_setOnLegSelectedListener":
            return null;

          case "DRE_showRouteLegButtons":
            return null;

          case "DRE_setDefaultRouteStopIcon":
            return null;

          default:
            fail('Unexpected method call: ${call.method}');
        }
      },
    );
  });

  group("Route Management", () {
    test("should clear route successfully", () async {
      // Act
      await platform.clear();

      // Assert
      expectMethodCall("DRE_clear");
    });

    test("should finish guidance without a percentage", () async {
      // Act
      await platform.finishGuidance(null);

      // Assert - the key is sent, as null, so the native side takes the
      // no-argument path and lets the SDK derive the percentage
      expectMethodCall("DRE_finishGuidance", {"usagePercentage": null});
    });

    test("should finish guidance with a percentage", () async {
      // Act
      await platform.finishGuidance(testUsagePercentage);

      // Assert
      expectMethodCall(
          "DRE_finishGuidance", {"usagePercentage": testUsagePercentage});
    });

    test("should clamp the usage percentage into 0 to 100", () async {
      await platform.finishGuidance(150);
      expectMethodCall("DRE_finishGuidance", {"usagePercentage": 100.0});

      await platform.finishGuidance(-5);
      expectMethodCall("DRE_finishGuidance", {"usagePercentage": 0.0});
    });

    test("should send a non-finite usage percentage as null", () async {
      await platform.finishGuidance(double.nan);
      expectMethodCall("DRE_finishGuidance", {"usagePercentage": null});

      await platform.finishGuidance(double.infinity);
      expectMethodCall("DRE_finishGuidance", {"usagePercentage": null});
    });

    test("should set route with stop icons successfully", () async {
      // Act
      await platform.setRoute(testRoute, testStopIcons);

      // Assert
      expectMethodCall("DRE_setRoute");
      expect(mockMethodChannel.lastArguments!["route"], isNotNull);
      expect(mockMethodChannel.lastArguments!["stopIcons"], isNotNull);

      // Verify stop icons structure
      final stopIcons = mockMethodChannel.lastArguments!["stopIcons"] as Map;
      expect(stopIcons.length, 2);
      expect(stopIcons[0], "start_icon");
      expect(stopIcons[1], "end_icon");
    });

    test("should set route without stop icons successfully", () async {
      // Act
      await platform.setRoute(testRoute, null);

      // Assert
      expectMethodCall("DRE_setRoute");
      expect(mockMethodChannel.lastArguments!["route"], isNotNull);
      expect(mockMethodChannel.lastArguments!["stopIcons"], isNull);
    });

    test("should set null route successfully", () async {
      // Act
      await platform.setRoute(null, null);

      // Assert
      expectMethodCall("DRE_setRoute");
      expect(mockMethodChannel.lastArguments!["route"], "null");
      expect(mockMethodChannel.lastArguments!["stopIcons"], isNull);
    });
  });

  group("Leg Navigation", () {
    test("should navigate to next leg successfully", () async {
      // Act
      await platform.nextLeg();

      // Assert
      expectMethodCall("DRE_nextLeg");
    });

    test("should navigate to previous leg successfully", () async {
      // Act
      await platform.previousLeg();

      // Assert
      expectMethodCall("DRE_previousLeg");
    });

    test("should select specific leg index successfully", () async {
      // Act
      await platform.selectLegIndex(testLegIndex);

      // Assert
      expectMethodCall("DRE_selectLegIndex", {"legIndex": testLegIndex});
    });

    test("should get selected leg floor index successfully", () async {
      // Act
      final result = await platform.getSelectedLegFloorIndex();

      // Assert
      expect(result, testFloorIndex);
      expectMethodCall("DRE_getSelectedLegFloorIndex");
    });

    test("should show route leg buttons correctly", () async {
      // Act
      await platform.showRouteLegButtons(testShow);

      // Assert
      expectMethodCall("DRE_showRouteLegButtons", {"show": testShow});
    });
  });

  group("Polyline Configuration", () {
    test("should set animated polyline with all parameters", () async {
      // Act
      await platform.setAnimatedPolyline(
          testAnimated, testRepeating, testDurationMs);

      // Assert
      expectMethodCall("DRE_setAnimatedPolyline", {
        "animated": testAnimated,
        "repeating": testRepeating,
        "durationMs": testDurationMs
      });
    });

    test("should set polyline colors correctly", () async {
      // Act
      await platform.setPolyLineColors(
          testForegroundColor, testBackgroundColor);

      // Assert
      expectMethodCall("DRE_setPolyLineColors", {
        "foreground": testForegroundColor.toRGBString(),
        "background": testBackgroundColor.toRGBString()
      });
    });
  });

  group("Renderer Options", () {
    test("should send only the properties that were set", () async {
      // Act
      await platform.setOptions(const MPDirectionsRendererOptions(
          strokeWeight: 6, animationRepeating: false));

      // Assert - unset properties must be absent, not sent as null or as a
      // default, or the native SDKs stop inheriting the CMS style for them
      expect(mockMethodChannel.invokedMethods.last, "DRE_setOptions");
      expect(jsonDecode(mockMethodChannel.lastArguments!["options"]),
          {"strokeWeight": 6.0, "animationRepeating": false});
    });

    test("should send an empty payload for empty options", () async {
      // Act
      await platform.setOptions(const MPDirectionsRendererOptions());

      // Assert
      expect(jsonDecode(mockMethodChannel.lastArguments!["options"]), isEmpty);
    });

    test("should marshal colors, enums and padding to the wire format",
        () async {
      // Act
      await platform.setOptions(const MPDirectionsRendererOptions(
        strokeColor: Color(0xFFFF0000),
        strokeStyle: MPStrokeStyle.dashed,
        haloColor: Color(0xFF0000FF),
        animationType: MPRouteAnimationType.pulse,
        fitBoundsPadding: EdgeInsets.all(8),
      ));

      // Assert
      expect(jsonDecode(mockMethodChannel.lastArguments!["options"]), {
        "strokeColor": "#ff0000",
        "strokeStyle": "dashed",
        "haloColor": "#0000ff",
        "animationType": "pulse",
        "fitBoundsPadding": {
          "top": 8.0,
          "left": 8.0,
          "bottom": 8.0,
          "right": 8.0
        }
      });
    });

    test("should drop the alpha channel of a color", () async {
      // Act
      await platform.setOptions(
          const MPDirectionsRendererOptions(strokeColor: Color(0x8000FF00)));

      // Assert
      expect(jsonDecode(mockMethodChannel.lastArguments!["options"]),
          {"strokeColor": "#00ff00"});
    });

    test("should decode the options returned by the platform", () async {
      // Act
      final options = await platform.getOptions();

      // Assert
      expectMethodCall("DRE_getOptions");
      // An opaque color: a six digit hex string parses to alpha 0 unless the
      // decoder puts it back
      expect(options?.strokeColor, const Color(0xFFFF0000));
      expect(options?.strokeWeight, 6.0);
      expect(options?.strokeStyle, MPStrokeStyle.dashed);
      expect(options?.animationType, MPRouteAnimationType.pulse);
      expect(options?.animationRepeating, false);
      expect(options?.fitBoundsPadding, const EdgeInsets.fromLTRB(4, 8, 4, 8));
      // Everything absent from the payload stays unset
      expect(options?.strokeOpacity, isNull);
      expect(options?.haloColor, isNull);
      expect(options?.fitBounds, isNull);
    });

    test("should return null when the platform has no options", () async {
      // Arrange - narrow the handler for this test only, so the shared mock is
      // left alone
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('DirectionsRendererMethodChannel'),
        (MethodCall call) async {
          mockMethodChannel.invokedMethods.add(call.method);
          return null;
        },
      );

      // Act & Assert
      expect(await platform.getOptions(), isNull);
    });

    test("should round-trip through the platform unchanged", () async {
      // Act
      final options = await platform.getOptions();
      await platform.setOptions(options!);

      // Assert
      expect(jsonDecode(mockMethodChannel.lastArguments!["options"]),
          jsonDecode(testOptionsJson));
      // And back off the wire: the type compares by value, so what was sent
      // decodes to what was received
      expect(
          MPDirectionsRendererOptions.fromJson(
              mockMethodChannel.lastArguments!["options"]),
          options);
    });

    test("copyWith should replace only the properties given", () {
      // Arrange
      const original = MPDirectionsRendererOptions(
          strokeWeight: 4, strokeStyle: MPStrokeStyle.solid);

      // Act
      final updated = original.copyWith(strokeStyle: MPStrokeStyle.dotted);

      // Assert
      expect(updated.strokeStyle, MPStrokeStyle.dotted);
      expect(updated.strokeWeight, 4.0);
      expect(updated.strokeColor, isNull);
    });

    test("should round-trip every property", () async {
      // Arrange - every property set, so a field added to the class but
      // forgotten in toJson or _fromJson shows up here rather than silently
      // never reaching the platform
      const all = MPDirectionsRendererOptions(
        strokeColor: Color(0xFF112233),
        strokeOpacity: 0.1,
        strokeWeight: 1,
        strokeStyle: MPStrokeStyle.dotted,
        haloEnabled: true,
        haloColor: Color(0xFF445566),
        haloOpacity: 0.2,
        haloWeight: 2,
        animationType: MPRouteAnimationType.comet,
        animationSpeed: 3,
        animationMinDuration: 4,
        animationRepeating: false,
        forceAnimation: true,
        animatedOverlayColor: Color(0xFF778899),
        animatedOverlayOpacity: 0.3,
        animatedOverlayWeight: 5,
        fitBounds: true,
        fitBoundsMaxZoom: 6,
        fitBoundsPadding: EdgeInsets.fromLTRB(7, 8, 9, 10),
      );

      // Act
      await platform.setOptions(all);
      final json = jsonDecode(mockMethodChannel.lastArguments!["options"]);

      // Assert
      expect(json.keys.length, 19);
      expect(MPDirectionsRendererOptions.fromJson(json)?.toJson(), json);
    });

    test("enums should round-trip through their wire values", () {
      // Assert - the wire values are what the native SDKs' own @SerializedName
      // annotations use, so a change here silently breaks native decoding
      for (final style in MPStrokeStyle.values) {
        expect(MPStrokeStyle.fromValue(style.value), style);
      }
      for (final type in MPRouteAnimationType.values) {
        expect(MPRouteAnimationType.fromValue(type.value), type);
      }
      expect(() => MPStrokeStyle.fromValue("nope"), throwsArgumentError);
      expect(() => MPRouteAnimationType.fromValue("nope"), throwsArgumentError);
    });

    test("should send animationRepeating with no animation properties",
        () async {
      // The Android handler builds a config animation block only when one of the
      // animation properties is present, and a present block replaces the CMS
      // block wholesale. animationRepeating has to travel on its own, or setting
      // it would silently drop the solution's animation styling.
      await platform.setOptions(
          const MPDirectionsRendererOptions(animationRepeating: false));

      // Assert
      expect(jsonDecode(mockMethodChannel.lastArguments!["options"]),
          {"animationRepeating": false});
    });

    test("should degrade unusable values to null rather than throwing", () {
      // Act - fromJson is public, so it can be handed a persisted or hand-built
      // map rather than something this plugin encoded
      final options = MPDirectionsRendererOptions.fromJson({
        "strokeOpacity": "not a number",
        "haloEnabled": "yes",
        "strokeStyle": "dashdot",
        "strokeColor": "#00ff00",
      });

      // Assert - the bad fields cost themselves, not the whole object
      expect(options?.strokeOpacity, isNull);
      expect(options?.haloEnabled, isNull);
      expect(options?.strokeStyle, isNull);
      expect(options?.strokeColor, const Color(0xFF00FF00));
    });

    test("should reject a hex colour that is not six or eight digits", () {
      // Act - Color masks whatever it is handed down to 32 bits, so an
      // over-long string used to produce a silently wrong colour
      final options = MPDirectionsRendererOptions.fromJson({
        "strokeColor": "#123456789",
        "haloColor": "#ff00",
        "animatedOverlayColor": "#aabbccdd",
      });

      // Assert - only the eight digit one is a colour
      expect(options?.strokeColor, isNull);
      expect(options?.haloColor, isNull);
      expect(options?.animatedOverlayColor, const Color(0xAABBCCDD));
    });

    test("should compare by value", () {
      // Arrange
      const options = MPDirectionsRendererOptions(
          strokeWeight: 4, strokeStyle: MPStrokeStyle.solid);
      const same = MPDirectionsRendererOptions(
          strokeWeight: 4, strokeStyle: MPStrokeStyle.solid);

      // Assert
      expect(options, same);
      expect(options.hashCode, same.hashCode);
      expect(options, isNot(options.copyWith(strokeWeight: 5)));
    });

    test("should return null for a payload that is not an object", () {
      // Assert
      expect(MPDirectionsRendererOptions.fromJson("[1,2]"), isNull);
      expect(MPDirectionsRendererOptions.fromJson(42), isNull);
    });

    test("should not force existing platform implementations to override",
        () async {
      // The options methods and finishGuidance carry a default body rather
      // than being abstract, so that adding them did not break subclasses
      // written before they existed. This subclass overrides none of them.
      final legacy = LegacyDirectionsRendererPlatform();

      // Assert
      expect(() => legacy.setOptions(const MPDirectionsRendererOptions()),
          throwsUnimplementedError);
      expect(() => legacy.getOptions(), throwsUnimplementedError);
      expect(() => legacy.clearOptions(), throwsUnimplementedError);
      expect(() => legacy.finishGuidance(null), throwsUnimplementedError);
    });

    test("should clear options without arguments", () async {
      // Act
      await platform.clearOptions();

      // Assert
      expectMethodCall("DRE_clearOptions");
      expect(mockMethodChannel.lastArguments, isNull);
    });
  });

  group("Camera Configuration", () {
    test("should set camera animation duration correctly", () async {
      // Act
      await platform.setCameraAnimationDuration(testDurationMs);

      // Assert
      expectMethodCall(
          "DRE_setCameraAnimationDuration", {"durationMs": testDurationMs});
    });

    test("should set camera view fit mode to north aligned", () async {
      // Act
      await platform.setCameraViewFitMode(MPCameraViewFitMode.northAligned);

      // Assert
      expectMethodCall("DRE_setCameraViewFitMode", {"cameraFitMode": 0});
    });

    test("should set camera view fit mode to first step aligned", () async {
      // Act
      await platform.setCameraViewFitMode(MPCameraViewFitMode.firstStepAligned);

      // Assert
      expectMethodCall("DRE_setCameraViewFitMode", {"cameraFitMode": 1});
    });

    test("should set camera view fit mode to start to end aligned", () async {
      // Act
      await platform
          .setCameraViewFitMode(MPCameraViewFitMode.startToEndAligned);

      // Assert
      expectMethodCall("DRE_setCameraViewFitMode", {"cameraFitMode": 2});
    });

    test("should set camera view fit mode to none", () async {
      // Act
      await platform.setCameraViewFitMode(MPCameraViewFitMode.none);

      // Assert
      expectMethodCall("DRE_setCameraViewFitMode", {"cameraFitMode": 3});
    });
  });

  group("Event Listeners", () {
    test("should set leg selected listener successfully", () async {
      bool listenerCalled = false;
      int? receivedLegIndex;

      // Arrange
      void testListener(int legIndex) {
        listenerCalled = true;
        receivedLegIndex = legIndex;
      }

      // Act
      await platform.setOnLegSelectedListener(testListener);

      // Assert
      expectMethodCall("DRE_setOnLegSelectedListener");

      // Note: We can't directly test the private _listenerHandler method,
      // but we can verify the listener is set up correctly
      expect(listenerCalled, false); // Should not be called yet
    });

    test("should handle null leg selected listener", () async {
      // Act
      await platform.setOnLegSelectedListener(null);

      // Assert
      expectMethodCall("DRE_setOnLegSelectedListener");
    });
  });

  group("Icon Configuration", () {
    test("should set default route stop icon successfully", () async {
      // Act
      await platform.setDefaultRouteStopIcon(testDefaultIcon);

      // Assert
      expectMethodCall("DRE_setDefaultRouteStopIcon", {"icon": "default_icon"});
    });
  });

  group("Edge Cases and Error Handling", () {
    test("should handle different animation durations", () async {
      const durations = [0, 1000, 5000, 10000];

      for (final duration in durations) {
        await platform.setAnimatedPolyline(true, false, duration);
        expectMethodCall("DRE_setAnimatedPolyline",
            {"animated": true, "repeating": false, "durationMs": duration});
      }
    });

    test("should handle different leg indices", () async {
      const indices = [0, 1, 5, 10];

      for (final index in indices) {
        await platform.selectLegIndex(index);
        expectMethodCall("DRE_selectLegIndex", {"legIndex": index});
      }
    });

    test("should handle different color combinations", () async {
      final colorPairs = [
        [
          Color.fromRGBO(255, 255, 255, 1.0),
          Color.fromRGBO(0, 0, 0, 1.0)
        ], // White/Black
        [
          Color.fromRGBO(0, 255, 0, 1.0),
          Color.fromRGBO(255, 0, 255, 1.0)
        ], // Green/Magenta
      ];

      for (final colors in colorPairs) {
        await platform.setPolyLineColors(colors[0], colors[1]);
        expectMethodCall("DRE_setPolyLineColors", {
          "foreground": colors[0].toRGBString(),
          "background": colors[1].toRGBString()
        });
      }
    });

    test("should handle all camera view fit modes", () async {
      const modes = [
        MPCameraViewFitMode.northAligned,
        MPCameraViewFitMode.firstStepAligned,
        MPCameraViewFitMode.startToEndAligned,
        MPCameraViewFitMode.none,
      ];
      const expectedValues = [0, 1, 2, 3];

      for (int i = 0; i < modes.length; i++) {
        await platform.setCameraViewFitMode(modes[i]);
        expectMethodCall(
            "DRE_setCameraViewFitMode", {"cameraFitMode": expectedValues[i]});
      }
    });

    test("should handle boolean variations for show route leg buttons",
        () async {
      // Test true
      await platform.showRouteLegButtons(true);
      expectMethodCall("DRE_showRouteLegButtons", {"show": true});

      // Test false
      await platform.showRouteLegButtons(false);
      expectMethodCall("DRE_showRouteLegButtons", {"show": false});
    });

    test("should handle animation parameter combinations", () async {
      final combinations = [
        [true, true, 2000],
        [true, false, 3000],
        [false, true, 1000],
        [false, false, 0],
      ];

      for (final combo in combinations) {
        await platform.setAnimatedPolyline(
            combo[0] as bool, combo[1] as bool, combo[2] as int);
        expectMethodCall("DRE_setAnimatedPolyline", {
          "animated": combo[0],
          "repeating": combo[1],
          "durationMs": combo[2]
        });
      }
    });
  });

  group("Special Methods", () {
    test("should handle useContentOfNearbyLocations as no-op", () async {
      // Act - This is currently a no-op method
      await platform.useContentOfNearbyLocations();

      // Assert - Method should complete without error
      // No method channel call is expected since it's a no-op
      expect(
          mockMethodChannel.invokedMethods.isEmpty ||
              !mockMethodChannel.invokedMethods
                  .contains("useContentOfNearbyLocations"),
          true);
    });
  });
}

/// A platform implementation from before the options methods existed. The
/// noSuchMethod forwarder satisfies every abstract member, so what this class
/// does implement is exactly what the interface provides a body for.
class LegacyDirectionsRendererPlatform extends DirectionsRendererPlatform {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Mock class to track method channel calls for testing
class MockMethodChannel {
  final List<String> invokedMethods = [];
  Map<String, dynamic>? lastArguments;
}

/// Mock implementation of MPRouteStopIconConfigInterface for testing
class MockRouteStopIconConfig implements MPRouteStopIconConfigInterface {
  final String iconPath;

  MockRouteStopIconConfig(this.iconPath);

  @override
  Uri getImage() => Uri.parse(iconPath);
}
