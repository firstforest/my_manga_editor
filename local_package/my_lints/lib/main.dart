import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:my_lints/src/rules/firebase_only_in_service.dart';
import 'package:my_lints/src/rules/layer_dependency.dart';
import 'package:my_lints/src/rules/model_boundary.dart';
import 'package:my_lints/src/rules/no_raw_color.dart';
import 'package:my_lints/src/rules/ui_model_location.dart';

final plugin = MyLintsPlugin();

class MyLintsPlugin extends Plugin {
  @override
  String get name => 'my_lints';

  @override
  void register(PluginRegistry registry) {
    registry.registerWarningRule(LayerDependency());
    registry.registerWarningRule(FirebaseOnlyInService());
    registry.registerWarningRule(ModelBoundary());
    registry.registerWarningRule(NoRawColor());
    registry.registerWarningRule(UiModelLocation());
  }
}
