import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../utils/money.dart';
import '../utils/snack.dart';
import '../widgets/screen_header.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  String? _saving; // the code being saved right now

  Future<void> _select(String code) async {
    final current = context.read<AuthProvider>().user?.currency;
    if (_saving != null) return;
    if (code == current) {
      Navigator.of(context).pop();
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = code);
    final error =
        await context.read<AuthProvider>().updateProfile(currency: code);
    if (!mounted) return;
    setState(() => _saving = null);
    if (error != null) {
      showSnack(context, error);
      return;
    }
    navigator.pop();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text('Currency set to $code')));
  }

  @override
  Widget build(BuildContext context) {
    final current = context.watch<AuthProvider>().user?.currency ?? 'PKR';

    return Scaffold(
      body: Column(
        children: [
          const ScreenHeader(
            title: 'Currency',
            subtitle: 'Used to show all amounts',
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              children: Money.names.entries.map((e) {
                final selected = e.key == current;
                return InkWell(
                  onTap: () => _select(e.key),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: const BoxDecoration(
                      border: Border(
                          bottom: BorderSide(color: AppColors.background)),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 48,
                          child: Text(Money.symbolOf(e.key),
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.teal)),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.value, style: AppText.bodyMedium),
                              Text(e.key, style: AppText.label),
                            ],
                          ),
                        ),
                        if (_saving == e.key)
                          const SizedBox(
                              width: 20,
                              height: 20,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2))
                        else if (selected)
                          const Icon(Icons.check_circle,
                              color: AppColors.teal),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
