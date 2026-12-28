import 'package:dart_mappable/dart_mappable.dart';
part 'user_profile.mapper.dart';

@MappableClass()
class UserProfile with UserProfileMappable {
  const UserProfile(this.id, this.displayName, this.avatarUrl);
  final String id;
  final String displayName;
  final String? avatarUrl;
}
