import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapsindoors_platform_interface/platform_library.dart';

void main() {
  group("toColor", () {
    test("should make a six digit colour opaque", () {
      // Both native SDKs send six digits, which a plain parse would decode as alpha 0
      expect("#3071D9".toColor(), const Color(0xFF3071D9));
      expect("#ffffff".toColor(), const Color(0xFFFFFFFF));
      expect("#000000".toColor(), const Color(0xFF000000));
    });

    test("should keep the alpha of an eight digit colour", () {
      expect("#80EF4444".toColor(), const Color(0x80EF4444));
      expect("#00ff0000".toColor(), const Color(0x00FF0000));
    });

    test("should accept a colour without the leading #", () {
      expect("ff0000".toColor(), const Color(0xFFFF0000));
    });

    test("should throw on anything that is not six or eight hex digits", () {
      for (final malformed in [
        "",
        "#",
        "#fff",
        "#ff00",
        "#1234567",
        "#123456789",
        "#gg0000",
        "red",
      ]) {
        expect(() => malformed.toColor(), throwsFormatException,
            reason: malformed);
      }
    });

    test("should round trip through toRGBString", () {
      expect(const Color(0xFF3071D9).toRGBString().toColor(),
          const Color(0xFF3071D9));
    });
  });
}
