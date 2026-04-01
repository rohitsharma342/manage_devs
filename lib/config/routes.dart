import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/task_creation_screen.dart';
import '../screens/team_member_profile_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/profile_screen.dart';
import '../models/task_model.dart';
import '../models/team_member_model.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String taskCreation = '/task-creation';
  static const String taskEdit = '/task-edit';
  static const String teamMemberProfile = '/team-member-profile';
  static const String notifications = '/notifications';
  static const String profile = '/profile';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      case taskCreation:
        return MaterialPageRoute(builder: (_) => const TaskCreationScreen());
      case taskEdit:
        final task = settings.arguments as TaskModel;
        return MaterialPageRoute(
          builder: (_) => TaskCreationScreen(task: task),
        );
      case teamMemberProfile:
        final member = settings.arguments as TeamMemberModel;
        return MaterialPageRoute(
          builder: (_) => TeamMemberProfileScreen(member: member),
        );
      case notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}