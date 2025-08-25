import 'package:flutter/material.dart';
import 'package:nserp/src/bloc/all_bloc.dart';
import 'package:nserp/src/bloc/currency/currency_bloc.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/ui/main/chart/chart_screen.dart';
import 'package:nserp/src/ui/main/menu/menu_screen.dart';
import 'package:nserp/src/ui/main/menu/settings/settingsScreen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>  with WidgetsBindingObserver{
  AppLifecycleState? _lastLifecycleState;
  @override
  void initState() {
    currencyBloc.getCurrency();
    WidgetsBinding.instance.addObserver(this);
    AllBloc();
    super.initState();
  }
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const MenuScreen(),
    const SettingScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() {
      _lastLifecycleState = state;
    });

    switch (state) {
      case AppLifecycleState.detached:
        allBloc.clearBloc();
        break;
      case AppLifecycleState.hidden:
      case AppLifecycleState.resumed:
        throw UnimplementedError();
      case AppLifecycleState.inactive:
        throw UnimplementedError();
      case AppLifecycleState.paused:
        throw UnimplementedError();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: AppColors.green,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_outlined),
            label: "Asosiy",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}