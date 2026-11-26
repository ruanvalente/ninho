/// Temporary destination for activities added from the detail screen.
///
/// It holds no child data and no persistence; the routine flows (#18/#19)
/// replace this implementation without changing the detail screen.
abstract class RoutineDraftRepository {
  Future<bool> contains(String activityId);

  Future<void> addActivity(String activityId);
}

class InMemoryRoutineDraftRepository implements RoutineDraftRepository {
  final Set<String> _activityIds = <String>{};

  List<String> get activityIds => List<String>.unmodifiable(_activityIds);

  @override
  Future<bool> contains(String activityId) async =>
      _activityIds.contains(activityId);

  @override
  Future<void> addActivity(String activityId) async {
    _activityIds.add(activityId);
  }
}
