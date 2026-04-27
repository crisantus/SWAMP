// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [BottomNavScreen]
class BottomNavRoute extends PageRouteInfo<void> {
  const BottomNavRoute({List<PageRouteInfo>? children})
    : super(BottomNavRoute.name, initialChildren: children);

  static const String name = 'BottomNavRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const BottomNavScreen();
    },
  );
}

/// generated route for
/// [DocumentListScreen]
class DocumentListRoute extends PageRouteInfo<void> {
  const DocumentListRoute({List<PageRouteInfo>? children})
    : super(DocumentListRoute.name, initialChildren: children);

  static const String name = 'DocumentListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const DocumentListScreen();
    },
  );
}

/// generated route for
/// [TaskBoardScreen]
class TaskBoardRoute extends PageRouteInfo<void> {
  const TaskBoardRoute({List<PageRouteInfo>? children})
    : super(TaskBoardRoute.name, initialChildren: children);

  static const String name = 'TaskBoardRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const TaskBoardScreen();
    },
  );
}
