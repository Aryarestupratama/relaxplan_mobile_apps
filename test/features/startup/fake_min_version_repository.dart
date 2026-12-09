import 'package:relaxplan/features/startup/data/min_version_repository.dart';

/// Pengganti [MinVersionRepository] tanpa jaringan.
class FakeMinVersionRepository implements MinVersionRepository {
  FakeMinVersionRepository(this.answer);

  Future<String?> Function() answer;
  int calls = 0;

  @override
  Future<String?> fetchMinAppVersion() {
    calls++;
    return answer();
  }
}
