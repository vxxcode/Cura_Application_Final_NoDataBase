import 'package:material_ui/material_ui.dart';

import 'cart.dart';
import 'charity.dart';
import 'home.dart';
import 'market.dart';
import 'more.dart';
import 'store.dart';
import 'transitions.dart';

class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final count = store.cartCount;
        final narrow = MediaQuery.sizeOf(context).width < 360;
        return Scaffold(
          body: FadeIndexedStack(
            index: store.tab,
            children: const [
              HomeScreen(),
              MarketplaceScreen(),
              PiggyBankScreen(),
              CartScreen(),
              MoreScreen(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: store.tab,
            onDestinationSelected: store.setTab,
            labelBehavior: narrow
                ? NavigationDestinationLabelBehavior.onlyShowSelected
                : NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home'),
              const NavigationDestination(
                  icon: Icon(Icons.storefront_outlined),
                  selectedIcon: Icon(Icons.storefront),
                  label: 'Market'),
              const NavigationDestination(
                  icon: Icon(Icons.savings_outlined),
                  selectedIcon: Icon(Icons.savings),
                  label: 'Piggy Bank'),
              NavigationDestination(
                  icon: Badge(
                    label: Text('$count'),
                    isLabelVisible: count > 0,
                    child: const Icon(Icons.shopping_cart_outlined),
                  ),
                  selectedIcon: Badge(
                    label: Text('$count'),
                    isLabelVisible: count > 0,
                    child: const Icon(Icons.shopping_cart),
                  ),
                  label: 'Cart'),
              const NavigationDestination(
                  icon: Icon(Icons.more_horiz),
                  selectedIcon: Icon(Icons.more_horiz),
                  label: 'More'),
            ],
          ),
        );
      },
    );
  }
}
