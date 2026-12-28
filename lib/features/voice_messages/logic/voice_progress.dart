import 'dart:math';

List<double> voicePeaks(List<int> samples) {
  if (samples.isEmpty) return const [];
  final bins = List<int>.filled(40, 0);
  for (var i = 0; i < samples.length; i++) {
    final bin = i * bins.length ~/ samples.length;
    bins[bin] = max(bins[bin], samples[i].abs());
  }
  final peak = max(1, bins.reduce(max));
  return List.unmodifiable(bins.map((value) => sqrt(value / peak)));
}

double nextVoiceSpeed(double speed) => switch (speed) {
  1 => 1.5,
  1.5 => 2,
  _ => 1,
};
Duration voicePosition(int duration, double fraction) =>
    Duration(milliseconds: (duration * fraction.clamp(0, 1)).round());
