import 'package:get/get.dart';

import '../../modules/alert/alert_binding.dart';
import '../../modules/alert/alert_view.dart';
import '../../modules/auth/auth_binding.dart';
import '../../modules/auth/welcome_view.dart';
import '../../modules/history/history_binding.dart';
import '../../modules/history/history_view.dart';
import '../../modules/home/home_binding.dart';
import '../../modules/home/home_view.dart';
import '../../modules/lock/lock_binding.dart';
import '../../modules/lock/lock_view.dart';
import '../../modules/settings/settings_binding.dart';
import '../../modules/settings/settings_view.dart';
import '../../modules/vehicle/add_vehicle_view.dart';
import '../../modules/vehicle/qr_view.dart';
import '../../modules/vehicle/vehicle_binding.dart';
import '../../modules/account/apply_view.dart';
import '../../modules/account/account_binding.dart';
import '../../modules/lot/lot_binding.dart';
import '../../modules/lot/lot_view.dart';
import '../../modules/police/police_binding.dart';
import '../../modules/police/police_case_view.dart';
import '../../modules/police/police_home_view.dart';
import '../../modules/police/police_report_view.dart';
import '../../modules/police/police_scan_view.dart';
import '../../modules/permit/permit_binding.dart';
import '../../modules/permit/redeem_view.dart';
import '../../modules/lot/lot_check_view.dart';
import '../../modules/police/hotspot_view.dart';
import 'app_routes.dart';

abstract class AppPages {
  static final pages = <GetPage>[
    GetPage(name: AppRoutes.welcome, page: () => const WelcomeView(), binding: AuthBinding()),
    GetPage(name: AppRoutes.lock, page: () => const LockView(), binding: LockBinding()),
    GetPage(name: AppRoutes.home, page: () => const HomeView(), binding: HomeBinding()),
    GetPage(name: AppRoutes.addVehicle, page: () => const AddVehicleView(), binding: AddVehicleBinding()),
    GetPage(name: AppRoutes.qr, page: () => const QrView(), binding: QrBinding()),
    GetPage(name: AppRoutes.history, page: () => const HistoryView(), binding: HistoryBinding()),
    GetPage(name: AppRoutes.alert, page: () => const AlertView(), binding: AlertBinding()),
    GetPage(name: AppRoutes.settings, page: () => const SettingsView(), binding: SettingsBinding()),
    GetPage(name: AppRoutes.apply, page: () => const ApplyView(), binding: ApplyBinding()),

    // Phase 2
    GetPage(name: AppRoutes.policeHome, page: () => const PoliceHomeView(), binding: PoliceHomeBinding()),
    GetPage(name: AppRoutes.policeScan, page: () => const PoliceScanView(), binding: PoliceScanBinding()),
    GetPage(name: AppRoutes.policeReport, page: () => const PoliceReportView(), binding: PoliceReportBinding()),
    GetPage(name: AppRoutes.policeCase, page: () => const PoliceCaseView(), binding: PoliceCaseBinding()),
    GetPage(name: AppRoutes.lotHome, page: () => const LotView(), binding: LotBinding()),

    // Phase 3
    GetPage(name: AppRoutes.lotCheck, page: () => const LotCheckView(), binding: LotCheckBinding()),
    GetPage(name: AppRoutes.permitRedeem, page: () => const RedeemView(), binding: RedeemBinding()),
    GetPage(name: AppRoutes.policeHotspots, page: () => const HotspotView(), binding: HotspotBinding()),
  ];
}
