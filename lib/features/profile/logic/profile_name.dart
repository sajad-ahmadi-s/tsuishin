String? validatedProfileName(String input) {
  final name = input.trim();
  if (name.isEmpty || name.runes.length > 80) return null;
  return name;
}
