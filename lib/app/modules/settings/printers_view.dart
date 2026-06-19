import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_thermal_printer/utils/printer.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../data/services/printer_service.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/snackbars.dart';
import '../../routes/app_pages.dart';

/// Receipt-printer setup: discover and connect printers over Bluetooth (BLE),
/// Wi-Fi/network or USB, pick a default, and run a test print.
class PrintersView extends StatelessWidget {
  const PrintersView({super.key});

  PrinterService get _service => Get.find<PrinterService>();

  // USB is only reachable where the OS allows raw access — not on iOS/web.
  bool get _usbSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isMacOS || Platform.isWindows);

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.printers,
      title: 'Printers'.tr,
      showBack: true,
      showBottomNav: false,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          _selectedCard(context),
          const SizedBox(height: 16),
          _paperSizeCard(context),
          const SizedBox(height: 16),
          _scanControls(context),
          const SizedBox(height: 8),
          _discoveredList(context),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _addNetworkDialog(context),
            icon: const Icon(Icons.lan_outlined),
            label: Text('Add network printer (IP)'.tr),
          ),
          const SizedBox(height: 16),
          if (!_usbSupported)
            Text(
              'USB printing isn\'t available on this platform — use Bluetooth or Wi-Fi.'
                  .tr,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.secondary),
            ),
        ],
      ),
    );
  }

  // --- The current default printer -----------------------------------------

  Widget _selectedCard(BuildContext context) {
    return Obx(() {
      final p = _service.selected.value;
      if (p == null) {
        return Card(
          child: ListTile(
            leading: const Icon(Icons.print_disabled_outlined,
                color: AppColors.secondary),
            title: Text('No printer selected'.tr),
            subtitle: Text('Scan below or add one by IP.'.tr),
          ),
        );
      }
      final busy = _service.isBusy.value;
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_iconFor(p.connectionType), color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name ?? p.address ?? 'Printer'.tr,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16)),
                        Text(
                          '${_label(p.connectionType)} · ${p.address ?? ''}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: busy
                          ? null
                          : () async {
                              final ok = await _service.printTest();
                              ok
                                  ? Snack.success('Test sent to the printer.'.tr)
                                  : Snack.error('Could not print.'.tr);
                            },
                      icon: busy
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2.2))
                          : const Icon(Icons.receipt_long_outlined),
                      label: Text('Test print'.tr),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: busy ? null : _service.forget,
                    icon: const Icon(Icons.link_off, color: AppColors.danger),
                    label: Text('Forget'.tr,
                        style: const TextStyle(color: AppColors.danger)),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }

  // --- Receipt paper width --------------------------------------------------

  Widget _paperSizeCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Receipt width'.tr,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 2),
            Text('Pick the width that matches your printer paper.'.tr,
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 10),
            Obx(() {
              final mm = _service.paperSize.value;
              return SegmentedButton<int>(
                segments: [
                  ButtonSegment(value: 58, label: Text('58 mm'.tr)),
                  ButtonSegment(value: 80, label: Text('80 mm'.tr)),
                ],
                selected: {mm == 58 ? 58 : 80},
                onSelectionChanged: (s) => _service.setPaperSize(s.first),
              );
            }),
          ],
        ),
      ),
    );
  }

  // --- Scan controls (BLE + USB) -------------------------------------------

  Widget _scanControls(BuildContext context) {
    return Obx(() {
      final scanning = _service.isScanning.value;
      return Row(
        children: [
          Expanded(
            child: Text('Nearby printers'.tr,
                style: Theme.of(context).textTheme.titleMedium),
          ),
          if (scanning)
            TextButton.icon(
              onPressed: _service.stopScan,
              icon: const Icon(Icons.stop_circle_outlined),
              label: Text('Stop'.tr),
            )
          else
            FilledButton.tonalIcon(
              onPressed: () => _service.startScan(usb: _usbSupported),
              icon: const Icon(Icons.bluetooth_searching),
              label: Text('Scan'.tr),
            ),
        ],
      );
    });
  }

  Widget _discoveredList(BuildContext context) {
    return Obx(() {
      final devices = _service.discovered;
      if (devices.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Center(
            child: Text(
              _service.isScanning.value
                  ? 'Searching…'.tr
                  : 'Tap Scan to find Bluetooth / USB printers.'.tr,
              style: TextStyle(color: AppColors.secondary),
            ),
          ),
        );
      }
      return Card(
        child: Column(
          children: [
            for (final d in devices)
              Obx(() {
                final selected = _service.isSelected(d);
                return ListTile(
                  leading: Icon(_iconFor(d.connectionType),
                      color: AppColors.primary),
                  title: Text(d.name ?? d.address ?? 'Printer'.tr),
                  subtitle: Text(_label(d.connectionType)),
                  trailing: selected
                      ? const Icon(Icons.check_circle,
                          color: AppColors.primary)
                      : const Icon(Icons.chevron_right),
                  onTap: _service.isBusy.value
                      ? null
                      : () async {
                          final ok = await _service.selectDevice(d);
                          ok
                              ? Snack.success('Printer connected.'.tr)
                              : Snack.error('Could not connect.'.tr);
                        },
                );
              }),
          ],
        ),
      );
    });
  }

  // --- Add a network printer by IP -----------------------------------------

  void _addNetworkDialog(BuildContext context) {
    final ipCtl = TextEditingController();
    final portCtl = TextEditingController(text: '9100');
    Get.dialog(
      AlertDialog(
        title: Text('Network printer'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ipCtl,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'IP address'.tr,
                hintText: 'e.g. 192.168.1.50',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: portCtl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Port'.tr),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: Text('Cancel'.tr),
          ),
          FilledButton(
            onPressed: () async {
              final ip = ipCtl.text.trim();
              if (ip.isEmpty) return;
              final port = int.tryParse(portCtl.text.trim()) ?? 9100;
              await _service.selectNetwork(ip, port: port);
              Get.back();
              Snack.success('Network printer saved.'.tr);
            },
            child: Text('Save'.tr),
          ),
        ],
      ),
    );
  }

  // --- helpers --------------------------------------------------------------

  IconData _iconFor(ConnectionType? t) => switch (t) {
        ConnectionType.BLE => Icons.bluetooth,
        ConnectionType.USB => Icons.usb,
        ConnectionType.NETWORK => Icons.wifi,
        null => Icons.print_outlined,
      };

  String _label(ConnectionType? t) => switch (t) {
        ConnectionType.BLE => 'Bluetooth'.tr,
        ConnectionType.USB => 'USB'.tr,
        ConnectionType.NETWORK => 'Wi-Fi / Network'.tr,
        null => '',
      };
}
