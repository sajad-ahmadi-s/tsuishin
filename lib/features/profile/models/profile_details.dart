final class ProfileDetails {
  const ProfileDetails({
    this.email,
    this.birthDate,
    this.bio,
    this.shareEmail = false,
    this.shareBirthDate = false,
    this.shareBio = false,
  });

  final String? email;
  final DateTime? birthDate;
  final String? bio;
  final bool shareEmail;
  final bool shareBirthDate;
  final bool shareBio;

  @override
  bool operator ==(Object other) =>
      other is ProfileDetails &&
      email == other.email &&
      birthDate == other.birthDate &&
      bio == other.bio &&
      shareEmail == other.shareEmail &&
      shareBirthDate == other.shareBirthDate &&
      shareBio == other.shareBio;

  @override
  int get hashCode =>
      Object.hash(email, birthDate, bio, shareEmail, shareBirthDate, shareBio);

  ProfileDetails copyWith({
    DateTime? birthDate,
    bool clearBirthDate = false,
    String? bio,
    bool? shareEmail,
    bool? shareBirthDate,
    bool? shareBio,
  }) => ProfileDetails(
    email: email,
    birthDate: clearBirthDate ? null : birthDate ?? this.birthDate,
    bio: bio ?? this.bio,
    shareEmail: shareEmail ?? this.shareEmail,
    shareBirthDate: shareBirthDate ?? this.shareBirthDate,
    shareBio: shareBio ?? this.shareBio,
  );
}

abstract interface class ProfileDetailsRepository {
  Future<ProfileDetails> readDetails(String accountId);
  Future<void> saveDetails(ProfileDetails details);
}
