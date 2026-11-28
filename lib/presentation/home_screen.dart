import 'package:flutter/material.dart';
import 'widgets/responsive_scaffold.dart';
import 'widgets/share_widgets.dart';
import 'package:file_selector/file_selector.dart';
import '../services/free_storage_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final uri = Uri.base;

        // 1. Check standard query parameters
        String? fileName = uri.queryParameters['file'];
        String? shareUrl = uri.queryParameters['shareUrl'];

        // 2. Check hash fragment parameters (for Flutter Web /#/)
        if (fileName == null && uri.hasFragment) {
          final fragment = uri.fragment; // e.g., "/share?file=report.pdf&size=123"
          if (fragment.contains('?')) {
            final queryString = fragment.split('?').last;
            final queryParams = Uri.splitQueryString(queryString);
            fileName = queryParams['file'];
            shareUrl = queryParams['shareUrl'];
          }
        }

        if (fileName != null && fileName.isNotEmpty) {
          final finalShareUrl = shareUrl ?? uri.toString();
          showDialog(
            context: context,
            builder: (context) => ShareDialogModal(
              fileName: fileName!,
              shareUrl: finalShareUrl,
            ),
          );
        }
      } catch (e) {
        // Ignore on platforms where Uri.base fails
      }
    });
  }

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
                // Web / Tablet Dropzone banner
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
                      onTap: () async {
                        try {
                          final XFile? file = await openFile();
                          if (file != null) {
                            final bytes = await file.readAsBytes();
                            if (context.mounted) {
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (context) => const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            final String publicUrl = await FreeStorageService.uploadFile(bytes, file.name);
                            if (context.mounted) {
                              Navigator.of(context).pop(); // pop loading dialog
                              showDialog(
                                context: context,
                                builder: (context) => ShareDialogModal(
                                  fileName: file.name,
                                  shareUrl: publicUrl,
                                ),
                              );
                            }
                          }
                        } catch (e) {
                          if (context.mounted) {
                            if (Navigator.of(context).canPop()) {
                              Navigator.of(context).pop();
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Upload failed: $e'), backgroundColor: Colors.red),
                            );
                          }
                        }
                      },
                    ),
                    QuickShareCard(
                      title: "Send Text",
                      subtitle: "Clipboard & notes",
                      icon: Icons.text_snippet_rounded,
                      onTap: () {},
                    ),
                    QuickShareCard(
                      title: "Scan QR code",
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
                const Text(
                  "Recent Transfers",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 3,
                  itemBuilder: (context, index) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                          child: Icon(Icons.insert_drive_file, color: Theme.of(context).colorScheme.primary),
                        ),
                        title: Text("Document_Report_${index + 1}.pdf"),
                        subtitle: const Text("Completed • 12.4 MB • 2h ago"),
                        trailing: IconButton(
                          icon: const Icon(Icons.download_rounded),
                          onPressed: () {},
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}