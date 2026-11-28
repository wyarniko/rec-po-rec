import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:recporec_lints/src/no_hardcoded_colors.dart';

final plugin = RecPoRecLintsPlugin();

class RecPoRecLintsPlugin extends Plugin {
  @override
  String get name => 'recporec_lints';

  @override
  void register(PluginRegistry registry) {
    // A warning, so it is on without being listed in analysis options.
    registry.registerWarningRule(NoHardcodedColors());
  }
}
