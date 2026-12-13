class PressureConverter {
  static const double mmHgPerHpa = 0.750061683;
  static double hPaToMmHg(double value) => value * mmHgPerHpa;
  static double mmHgToHpa(double value) => value / mmHgPerHpa;
}
