import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/category_provider.dart';
import '../providers/dashboard_provider.dart';
import '../providers/reports_provider.dart';
import '../providers/transaction_provider.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'main_shell.dart';

/// Decides which screen to show: loading, Login, or the main app.
/// It also loads the user's data after login and clears it after logout.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _dataForUser; // which user the loaded data belongs to

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final userId = auth.user?.id;

    if (!auth.initializing && userId != _dataForUser) {
      _dataForUser = userId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final categories = context.read<CategoryProvider>();
        final transactions = context.read<TransactionProvider>();
        final dashboard = context.read<DashboardProvider>();
        final reports = context.read<ReportsProvider>();
        if (userId == null) {
          categories.clear();
          transactions.clear();
          dashboard.clear();
          reports.clear();
        } else {
          categories.load();
          transactions.load();
          dashboard.load();
          reports.load();
        }
      });
    }

    if (auth.initializing) {
      return const Scaffold(
        backgroundColor: AppColors.teal,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }
    return auth.isLoggedIn ? const MainShell() : const LoginScreen();
  }
}
