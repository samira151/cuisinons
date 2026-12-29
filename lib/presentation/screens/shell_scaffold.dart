import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../cubits/shopping_list_cubit.dart';

/// Coquille de navigation responsive :
/// - [NavigationBar] sur téléphone (`width < 600`)
/// - [NavigationRail] sur tablette ou en paysage (`width >= 600`)
class ShellScaffold extends StatelessWidget {
  const ShellScaffold({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final uncheckedCount = context.select<ShoppingListCubit, int>(
      (cubit) => cubit.state.uncheckedCount,
    );

    final shoppingIcon = uncheckedCount > 0
        ? Badge.count(
            count: uncheckedCount,
            child: const Icon(Icons.shopping_cart_outlined),
          )
        : const Icon(Icons.shopping_cart_outlined);

    final shoppingSelectedIcon = uncheckedCount > 0
        ? Badge.count(
            count: uncheckedCount,
            child: const Icon(Icons.shopping_cart_rounded),
          )
        : const Icon(Icons.shopping_cart_rounded);

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= 600;
        if (useRail) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: _onDestinationSelected,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    const NavigationRailDestination(
                      icon: Icon(Icons.restaurant_menu_outlined),
                      selectedIcon: Icon(Icons.restaurant_menu_rounded),
                      label: Text('Recettes'),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.favorite_border_rounded),
                      selectedIcon: Icon(Icons.favorite_rounded),
                      label: Text('Favoris'),
                    ),
                    NavigationRailDestination(
                      icon: shoppingIcon,
                      selectedIcon: shoppingSelectedIcon,
                      label: const Text('Courses'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1, thickness: 1),
                Expanded(child: navigationShell),
              ],
            ),
          );
        }

        return Scaffold(
          body: navigationShell,
          bottomNavigationBar: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _onDestinationSelected,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.restaurant_menu_outlined),
                selectedIcon: Icon(Icons.restaurant_menu_rounded),
                label: 'Recettes',
              ),
              const NavigationDestination(
                icon: Icon(Icons.favorite_border_rounded),
                selectedIcon: Icon(Icons.favorite_rounded),
                label: 'Favoris',
              ),
              NavigationDestination(
                icon: shoppingIcon,
                selectedIcon: shoppingSelectedIcon,
                label: 'Courses',
              ),
            ],
          ),
        );
      },
    );
  }
}
