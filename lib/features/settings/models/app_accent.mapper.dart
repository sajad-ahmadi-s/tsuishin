// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'app_accent.dart';

class AppAccentMapper extends EnumMapper<AppAccent> {
  AppAccentMapper._();

  static AppAccentMapper? _instance;
  static AppAccentMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = AppAccentMapper._());
    }
    return _instance!;
  }

  static AppAccent fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  AppAccent decode(dynamic value) {
    switch (value) {
      case r'themeDefault':
        return AppAccent.themeDefault;
      case r'blue':
        return AppAccent.blue;
      case r'teal':
        return AppAccent.teal;
      case r'green':
        return AppAccent.green;
      case r'amber':
        return AppAccent.amber;
      case r'coral':
        return AppAccent.coral;
      case r'rose':
        return AppAccent.rose;
      case r'violet':
        return AppAccent.violet;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(AppAccent self) {
    switch (self) {
      case AppAccent.themeDefault:
        return r'themeDefault';
      case AppAccent.blue:
        return r'blue';
      case AppAccent.teal:
        return r'teal';
      case AppAccent.green:
        return r'green';
      case AppAccent.amber:
        return r'amber';
      case AppAccent.coral:
        return r'coral';
      case AppAccent.rose:
        return r'rose';
      case AppAccent.violet:
        return r'violet';
    }
  }
}

extension AppAccentMapperExtension on AppAccent {
  String toValue() {
    AppAccentMapper.ensureInitialized();
    return MapperContainer.globals.toValue<AppAccent>(this) as String;
  }
}

