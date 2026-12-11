import 'package:flutter/widgets.dart';

/// 画面幅がこれ未満ならスマホ向けの配置にする (Material 3 の compact 幅)
const double compactWidthBreakpoint = 600;

/// 画面幅がスマホ向けの配置にする幅かどうか
bool isCompactWidth(BuildContext context) =>
    MediaQuery.sizeOf(context).width < compactWidthBreakpoint;
