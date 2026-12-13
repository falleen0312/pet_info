import 'package:material_ui/material_ui.dart';

import '../screens/appointments_screen.dart';
import '../screens/home_screen.dart';
import '../screens/pets_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/vaccination_guide_screen.dart';

/// Hosts the fixed bottom navigation (Pets, Reminders, Home, Guide, Profile).
/// Each tab has its own Navigator so the bar stays visible on every sub-page,
/// exactly like the low-fidelity prototype.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  static MainShellState? of(BuildContext context) =>
      context.findAncestorStateOfType<MainShellState>();

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  static const tabPets = 0, tabReminders = 1, tabHome = 2, tabGuide = 3, tabProfile = 4;

  int _index = tabHome;
  final _keys = List.generate(5, (_) => GlobalKey<NavigatorState>());

  static const _roots = <Widget>[
    PetsScreen(),
    AppointmentsScreen(),
    HomeScreen(),
    VaccinationGuideScreen(),
    ProfileScreen(),
  ];

  void goToTab(int i) {
    _keys[i].currentState?.popUntil((r) => r.isFirst);
    setState(() => _index = i);
  }

  void _onTap(int i) {
    if (i == _index) {
      _keys[i].currentState?.popUntil((r) => r.isFirst);
    } else {
      setState(() => _index = i);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final handled = await _keys[_index].currentState!.maybePop();
        if (!handled && _index != tabHome) setState(() => _index = tabHome);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            for (var i = 0; i < _roots.length; i++)
              Navigator(
                key: _keys[i],
                onGenerateRoute: (_) =>
                    MaterialPageRoute(builder: (_) => _roots[i]),
              ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _onTap,
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.pets_outlined),
                selectedIcon: Icon(Icons.pets),
                label: 'Pets'),
            NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month),
                label: 'Reminders'),
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home'),
            NavigationDestination(
                icon: Icon(Icons.vaccines_outlined),
                selectedIcon: Icon(Icons.vaccines),
                label: 'Vaccines'),
            NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Me'),
          ],
        ),
      ),
    );
  }
}
