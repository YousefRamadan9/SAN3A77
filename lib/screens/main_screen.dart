import 'package:flutter/material.dart';

import 'account/account_store.dart';
import 'account_screen.dart';
import 'artisan_requests_screen.dart';
import 'bookings_screen.dart';
import 'home_screen.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;

  const MainScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(0, 2).toInt();
  }

  @override
  void didUpdateWidget(covariant MainScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      _selectedIndex = widget.initialIndex.clamp(0, 2).toInt();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: accountStore,
      builder: (context, child) {
        final isArtisan = accountStore.isAuthenticated &&
            accountStore.role == AccountRole.artisan;
        final pages = <Widget>[
          const HomeScreen(),
          isArtisan ? const ArtisanRequestsScreen() : const BookingsScreen(),
          const AccountScreen(),
        ];

        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: pages,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'الرئيسية',
              ),
              NavigationDestination(
                icon: Icon(
                  isArtisan
                      ? Icons.assignment_outlined
                      : Icons.calendar_month_outlined,
                ),
                selectedIcon: Icon(
                  isArtisan ? Icons.assignment : Icons.calendar_month,
                ),
                label: isArtisan ? 'طلبات العملاء' : 'حجوزاتي',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'حسابي',
              ),
            ],
            onDestinationSelected: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
          ),
        );
      },
    );
  }
}
