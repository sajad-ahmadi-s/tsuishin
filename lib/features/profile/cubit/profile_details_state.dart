part of 'profile_details_cubit.dart';

enum ProfileDetailsStatus { initial, loading, success, saved, invalid, error }

@MappableClass(generateMethods: GenerateMethods.copy)
final class ProfileDetailsState with ProfileDetailsStateMappable {
  const ProfileDetailsState({
    this.status = ProfileDetailsStatus.initial,
    this.details,
  });

  final ProfileDetailsStatus status;
  final ProfileDetails? details;
}
