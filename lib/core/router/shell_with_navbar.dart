import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

class ShellWithNavBar extends StatefulWidget {
  final Widget child;

  const ShellWithNavBar({super.key, required this.child});

  @override
  State<ShellWithNavBar> createState() => _ShellWithNavBarState();
}

class _ShellWithNavBarState extends State<ShellWithNavBar>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  int _currentIndex = 0;

  final List<NavItem> _navItems = [
    NavItem(icon: Ionicons.grid, label: 'Dashboard', route: '/dashboard'),
    NavItem(icon: Ionicons.restaurant, label: 'Menu', route: '/menu'),
    NavItem(icon: Ionicons.receipt, label: 'Orders', route: '/orders'),
    NavItem(icon: Ionicons.calendar, label: 'Bookings', route: '/bookings'),
    NavItem(icon: Ionicons.cog, label: 'Services', route: '/services'),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.35, initialPage: 1);
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _currentIndex = _calculateSelectedIndex(context);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/menu')) return 1;
    if (location.startsWith('/orders')) return 2;
    if (location.startsWith('/bookings')) return 3;
    if (location.startsWith('/services')) return 4;
    return 0;
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _animationController.forward(from: 0);
    
    // Animate to center
    _pageController.animateToPage(
      1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );

    context.go(_navItems[index].route);
  }

  List<NavItem> _getReorderedItems() {
    // Reorder items so current is always in the middle
    switch (_currentIndex) {
      case 0: // Dashboard
        return [_navItems[3], _navItems[0], _navItems[1]];
      case 1: // Menu
        return [_navItems[0], _navItems[1], _navItems[2]];
      case 2: // Orders
        return [_navItems[1], _navItems[2], _navItems[3]];
      case 3: // Bookings
        return [_navItems[2], _navItems[3], _navItems[4]];
      case 4: // Services
        return [_navItems[3], _navItems[4], _navItems[0]];
      default:
        return [_navItems[0], _navItems[1], _navItems[2]];
    }
  }

  int _getOriginalIndex(int displayIndex) {
    final reordered = _getReorderedItems();
    return _navItems.indexOf(reordered[displayIndex]);
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return WillPopScope(
      onWillPop: () async {
        // Always navigate to previous tab, cycling backwards
        final newIndex = (_currentIndex - 1) % _navItems.length;
        _onItemTapped(newIndex < 0 ? _navItems.length - 1 : newIndex);
        return false; // Never allow closing the app
      },
      child: Scaffold(
        body: widget.child,
        bottomNavigationBar: Padding(
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: Container(
          height: 80,
          decoration: const BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(265),
              topRight: Radius.circular(265),
            ),
          ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(240),
            topRight: Radius.circular(240),
          ),
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              if (index == 0) {
                // Scrolled left, move to previous item
                final newIndex = (_currentIndex - 1) % _navItems.length;
                _onItemTapped(newIndex < 0 ? _navItems.length - 1 : newIndex);
              } else if (index == 2) {
                // Scrolled right, move to next item
                final newIndex = (_currentIndex + 1) % _navItems.length;
                _onItemTapped(newIndex);
              }
            },
            itemBuilder: (context, index) {
              final reorderedItems = _getReorderedItems();
              final originalIndex = _getOriginalIndex(index);
              final isCenter = index == 1;

              return GestureDetector(
                onTap: () {
                  if (!isCenter) {
                    _onItemTapped(originalIndex);
                  }
                },
                child: AnimatedBuilder(
                  animation: _pageController,
                  builder: (context, child) {
                    double value = 1.0;
                    if (_pageController.position.haveDimensions) {
                      value = (_pageController.page ?? 1) - index;
                      value = (1 - (value.abs() * 0.5)).clamp(0.5, 1.0);
                    }

                    return Center(
                      child: SizedBox(
                        height: Curves.easeOut.transform(value) * 90,
                        width: Curves.easeOut.transform(value) * 90,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              child: Icon(
                                reorderedItems[index].icon,
                                color: Colors.white,
                                size: isCenter ? 36 : 24,
                              ),
                            ),
                            if (!isCenter) ...[
                              const SizedBox(height: 4),
                              Text(
                                reorderedItems[index].label,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    ),
      ),
    );
  }
}

class NavItem {
  final IconData icon;
  final String label;
  final String route;

  NavItem({required this.icon, required this.label, required this.route});
}