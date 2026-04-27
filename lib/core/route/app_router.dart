import 'package:auto_route/auto_route.dart';
import 'package:polymarq_flutter_assessment/presentation/screens/tasks/task_board_screen.dart';
import 'package:polymarq_flutter_assessment/presentation/screens/documents/document_list_screen.dart';
import 'package:polymarq_flutter_assessment/presentation/screens/bottom_nav_screen.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AppRouter extends RootStackRouter {


  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: BottomNavRoute.page, initial: true),
    AutoRoute(page: TaskBoardRoute.page),
    AutoRoute(page: DocumentListRoute.page),
  ];
}
