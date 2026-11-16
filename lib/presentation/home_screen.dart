import 'package:flutter/material.dart';
import 'widgets/responsive_scaffold.dart';
import 'widgets/share_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'App Share Hub',
      currentIndex: _currentIndex,
      onDestinationSelected: (index) {
        setState(() {
          _currentIndex = index;
        });
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.history_outlined),
          selectedIcon: Icon(Icons.history),
          label: 'History',
        ),
        NavigationDestination(
          icon: Icon(Icons.devices_outlined),
          selectedIcon: Icon(Icons.devices),
          label: 'Devices',
        ),
      ],
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWide = constraints.maxWidth >= 900;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Web Dropzone banner on wide screens
                if (constraints.maxWidth >= 600) ...[
                  const WebDropZoneBanner(),
                  const SizedBox(height: 32),
                ],

                const Text(
                  "Quick Share Actions",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: isWide ? 4 : 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1,
                  children: [
                    QuickShareCard(
                      title: "Send Files",
                      subtitle: "Share docs & media",
                      icon: Icons.folder_open_rounded,
                      onTap: () {},
                    ),
                    QuickShareCard(
                      title: "Send Text",
                      subtitle: "Clipboard & notes",
                      icon: Icons.text_snippet_rounded,
                      onTap: () {},
                    ),
                    QuickShareCard(
                      title: "Scan QR",
                      subtitle: "Connect peer",
                      icon: Icons.qr_code_scanner_rounded,
                      onTap: () {},
                    ),
                    QuickShareCard(
                      title: "My Devices",
                      subtitle: "Paired screens",
                      icon: Icons.devices_other_rounded,
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                // const Text(
                //   "Recent Transfers",
                //   style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                // ),
                // const SizedBox(height: 16),
                // ListView.builder(
                //   shrinkWrap: true,
                //   physics: const NeverScrollableScrollPhysics(),
                //   itemCount: 3,
                //   itemBuilder: (context, index) {
                //     return Card(
                //       margin: const EdgeInsets.only(bottom: 12),
                //       child: ListTile(
                //         leading: CircleAvatar(
                //           backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                //           child: Icon(Icons.insert_drive_file, color: Theme.of(context).colorScheme.primary),
                //         ),
                //         title: Text("Document_Report_${index + 1}.pdf"),
                //         subtitle: Text("Completed • 12.4 MB • 2h ago"),
                //         trailing: IconButton(
                //           icon: const Icon(Icons.download_rounded),
                //           onPressed: () {},
                //         ),
                //       ),
                //     );
                //   },
                // ),
              ],
            ),
          );
        },
      ),
    );
  }
}