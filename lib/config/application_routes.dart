import 'package:flutter/material.dart';

import '../views/accueil_application.dart';

class ApplicationRoutes {
  ApplicationRoutes._();

  static const String accueil = '/';

  static Map<String, WidgetBuilder> get routes {
    return {
      accueil: (context) => const AccueilApplication(),
    };
  }
}
