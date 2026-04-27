import 'package:flutter/material.dart';
import 'package:polymarq_flutter_assessment/core/route/app_router.dart';
import 'package:polymarq_flutter_assessment/core/theme/theme.dart';

class SwampAssessmentApp extends StatefulWidget {
  const SwampAssessmentApp({super.key});

  @override
  State<SwampAssessmentApp> createState() => _SwampAssessmentAppState();
}

class _SwampAssessmentAppState extends State<SwampAssessmentApp> {
  final _appRouter = AppRouter();
  @override
  Widget build(BuildContext context) {
    
    return MaterialApp.router(title: 'SWAMP_', debugShowCheckedModeBanner: false, theme: AppTheme.lightTheme, routerConfig: _appRouter.config());
  }
}
