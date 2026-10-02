/// Tests for the base-map tile cache channel.
///
/// The progress tests drive the native -> Dart direction with `handlePlatformMessage`, which nothing
/// else in this package does, because a progress callback is the only signal a caching UI has.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapsindoors_platform_interface/platform_library.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MethodChannelDataSetCache platform;
  late MockMethodChannel mockMethodChannel;

  const MethodChannel channel = MethodChannel('DataSetCacheMethodChannel');

  const customStyleUri = "mapbox://styles/mapspeople/clrakuu6s003j01pf11uz5d45";

  /// Holds `DSC_synchronizeBaseMapTiles` open, so progress can be delivered and a second call
  /// attempted while the first is still in flight.
  Completer<Object?>? syncGate;

  // Helper functions
  void expectMethodCall(String methodName, [Map<String, dynamic>? arguments]) {
    expect(mockMethodChannel.invokedMethods.last, methodName);
    if (arguments != null) {
      expect(mockMethodChannel.lastArguments, arguments);
    }
  }

  /// Simulates the native side reporting progress on the same channel.
  Future<void> pushProgress(num fraction) =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
              channel.name,
              const StandardMethodCodec().encodeMethodCall(
                  MethodCall('onBaseMapCacheProgress', {'fraction': fraction})),
              null);

  setUp(() {
    platform = MethodChannelDataSetCache();
    mockMethodChannel = MockMethodChannel();
    syncGate = null;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      mockMethodChannel.invokedMethods.add(call.method);
      mockMethodChannel.lastArguments = call.arguments != null
          ? Map<String, dynamic>.from(call.arguments as Map)
          : null;
      switch (call.method) {
        case "DSC_isBaseMapCachingSupported":
          return true;
        case "DSC_enableBaseMapCaching":
          return null;
        case "DSC_synchronizeBaseMapTiles":
          return syncGate == null ? null : await syncGate!.future;
        default:
          fail('Unexpected method call: ${call.method}');
      }
    });
  });

  group("Capability", () {
    test("should report caching as supported", () async {
      // Act
      final supported = await platform.isBaseMapCachingSupported();

      // Assert
      expect(supported, true);
      expectMethodCall("DSC_isBaseMapCachingSupported");
    });

    test("should report unsupported without throwing on a null reply",
        () async {
      // Arrange - the Google flavour, and any platform that answers nothing
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        mockMethodChannel.invokedMethods.add(call.method);
        return null;
      });

      // Act & Assert
      expect(await platform.isBaseMapCachingSupported(), false);
    });
  });

  group("Enabling", () {
    test("should send the MapsIndoors default style and the full scope",
        () async {
      // Act
      final error = await platform.enableBaseMapCaching(
          const MPMapboxStyleSource.mapsIndoorsDefault(),
          MPDataSetCachingScope.full);

      // Assert
      expect(error, isNull);
      expectMethodCall("DSC_enableBaseMapCaching");
      expect(jsonDecode(mockMethodChannel.lastArguments!["styleSource"]),
          {"type": "mapsIndoorsDefault"});
      expect(mockMethodChannel.lastArguments!["scope"], "FULL");
    });

    test("should send a custom style URI", () async {
      // Act
      await platform.enableBaseMapCaching(
          const MPMapboxStyleSource.custom(customStyleUri),
          MPDataSetCachingScope.basic);

      // Assert
      expect(jsonDecode(mockMethodChannel.lastArguments!["styleSource"]),
          {"type": "custom", "styleUri": customStyleUri});
      expect(mockMethodChannel.lastArguments!["scope"], "BASIC");
    });

    test("should map the unsupported-provider error", () async {
      // Arrange
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        mockMethodChannel.invokedMethods.add(call.method);
        if (call.method == "DSC_enableBaseMapCaching") {
          return jsonEncode({
            "code": MPError.baseMapCachingNotSupported,
            "message": "The Google Maps provider cannot cache base-map tiles"
          });
        }
        return null;
      });

      // Act
      final error = await platform.enableBaseMapCaching(
          const MPMapboxStyleSource.mapsIndoorsDefault(),
          MPDataSetCachingScope.full);

      // Assert
      expect(error, isNotNull);
      expect(error!.code, 9000);
      expect(error.message, contains("cannot cache base-map tiles"));
    });

    test("should map the not-registered error", () async {
      // Arrange
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        mockMethodChannel.invokedMethods.add(call.method);
        if (call.method == "DSC_enableBaseMapCaching") {
          return jsonEncode({
            "code": MPError.baseMapCachingNotRegistered,
            "message": "Base-map tile caching needs a MapsIndoors map view"
          });
        }
        return null;
      });

      // Act
      final error = await platform.enableBaseMapCaching(
          const MPMapboxStyleSource.mapsIndoorsDefault(),
          MPDataSetCachingScope.full);

      // Assert
      expect(error?.code, 9001);
    });
  });

  group("Synchronizing", () {
    test("should complete with no error", () async {
      // Act
      final error = await platform.synchronizeBaseMapTiles(null);

      // Assert
      expect(error, isNull);
      expectMethodCall("DSC_synchronizeBaseMapTiles");
    });

    test("should deliver progress to the listener", () async {
      // Arrange
      final fractions = <double>[];
      final gate = Completer<Object?>();
      syncGate = gate;

      // Act
      final pending = platform.synchronizeBaseMapTiles(fractions.add);
      await pushProgress(0.25);
      await pushProgress(1);
      gate.complete(null);

      // Assert
      expect(await pending, isNull);
      expect(fractions, [0.25, 1.0]);
    });

    test("should clear the progress listener once finished", () async {
      // Arrange
      final fractions = <double>[];
      expect(await platform.synchronizeBaseMapTiles(fractions.add), isNull);

      // Act - a late progress message, which the native side should no longer send
      await pushProgress(0.5);

      // Assert
      expect(fractions, isEmpty);
    });

    test("should reject a second synchronization while one is running",
        () async {
      // Arrange
      final gate = Completer<Object?>();
      syncGate = gate;
      final first = platform.synchronizeBaseMapTiles(null);

      // Act & Assert
      await expectLater(
          platform.synchronizeBaseMapTiles(null), throwsStateError);

      gate.complete(null);
      expect(await first, isNull);
    });

    test("should allow a new synchronization after one completes", () async {
      // Arrange
      expect(await platform.synchronizeBaseMapTiles(null), isNull);

      // Act & Assert - the guard must not latch
      expect(await platform.synchronizeBaseMapTiles(null), isNull);
    });

    test("should map an error reported by the native side", () async {
      // Arrange
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        mockMethodChannel.invokedMethods.add(call.method);
        if (call.method == "DSC_synchronizeBaseMapTiles") {
          return jsonEncode(
              {"code": MPError.networkError, "message": "No network"});
        }
        return null;
      });

      // Act
      final error = await platform.synchronizeBaseMapTiles(null);

      // Assert
      expect(error?.code, MPError.networkError);
      expect(error?.message, "No network");
    });
  });

  group("MPDataSetCachingScope", () {
    test("should round-trip every value", () {
      for (final scope in MPDataSetCachingScope.values) {
        expect(MPDataSetCachingScope.fromValue(scope.value), scope);
        expect(scope.toJson(), scope.value);
      }
    });

    test("should reject an unknown value", () {
      expect(() => MPDataSetCachingScope.fromValue("HUGE"),
          throwsA(isA<ArgumentError>()));
    });
  });
}

/// Mock class to track method channel calls for testing
class MockMethodChannel {
  final List<String> invokedMethods = [];
  Map<String, dynamic>? lastArguments;
}
