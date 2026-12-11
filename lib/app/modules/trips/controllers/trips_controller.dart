import 'package:get/get.dart';

import '../../../data/models/trip_record_model.dart';
import '../../../data/services/rider_api_service.dart';

enum TripsFilter {
  all,
  completed,
  cancelled,
}

class TripsController extends GetxController {
  final tripsList = <TripRecord>[].obs;
  final selectedFilter = TripsFilter.all.obs;
  final selectedTrip = Rxn<TripRecord>();

  // Quality metrics (populated from live API)
  final captainRating = 5.0.obs;
  final totalTrips = 0.obs;
  final acceptanceRate = 100.0.obs;
  final cancellationRate = 0.0.obs;
  final onTimePickupRate = 100.0.obs;

  @override
  void onInit() {
    super.onInit();
    if (RiderApiService.instance.authToken != null &&
        RiderApiService.instance.authToken!.isNotEmpty) {
      fetchTrips();
    }
  }

  Future<void> fetchTrips() async {
    final res = await RiderApiService.instance.getDashboard();
    if (!res.success || res.data == null) return;

    final stats = res.data!['stats'] as Map<String, dynamic>?;
    if (stats != null) {
      captainRating.value =
          double.tryParse('${stats['rating'] ?? 5.0}') ?? 5.0;
      totalTrips.value = int.tryParse('${stats['total_trips'] ?? 0}') ?? 0;
      acceptanceRate.value =
          double.tryParse('${stats['acceptance_rate'] ?? 100.0}') ?? 100.0;
      cancellationRate.value =
          double.tryParse('${stats['cancellation_rate'] ?? 0.0}') ?? 0.0;
    }

    final tripsRaw = res.data!['trips'];
    if (tripsRaw is List) {
      tripsList.assignAll(
        tripsRaw
            .whereType<Map<String, dynamic>>()
            .map(TripRecord.fromJson),
      );
    }
  }

  void setFilter(TripsFilter filter) {
    selectedFilter.value = filter;
  }

  List<TripRecord> get filteredTrips {
    if (selectedFilter.value == TripsFilter.completed) {
      return tripsList.where((t) => t.status == TripStatus.completed).toList();
    } else if (selectedFilter.value == TripsFilter.cancelled) {
      return tripsList.where((t) => t.status != TripStatus.completed).toList();
    }
    return tripsList;
  }

  void selectTrip(TripRecord trip) {
    selectedTrip.value = trip;
  }
}
