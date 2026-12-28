enum AppTheme {
  system('System'),
  paper('Paper'),
  sand('Sand'),
  mist('Mist'),
  sage('Sage'),
  lavender('Lavender'),
  rose('Rose'),
  porcelain('Porcelain'),
  midnight('Midnight'),
  charcoal('Charcoal'),
  obsidian('Obsidian');

  const AppTheme(this.label);
  final String label;

  static AppTheme restore(String? value) =>
      values.where((theme) => theme.name == value).firstOrNull ?? system;
}
