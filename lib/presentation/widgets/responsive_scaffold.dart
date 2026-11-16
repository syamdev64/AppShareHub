import 'package:flutter/material.dart';

class ResponsiveScaffold extends StatefulWidget {
  final String title;
  final Widget body;
  final List<NavigationDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  const ResponsiveScaffold({
    super.key,
    required this.title,
    required this.body,
    required this.destinations,
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  @override
  State<ResponsiveScaffold> createState() => _ResponsiveScaffoldState();
}

class _ResponsiveScaffoldState extends State<ResponsiveScaffold> {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktopOrTablet = constraints.maxWidth >= 600;

        if (isDesktopOrTablet) {
          // Web / Tablet Layout (Navigation Rail + Centered/Constrained Content)
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: widget.currentIndex,
                  onDestinationSelected: widget.onDestinationSelected,
                  labelType: NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24.0),
                    child: Icon(Icons.share_rounded, color: Theme.of(context).colorScheme.primary, size: 32),
                  ),
                  destinations: widget.destinations.map((dest) {
                    return NavigationRailDestination(
                      icon: dest.icon,
                      selectedIcon: dest.selectedIcon,
                      label: Text(dest.label),
                    );
                  }).toList(),
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Scaffold(
                        appBar: AppBar(
                          title: Text(widget.title),
                          actions: [
                            IconButton(
                              icon: const Icon(Icons.settings_outlined),
                              onPressed: () {},
                            ),
                          ],
                        ),
                        body: widget.body,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        } else {
          // Mobile Layout (Bottom Navigation Bar)
          return Scaffold(
            appBar: AppBar(
              title: Text(widget.title),
              actions: [
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () {},
                ),
              ],
            ),
            body: widget.body,
            bottomNavigationBar: NavigationBar(
              selectedIndex: widget.currentIndex,
              onDestinationSelected: widget.onDestinationSelected,
              destinations: widget.destinations,
            ),
          );
        }
      },
    );
  }
}