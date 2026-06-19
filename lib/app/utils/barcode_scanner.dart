import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../config/app_colors.dart';

/// Outcome of resolving a scanned code, used to render the running list. Rows
/// are de-duplicated by [key], so re-scanning the same product updates its
/// [qty]/[amount] line instead of adding another row.
class ScanHit {
  ScanHit({
    required this.ok,
    required this.key,
    required this.label,
    this.qty = 0,
    this.amount,
  });
  final bool ok;
  final String key; // product id (ok) or the scanned code (not found)
  final String label; // product name (ok) or the scanned code (not found)
  final double qty; // running quantity in the cart
  final String? amount; // formatted line total
}

/// A code passed to [openProductScanner] is resolved by this callback, which
/// also performs the side effect (e.g. adding to the cart).
typedef ScanResolver = Future<ScanHit> Function(String code);

/// Open a continuous scanner: camera on the top half, a live list of scanned
/// products on the bottom half, with a beep on each accepted scan. Stays open
/// so the cashier can scan several items in a row; closing returns to POS.
Future<void> openProductScanner(ScanResolver resolve) async {
  await Get.to<void>(() => _ScannerScreen(resolve: resolve));
}

class _ScannerScreen extends StatefulWidget {
  const _ScannerScreen({required this.resolve});
  final ScanResolver resolve;

  @override
  State<_ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<_ScannerScreen> {
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
  );
  final _player = AudioPlayer();
  final _scanned = <ScanHit>[]; // newest first
  final _lastSeen = <String, DateTime>{}; // per-code cooldown
  bool _resolving = false;

  @override
  void initState() {
    super.initState();
    _player.setReleaseMode(ReleaseMode.stop);
  }

  @override
  void dispose() {
    _controller.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_resolving) return;
    String? code;
    for (final b in capture.barcodes) {
      final v = (b.rawValue?.isNotEmpty ?? false)
          ? b.rawValue
          : (b.displayValue?.isNotEmpty ?? false)
              ? b.displayValue
              : null;
      if (v != null) {
        code = v.trim();
        break;
      }
    }
    if (code == null || code.isEmpty) return;

    // Ignore the same code seen again within a short window so one physical
    // scan doesn't add the item many times, while deliberate re-scans still
    // register.
    final now = DateTime.now();
    final last = _lastSeen[code];
    if (last != null && now.difference(last).inMilliseconds < 1200) return;
    _lastSeen[code] = now;

    _resolving = true;
    try {
      await _beep();
      final hit = await widget.resolve(code);
      if (!mounted) return;
      setState(() {
        // Same product (or same unknown code) updates its row and moves to top.
        _scanned.removeWhere((h) => h.key == hit.key);
        _scanned.insert(0, hit);
      });
    } finally {
      _resolving = false;
    }
  }

  String _qty(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

  Future<void> _beep() async {
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/beep.wav'));
    } catch (_) {}
    HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    // Total items added = sum of quantities across resolved products.
    final added = _scanned
        .where((h) => h.ok)
        .fold<double>(0, (sum, h) => sum + h.qty)
        .round();
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('Scan products'.tr),
        actions: [
          IconButton(
            tooltip: 'Torch'.tr,
            icon: const Icon(Icons.flash_on),
            onPressed: () => _controller.toggleTorch(),
          ),
          IconButton(
            tooltip: 'Switch camera'.tr,
            icon: const Icon(Icons.cameraswitch_outlined),
            onPressed: () => _controller.switchCamera(),
          ),
        ],
      ),
      body: Column(
        children: [
          // --- Top half: camera ------------------------------------------
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                MobileScanner(controller: _controller, onDetect: _onDetect),
                Container(
                  width: 230,
                  height: 130,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white70, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ],
            ),
          ),
          // --- Bottom half: scanned list ---------------------------------
          Expanded(
            child: Container(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Scanned (@n)'.trParams({'n': '$added'}),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                        ),
                        FilledButton(
                          onPressed: () => Get.back(),
                          child: Text('Done'.tr),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: _scanned.isEmpty
                        ? Center(
                            child: Text('Point the camera at a barcode'.tr,
                                style: Theme.of(context).textTheme.bodySmall),
                          )
                        : ListView.separated(
                            itemCount: _scanned.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                            itemBuilder: (context, i) {
                              final h = _scanned[i];
                              return ListTile(
                                dense: true,
                                leading: Icon(
                                  h.ok
                                      ? Icons.check_circle
                                      : Icons.error_outline,
                                  color: h.ok
                                      ? AppColors.success
                                      : AppColors.danger,
                                ),
                                title: Text(
                                  h.ok
                                      ? h.label
                                      : 'No product for "@code"'
                                          .trParams({'code': h.label}),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600),
                                ),
                                subtitle: h.ok
                                    ? Text('Qty @q'.trParams(
                                        {'q': _qty(h.qty)}))
                                    : null,
                                trailing: h.amount == null
                                    ? null
                                    : Text(
                                        h.amount!,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700),
                                      ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
