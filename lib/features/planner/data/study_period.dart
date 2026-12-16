/// Jam belajar favorit untuk Bagi dengan AI (FR-P012, OQ-P80). [key] adalah
/// nilai `preferred_period` di API-P003; jendela jamnya dihitung server.
enum StudyPeriod {
  morning('morning'),
  noon('noon'),
  afternoon('afternoon'),
  evening('evening');

  const StudyPeriod(this.key);

  final String key;

  /// `null` bila [key] bukan salah satu periode yang dikenal.
  static StudyPeriod? fromKey(Object? key) {
    for (final StudyPeriod period in StudyPeriod.values) {
      if (period.key == key) {
        return period;
      }
    }
    return null;
  }
}
