abstract class AppRoutes {
  static const welcome = '/welcome';
  static const lock = '/lock';
  static const home = '/home';
  static const addVehicle = '/vehicle/add';
  static const qr = '/vehicle/qr';
  static const history = '/vehicle/history';
  static const alert = '/alert';
  static const settings = '/settings';
  static const apply = '/settings/apply';

  // Phase 2: police
  static const policeHome = '/police';
  static const policeScan = '/police/scan';
  static const policeReport = '/police/report';
  static const policeCase = '/police/case';
  static const policeHotspots = '/police/hotspots';

  // Phase 2: lot admin
  static const lotHome = '/lot';
  static const lotCheck = '/lot/check';
  static const permitRedeem = '/permit/redeem';
}
