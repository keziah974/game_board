import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../theme_cubit.dart';
import '../theme_model.dart';
import 'cyber_logo.dart';
import 'ember_logo.dart';
import 'nova_logo.dart';

/// Logo animé correspondant au thème actif :
/// - Cyber : [CyberLogo]
/// - Ember : [EmberLogo]
/// - Nova  : [NovaLogo]
class ThemedLogo extends StatelessWidget {
  const ThemedLogo({super.key, this.width = 320, this.height = 80});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        switch (themeType) {
          case AppThemeType.cyber:
            return CyberLogo(width: width, height: height);
          case AppThemeType.ember:
            return EmberLogo(width: width, height: height);
          case AppThemeType.nova:
            return NovaLogo(width: width, height: height);
        }
      },
    );
  }
}
