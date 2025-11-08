import 'package:flutter/material.dart';
import '../presentation/security_dashboard/security_dashboard.dart';
import '../presentation/incident_response/incident_response.dart';
import '../presentation/biometric_authentication/biometric_authentication.dart';
import '../presentation/real_time_alerts/real_time_alerts.dart';
import '../presentation/threat_analysis_dashboard/threat_analysis_dashboard.dart';
import '../presentation/ml_model_performance/ml_model_performance.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String securityDashboard = '/security-dashboard';
  static const String incidentResponse = '/incident-response';
  static const String biometricAuthentication = '/biometric-authentication';
  static const String realTimeAlerts = '/real-time-alerts';
  static const String threatAnalysisDashboard = '/threat-analysis-dashboard';
  static const String mlModelPerformance = '/ml-model-performance';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SecurityDashboard(),
    securityDashboard: (context) => const SecurityDashboard(),
    incidentResponse: (context) => const IncidentResponse(),
    biometricAuthentication: (context) => const BiometricAuthentication(),
    realTimeAlerts: (context) => const RealTimeAlerts(),
    threatAnalysisDashboard: (context) => const ThreatAnalysisDashboard(),
    mlModelPerformance: (context) => const MlModelPerformance(),
    // TODO: Add your other routes here
  };
}
