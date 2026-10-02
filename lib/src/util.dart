part of 'package:mapsindoors_platform_interface/platform_library.dart';

@immutable
class DynamicObjectId {
  /// Creates an immutable object in MapsIndoors.
  const DynamicObjectId(this.value);

  /// The value of the id.
  final String value;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is DynamicObjectId && value == other.value;
  }

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() {
    return '${objectRuntimeType(this, 'MapsObjectId')}($value)';
  }
}

extension StringColorExtensions on String {
  /// Parses a `#rrggbb` or `#aarrggbb` string. A colour without an alpha channel is made opaque, rather than the fully transparent colour a plain parse of six hex digits would produce.
  ///
  /// Throws a [FormatException] for anything else.
  Color toColor() =>
      _colorFromHex(this) ??
      (throw FormatException("Not a #rrggbb or #aarrggbb colour", this));
}

/// Parses a `#rrggbb` or `#aarrggbb` string, with or without the `#`, and returns null for anything else, including a value that is not a string at all. A colour without an alpha channel is made opaque.
Color? _colorFromHex(Object? value) {
  if (value is! String) {
    return null;
  }
  final hex = value.startsWith("#") ? value.substring(1) : value;
  // Exactly six or eight digits. Anything longer parses fine and is then masked to 32 bits by Color, which yields a silently wrong colour.
  if (hex.length != 6 && hex.length != 8) {
    return null;
  }
  final parsed = int.tryParse(hex, radix: 16);
  if (parsed == null) {
    return null;
  }
  return Color(hex.length == 8 ? parsed : parsed | 0xFF000000);
}

// ignore_for_file: deprecated_member_use

extension ColorStringExtensions on Color {
  String toRGBString() {
    // RGB hex string for both platforms, disregarding alpha channel
    // Extract RGB components from the color value (ARGB format)
    final int red = (value >> 16) & 0xFF;
    final int green = (value >> 8) & 0xFF;
    final int blue = value & 0xFF;
    return '#${((red << 16) + (green << 8) + blue).toRadixString(16).padLeft(6, '0')}';
  }
}

abstract class DynamicObject<T extends DynamicObjectId> {
  const DynamicObject();
  T get id;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is DynamicObject && id == other.id;
  }

  @override
  int get hashCode => id.hashCode;
}

abstract class MapsIndoorsObject {
  const MapsIndoorsObject();
  Map<String, dynamic> toJson();
  String _jsonEncode() => jsonEncode(toJson());
}

/// for use with MapsIndoors objects
List<T> convertMIList<T>(List<dynamic> data, T? Function(dynamic) fromJson) {
  final List<T> list = List.empty(growable: true);
  for (final item in data) {
    final T? convert = fromJson(item);
    if (convert != null) {
      list.add(convert);
    }
  }
  return list;
}

/// for use with MapsIndoors objects
List<T>? convertNullableMIList<T>(
    List<dynamic>? data, T? Function(dynamic) fromJson) {
  if (data == null) {
    return null;
  }
  final List<T> list = List.empty(growable: true);
  for (final item in data) {
    final T? convert = fromJson(item);
    if (convert != null) {
      list.add(convert);
    }
  }
  return list;
}

String convertMIListToJson(List<MapsIndoorsObject> objects) {
  return jsonEncode(List.from(objects.map((e) => e.toJson())));
}

/// for use with dart default types
List<T> convertJsonArray<T>(List<dynamic> json) {
  return json.map((e) => e as T).toList();
}

/// for use with dart default types
List<List<T>> convertJson2dArray<T>(List<dynamic> json) {
  return json.map((e) {
    if (e is List<dynamic>) {
      return convertJsonArray<T>(e);
    } else {
      return [] as List<T>;
    }
  }).toList();
}

/// for use with dart default types
List<List<List<T>>> convertJson3dArray<T>(List<dynamic> json) {
  return json.map((e) {
    if (e is List<dynamic>) {
      return convertJson2dArray<T>(e);
    } else {
      return [] as List<List<T>>;
    }
  }).toList();
}

/// for use with dart default types
List<List<List<List<T>>>> convertJson4dArray<T>(List<dynamic> json) {
  return json.map((e) {
    if (e is List<dynamic>) {
      return convertJson3dArray<T>(e);
    } else {
      return [] as List<List<List<T>>>;
    }
  }).toList();
}
