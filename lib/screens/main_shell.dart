import 'package:flutter/material.dart';
import 'package:quick_actions/quick_actions.dart';

import 'home/home_screen.dart';
import 'plans/plans_screen.dart';
import 'profile/profile_screen.dart';
import 'settings/settings_screen.dart';
import 'wallet/wallet_screen.dart';

/// Contenedor principal que mantiene el [BottomNavigationBar] siempre visible.
///
/// Usa un [IndexedStack] para conservar el estado de cada pestaña al cambiar
/// entre ellas (no se reconstruyen ni pierden su scroll/estado).
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex = widget.initialIndex;

  // Las 4 pantallas que forman parte de la navegación principal.
  late final List<Widget> _screens = [
    HomeScreen(onSelectTab: _onTap),
    PlansScreen(),
    const ProfileScreen(),
    const SettingsScreen(),
  ];

  void _onTap(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  @override
  void initState() {
    super.initState();
    // Accesos directos del ícono de la app (mantener presionado).
    // Se inicializan aquí porque MainShell solo se alcanza tras el login/biometría.
    const quickActions = QuickActions();
    quickActions.initialize(_handleShortcut);
    quickActions.setShortcutItems(const [
      ShortcutItem(type: 'recarga', localizedTitle: 'Recarga'),
      ShortcutItem(type: 'wallet', localizedTitle: 'Wallet'),
      ShortcutItem(type: 'historial', localizedTitle: 'Historial'),
    ]);
  }

  void _handleShortcut(String type) {
    if (!mounted) return;
    switch (type) {
      case 'recarga':
        WalletScreen.showRecargarDialog(context);
        break;
      case 'wallet':
        Navigator.pushNamed(context, '/wallet');
        break;
      case 'historial':
        Navigator.pushNamed(context, '/history');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: _onTap,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            activeIcon: Icon(Icons.shopping_cart),
            label: 'Planes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outlined),
            activeIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}
