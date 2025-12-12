// lib/services/realtime_update_service.dart
import 'dart:async';
import 'dart:math';
import 'local_data_service.dart';

class RealtimeUpdateService {
  static final RealtimeUpdateService _instance = RealtimeUpdateService._();
  factory RealtimeUpdateService() => _instance;
  RealtimeUpdateService._();

  final _controller = StreamController<DateTime>.broadcast();
  Timer? _timer;

  Stream<DateTime> get onTick => _controller.stream;

  void start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      _applyDatasetUpdates();
      _controller.add(DateTime.now());
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _applyDatasetUpdates() {
    final rng = Random();
    final tutors = LocalDataService.getLiveTutors();
    for (var i = 0; i < tutors.length; i++) {
      final t = tutors[i];
      // jitter rating slightly within [3.5, 5.0]
      final dr = (rng.nextDouble() - 0.5) * 0.1;
      final newRating = (t.rating + dr).clamp(3.5, 5.0);
      // simulate popularity drift
      final dp = (rng.nextDouble() - 0.4) * 2.0;
      final newPopularity = (LocalDataService.popularity[t.id] ?? 0) + dp;
      LocalDataService.popularity[t.id] = newPopularity.clamp(0.0, 100.0);
      // write back tutor with updated rating (immutability: rebuild)
      tutors[i] = LocalDataService.updateTutorRating(t, newRating);
    }
    LocalDataService.setLiveTutors(tutors);
  }
}
