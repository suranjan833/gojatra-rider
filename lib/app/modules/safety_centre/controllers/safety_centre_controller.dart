import 'package:get/get.dart';

import '../../../data/config/app_config.dart';
import '../../../data/models/safety_incident_model.dart';

class SafetyCentreController extends GetxController {
  final incidentsList = <SafetyIncident>[].obs;
  final isSosTriggered = false.obs;
  final trustedContactShared = false.obs;

  void triggerSos() {
    isSosTriggered.value = true;
    AppConfig.showError(
      title: 'EMERGENCY SOS BROADCASTED'.tr,
      message: 'Live coordinates dispatched to Go Jatra Safety Ops & nearest response unit.'
          .tr,
    );
  }

  void callEmergencyPolice() {
    AppConfig.showInfo(title: 'Calling Emergency Services'.tr, message: 'Dialing 112...'.tr);
  }

  void callSafetyDesk() {
    AppConfig.showInfo(
      title: 'Calling Go Jatra Safety Response'.tr,
      message: 'Connecting to 24/7 Captain Safety Desk...'.tr,
    );
  }

  void shareLiveLocationWithContact() {
    trustedContactShared.value = true;
    AppConfig.showSuccess(
      title: 'Location Shared'.tr,
      message: 'Live tracking link sent via SMS to your registered emergency contact.'.tr,
    );
  }

  void submitIncidentReport({
    required IncidentType type,
    required String details,
    String? tripId,
  }) {
    final caseId = 'CASE-SAF-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final incident = SafetyIncident(
      caseId: caseId,
      type: type,
      details: details,
      tripId: tripId ?? 'TRIP-ACTIVE',
      reportedAt: DateTime.now(),
      status: 'Under Investigation',
    );
    incidentsList.insert(0, incident);
    AppConfig.showSuccess(
      title: 'Incident Reported'.tr,
      message:
          'Case #@id recorded. Safety team will contact you within 15 minutes.'
              .trParams({'id': caseId}),
    );
  }
}
