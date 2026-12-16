/// Environment configuration. Swap values per flavour (dev / pilot / prod).
abstract class AppConfig {
  /// Base URL printed into every QR. Only a random token is appended – never
  /// a plate, name or phone number (FR-16).
  static const scanBaseUrl = 'https://parklink.app/v/';

  /// REST backend (used by a future HttpApiService).
  static const apiBaseUrl = 'https://api.parklink.app/v1';

  /// Default country calling code for the Islamabad pilot.
  static const defaultDialCode = '+92';

  static const maxVehicles = 3; // FR-6
}
