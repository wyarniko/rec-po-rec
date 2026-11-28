import 'package:integration_test/integration_test_driver.dart';

/// Host-side driver for `make perf`: runs an integration test in profile
/// mode on a real device and writes its reported data to build/.
Future<void> main() => integrationDriver();
