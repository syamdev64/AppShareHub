import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:qr_flutter/qr_flutter.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

class QuickShareCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const QuickShareCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: Theme.of(context).colorScheme.primary),
              const Spacer(),
              Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WebDropZoneBanner extends StatefulWidget {
  const WebDropZoneBanner({super.key});

  @override
  State<WebDropZoneBanner> createState() => _WebDropZoneBannerState();
}

class _WebDropZoneBannerState extends State<WebDropZoneBanner> {
  String? _selectedPath;
  bool _isDragging = false;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      html.window.document.addEventListener('dragover', (html.Event event) {
        event.preventDefault();
      });
      html.window.document.addEventListener('drop', (html.Event event) {
        event.preventDefault();
      });
    }
  }

  Future<void> _pickFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: false,
      );

      if (result != null) {
        setState(() {
          _selectedPath = result.files.first.name;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Selected File: $_selectedPath')),
        );
      }
    } catch (e) {
      if (kDebugMode) print('Error picking file: $e');
    }
  }

  Future<void> _browseLocalFolder() async {
    try {
      String? selectedDirectory = await FilePicker.platform.getDirectoryPath();

      if (selectedDirectory != null) {
        setState(() {
          _selectedPath = selectedDirectory;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Selected Folder: $_selectedPath')),
        );
      }
    } catch (e) {
      if (kDebugMode) print('Error picking folder: $e');
    }
  }

  void _onGeneratePressed() async {
    if (_selectedPath == null) return;

    setState(() => _isGenerating = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isGenerating = false);

    final String shareUrl = "https://appshare.io/download/${Uri.encodeComponent(_selectedPath!)}";

    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => ShareDialogModal(
          fileName: _selectedPath!,
          shareUrl: shareUrl,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasFile = _selectedPath != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropTarget(
          onDragEntered: (details) => setState(() => _isDragging = true),
          onDragExited: (details) => setState(() => _isDragging = false),
          onDragDone: (details) {
            setState(() {
              _isDragging = false;
              if (details.files.isNotEmpty) {
                _selectedPath = details.files.first.name;
              }
            });
            if (details.files.isNotEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Dropped File: ${_selectedPath}')),
              );
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: _isDragging
                  ? Theme.of(context).colorScheme.primary.withOpacity(0.15)
                  : Theme.of(context).colorScheme.primary.withOpacity(0.04),
              border: Border.all(
                color: _isDragging
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.primary.withOpacity(0.3),
                width: _isDragging ? 3 : 2,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  hasFile ? Icons.folder_shared_rounded : Icons.cloud_upload_outlined,
                  size: 48,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  hasFile
                      ? "Selected: $_selectedPath"
                      : "Drag & Drop files here or browse local storage",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _pickFiles,
                      icon: const Icon(Icons.file_open_outlined, size: 18),
                      label: const Text("Browse Files"),
                    ),
                    OutlinedButton.icon(
                      onPressed: _browseLocalFolder,
                      icon: const Icon(Icons.folder_open_outlined, size: 18),
                      label: const Text("Browse Local Folder"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            onPressed: hasFile && !_isGenerating ? _onGeneratePressed : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: _isGenerating
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
                : const Icon(Icons.bolt_rounded),
            label: Text(
              _isGenerating ? "Generating..." : "Generate Share Link",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}

class ShareDialogModal extends StatelessWidget {
  final String fileName;
  final String shareUrl;

  const ShareDialogModal({
    super.key,
    required this.fileName,
    required this.shareUrl,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Icon(Icons.qr_code_rounded, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          const Text("File Ready to Share"),
        ],
      ),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              fileName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: QrImageView(
                data: shareUrl,
                version: QrVersions.auto,
                size: 200.0,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              readOnly: true,
              controller: TextEditingController(text: shareUrl),
              decoration: InputDecoration(
                labelText: "Shareable Link",
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.copy_rounded),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: shareUrl));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Link copied to clipboard!')),
                    );
                  },
                ),
              ),
            ),
            const Text(
              "Scan QR code or open link to download file • Auto-expires in 24 hours",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Close"),
        ),
        ElevatedButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Downloading $fileName...')),
            );
            Navigator.of(context).pop();
          },
          icon: const Icon(Icons.download_rounded),
          label: const Text("Download File"),
        ),
      ],
    );
  }
}