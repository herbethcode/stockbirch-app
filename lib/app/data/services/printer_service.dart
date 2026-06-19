import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_thermal_printer/flutter_thermal_printer.dart';
import 'package:flutter_thermal_printer/network/network_print_result.dart';
import 'package:flutter_thermal_printer/utils/printer.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

import '../../config/app_config.dart';
import '../../utils/formatters.dart';
import 'storage_service.dart';

/// A single line item on a printed receipt.
class ReceiptItem {
  const ReceiptItem(this.name, this.qty, this.total);
  final String name;
  final double qty;
  final double total;
}

/// Manages receipt printers across Bluetooth (BLE), Wi-Fi/network and USB.
///
/// Discovery for BLE and USB is handled by [FlutterThermalPrinter] (a live
/// stream of nearby devices). Network printers aren't discoverable, so they're
/// added by IP and printed to directly over a socket. The chosen printer is
/// persisted so it's remembered between launches.
///
/// iOS note: the OS exposes no raw USB to generic accessories, so on iOS only
/// the BLE and network paths are usable — USB scanning simply returns nothing.
class PrinterService extends GetxService {
  final _plugin = FlutterThermalPrinter.instance;
  final StorageService _storage = Get.find<StorageService>();

  /// Printers discovered in the current BLE/USB scan.
  final discovered = <Printer>[].obs;

  /// The selected default printer (BLE/USB device, or a NETWORK stub by IP).
  final selected = Rxn<Printer>();
  final isScanning = false.obs;
  final isBusy = false.obs; // a connect / print is in flight

  /// Receipt paper width in millimetres — 58 or 80. Picking the right width
  /// keeps lines (and the `hr` separator) from wrapping onto the next line.
  final paperSize = 80.obs;

  StreamSubscription<List<Printer>>? _sub;

  PrinterService init() {
    final saved = _storage.printer;
    if (saved != null) selected.value = _printerFromMap(saved);
    paperSize.value = _storage.paperSize;
    return this;
  }

  /// Change the receipt paper width and remember it.
  Future<void> setPaperSize(int mm) async {
    paperSize.value = mm;
    await _storage.savePaperSize(mm);
  }

  // --- Discovery (BLE + USB) ------------------------------------------------

  /// Start a live scan for the given connection types. Discovered devices land
  /// in [discovered]. NETWORK is ignored here (printers are added by IP).
  Future<void> startScan({
    bool ble = true,
    bool usb = true,
  }) async {
    final types = <ConnectionType>[
      if (ble) ConnectionType.BLE,
      if (usb) ConnectionType.USB,
    ];
    if (types.isEmpty) return;
    isScanning.value = true;
    discovered.clear();
    await _sub?.cancel();
    _sub = _plugin.devicesStream.listen((devices) {
      discovered.assignAll(
        devices.where((d) => (d.name ?? '').trim().isNotEmpty),
      );
    });
    try {
      await _plugin.getPrinters(connectionTypes: types);
    } catch (e) {
      debugPrint('Printer scan failed: $e');
    }
  }

  Future<void> stopScan() async {
    isScanning.value = false;
    await _sub?.cancel();
    _sub = null;
    try {
      await _plugin.stopScan();
    } catch (_) {}
  }

  // --- Selection ------------------------------------------------------------

  /// Select & remember a discovered BLE/USB printer, connecting to it.
  Future<bool> selectDevice(Printer printer) async {
    isBusy.value = true;
    try {
      if (printer.connectionType != ConnectionType.NETWORK) {
        final ok = await _plugin.connect(printer);
        if (!ok) return false;
      }
      selected.value = printer;
      await _storage.savePrinter(_printerToMap(printer));
      return true;
    } catch (e) {
      debugPrint('Printer connect failed: $e');
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  /// Select & remember a network printer by IP address (default port 9100).
  Future<void> selectNetwork(String host, {int port = 9100}) async {
    final printer = Printer(
      name: host,
      address: '$host:$port',
      connectionType: ConnectionType.NETWORK,
    );
    selected.value = printer;
    await _storage.savePrinter(_printerToMap(printer));
  }

  Future<void> forget() async {
    final p = selected.value;
    if (p != null && p.connectionType != ConnectionType.NETWORK) {
      try {
        await _plugin.disconnect(p);
      } catch (_) {}
    }
    selected.value = null;
    await _storage.clearPrinter();
  }

  bool isSelected(Printer p) =>
      selected.value?.address != null && selected.value?.address == p.address;

  // --- Printing -------------------------------------------------------------

  /// Print a short "StockBirch" test slip to confirm the printer works.
  Future<bool> printTest() async {
    final bytes = await _buildTest();
    return _send(bytes);
  }

  /// Print a sale receipt.
  Future<bool> printReceipt({
    required String reference,
    required List<ReceiptItem> items,
    required double subtotal,
    required double total,
    double discount = 0,
    double tax = 0,
    String? storeName,
    String? storeAddress,
    String? storePhone,
    String? logoUrl,
    String? customerName,
    String? paymentMethod,
    DateTime? when,
  }) async {
    final bytes = await _buildReceipt(
      reference: reference,
      items: items,
      subtotal: subtotal,
      total: total,
      discount: discount,
      tax: tax,
      storeName: storeName,
      storeAddress: storeAddress,
      storePhone: storePhone,
      logoUrl: logoUrl,
      customerName: customerName,
      paymentMethod: paymentMethod,
      when: when ?? DateTime.now(),
    );
    return _send(bytes);
  }

  /// Print one or more product barcode labels (name, Code128 of the SKU, the
  /// SKU text and optional price). The SKU is the product's barcode value.
  Future<bool> printBarcodeLabel({
    required String sku,
    String? name,
    double? price,
    int copies = 1,
  }) async {
    final code = sku.trim();
    if (code.length < 2) return false; // Code128 needs at least 2 chars.
    // ESC/POS Code128 requires a code-set selector at the start of the data
    // ("{B" = code set B, alphanumeric). Without it the printer encodes the
    // value ambiguously and a scanner reads back the wrong text. Any literal
    // "{" in the SKU must be doubled.
    final encoded = '{B${code.replaceAll('{', '{{')}';
    final g = await _generator();
    var bytes = <int>[];
    for (var i = 0; i < (copies < 1 ? 1 : copies); i++) {
      if (name != null && name.trim().isNotEmpty) {
        bytes += g.text(name.trim(),
            styles: const PosStyles(align: PosAlign.center, bold: true));
      }
      bytes += g.barcode(
        Barcode.code128(encoded.split('')),
        width: 2,
        height: 80,
        // Don't let the printer render the raw data (it would include "{B");
        // print the clean SKU as its own line instead.
        textPos: BarcodeText.none,
      );
      bytes += g.text(code,
          styles: const PosStyles(align: PosAlign.center));
      if (price != null) {
        bytes += g.text(Formatters.money(price),
            styles: const PosStyles(align: PosAlign.center, bold: true));
      }
      bytes += g.feed(1);
    }
    bytes += g.cut();
    return _send(bytes);
  }

  /// Send raw ESC/POS bytes to the selected printer over whichever transport
  /// it uses. Returns false when there's no printer or the send fails.
  Future<bool> _send(List<int> bytes) async {
    final printer = selected.value;
    if (printer == null) return false;
    isBusy.value = true;
    try {
      if (printer.connectionType == ConnectionType.NETWORK) {
        final parts = (printer.address ?? '').split(':');
        final host = parts.first;
        final port = parts.length > 1 ? int.tryParse(parts[1]) ?? 9100 : 9100;
        final net = FlutterThermalPrinterNetwork(host, port: port);
        final res = await net.printTicket(bytes);
        return res == NetworkPrintResult.success;
      }
      // BLE / USB: make sure we're connected, then stream the bytes.
      if (printer.isConnected != true) {
        await _plugin.connect(printer);
      }
      await _plugin.printData(printer, bytes, longData: true);
      return true;
    } catch (e) {
      debugPrint('Print failed: $e');
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  // --- ESC/POS builders -----------------------------------------------------

  Future<Generator> _generator() async {
    final profile = await CapabilityProfile.load();
    final size = paperSize.value == 58 ? PaperSize.mm58 : PaperSize.mm80;
    return Generator(size, profile);
  }

  /// Prepare an image for the (monochrome) thermal printer:
  ///  1. trim the empty border (adaptive icons have huge transparent padding,
  ///     which would otherwise shrink the visible mark to nothing),
  ///  2. resize to the target width,
  ///  3. flatten transparency onto white (so it isn't printed as a black box),
  ///  4. threshold to crisp black/white so coloured logos stay visible instead
  ///     of being dropped as "too light" by the printer's rasteriser.
  img.Image _prepareForPrint(img.Image src, int width,
      {bool transparentTrim = true}) {
    var im = src;
    try {
      final trimmed = img.trim(
        src,
        mode: transparentTrim
            ? img.TrimMode.transparent
            : img.TrimMode.topLeftColor,
      );
      if (trimmed.width >= 4 && trimmed.height >= 4) im = trimmed;
    } catch (_) {}

    final resized = img.copyResize(im, width: width);
    final canvas =
        img.Image(width: resized.width, height: resized.height, numChannels: 3);
    img.fill(canvas, color: img.ColorRgb8(255, 255, 255));
    img.compositeImage(canvas, resized);
    img.luminanceThreshold(canvas, threshold: 0.75);
    return canvas;
  }

  /// Rasterize an SVG asset onto a white background at [width] px, ready to be
  /// thresholded and printed.
  Future<img.Image?> _rasterizeSvg(String asset, int width) async {
    final raw = await rootBundle.loadString(asset);
    final info = await vg.loadPicture(SvgStringLoader(raw), null);
    try {
      final scale = width / info.size.width;
      final height = (info.size.height * scale).round().clamp(1, 4000);
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawRect(
        ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
        ui.Paint()..color = const ui.Color(0xFFFFFFFF),
      );
      canvas.scale(scale);
      canvas.drawPicture(info.picture);
      final uiImage = await recorder.endRecording().toImage(width, height);
      final bytes = await uiImage.toByteData(format: ui.ImageByteFormat.png);
      uiImage.dispose();
      if (bytes == null) return null;
      return img.decodeImage(bytes.buffer.asUint8List());
    } finally {
      info.picture.dispose();
    }
  }

  /// The StockBirch wordmark logo (rasterized from the bundled SVG), cached for
  /// printing as the receipt footer mark. Returns null if it can't be loaded.
  img.Image? _appLogoCache;
  bool _appLogoLoaded = false;
  Future<img.Image?> _appLogo() async {
    if (_appLogoLoaded) return _appLogoCache;
    _appLogoLoaded = true;
    try {
      final raster = await _rasterizeSvg(
        'assets/logo/logo_full_light.svg',
        paperSize.value == 58 ? 200 : 200,
      );
      if (raster == null) return null;
      _appLogoCache = _prepareForPrint(raster, paperSize.value == 58 ? 200 : 200,
          transparentTrim: false);
    } catch (e) {
      debugPrint('App logo load failed: $e');
      _appLogoCache = null;
    }
    return _appLogoCache;
  }

  /// The business (company) logo downloaded from [url], decoded and cached by
  /// URL for printing as the receipt header. Returns null on any failure so the
  /// receipt still prints without it.
  String? _shopLogoUrl;
  img.Image? _shopLogoCache;
  Future<img.Image?> _shopLogo(String? url) async {
    if (url == null || url.trim().isEmpty) return null;
    if (url == _shopLogoUrl) return _shopLogoCache;
    _shopLogoUrl = url;
    _shopLogoCache = null;
    try {
      final res = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;
      final decoded = img.decodeImage(res.bodyBytes);
      if (decoded == null) return null;
      _shopLogoCache = _prepareForPrint(
        decoded,
        paperSize.value == 58 ? 200 : 280,
        transparentTrim: false,
      );
    } catch (e) {
      debugPrint('Shop logo load failed: $e');
      _shopLogoCache = null;
    }
    return _shopLogoCache;
  }

  Future<List<int>> _buildTest() async {
    final g = await _generator();
    var bytes = <int>[];
    // Print the app logo so a test slip also confirms image printing works.
    final logo = await _appLogo();
    if (logo != null) {
      bytes += g.imageRaster(logo, align: PosAlign.center);
      bytes += g.feed(1);
    }
    bytes += g.text(
      AppConfig.appName,
      styles: const PosStyles(
        align: PosAlign.center,
        height: PosTextSize.size2,
        width: PosTextSize.size2,
        bold: true,
      ),
    );
    bytes += g.text('Printer test',
        styles: const PosStyles(align: PosAlign.center));
    bytes += g.hr();
    bytes += g.text('If you can read this, your printer is connected.');
    bytes += g.text(DateTime.now().toString(),
        styles: const PosStyles(align: PosAlign.center));
    bytes += g.feed(1);
    bytes += g.text('Powered by PayGala',
        styles: const PosStyles(align: PosAlign.center));
    bytes += g.feed(2);
    bytes += g.cut();
    return bytes;
  }

  Future<List<int>> _buildReceipt({
    required String reference,
    required List<ReceiptItem> items,
    required double subtotal,
    required double total,
    required double discount,
    required double tax,
    required DateTime when,
    String? storeName,
    String? storeAddress,
    String? storePhone,
    String? logoUrl,
    String? customerName,
    String? paymentMethod,
  }) async {
    final g = await _generator();
    var bytes = <int>[];

    // --- Header: business logo (when set) ----------------------------------
    final shopLogo = await _shopLogo(logoUrl);
    if (shopLogo != null) {
      bytes += g.imageRaster(shopLogo, align: PosAlign.center);
      bytes += g.feed(1);
    }

    // --- Header: business name (large) + contact details (all left) --------
    bytes += g.text(
      storeName ?? AppConfig.appName,
      styles: const PosStyles(
        align: PosAlign.left,
        height: PosTextSize.size2,
        width: PosTextSize.size2,
        bold: true,
      ),
    );
    if (storeAddress != null && storeAddress.trim().isNotEmpty) {
      bytes += g.text(storeAddress.trim(),
          styles: const PosStyles(align: PosAlign.left));
    }
    if (storePhone != null && storePhone.trim().isNotEmpty) {
      bytes += g.text('Tel: ${storePhone.trim()}',
          styles: const PosStyles(align: PosAlign.left));
    }
    bytes += g.feed(1);
    bytes += g.text('SALES RECEIPT',
        styles: const PosStyles(align: PosAlign.left, bold: true));
    bytes += g.hr();

    // --- Meta (all left) ---------------------------------------------------
    bytes += g.text('Ref: $reference');
    bytes += g.text('Date: ${'${when.toLocal()}'.split('.').first}');
    if (customerName != null && customerName.isNotEmpty) {
      bytes += g.text('Customer: $customerName');
    }
    bytes += g.hr();

    // --- Items: name (left), then "qty x price" left + line total right ----
    bytes += g.text('ITEMS', styles: const PosStyles(bold: true));
    bytes += g.feed(1);
    for (final it in items) {
      bytes += g.text(it.name, styles: const PosStyles(bold: true));
      bytes += g.row([
        PosColumn(
          text: '  ${Formatters.number(it.qty)} x '
              '${Formatters.money(it.total / (it.qty == 0 ? 1 : it.qty))}',
          width: 7,
        ),
        PosColumn(
          text: Formatters.money(it.total),
          width: 5,
          styles: const PosStyles(align: PosAlign.right),
        ),
      ]);
      bytes += g.feed(1);
    }

    bytes += g.hr();
    bytes += _moneyRow(g, 'Subtotal', Formatters.money(subtotal));
    if (discount > 0) {
      bytes += _moneyRow(g, 'Discount', '-${Formatters.money(discount)}');
    }
    if (tax > 0) bytes += _moneyRow(g, 'Tax', Formatters.money(tax));
    bytes += g.feed(1);
    bytes += g.row([
      PosColumn(
        text: 'TOTAL',
        width: 6,
        styles: const PosStyles(bold: true),
      ),
      PosColumn(
        text: Formatters.money(total),
        width: 6,
        styles: const PosStyles(align: PosAlign.right, bold: true),
      ),
    ]);

    // --- Footer: thank-you + branding; the logo prints last ----------------
    bytes += g.feed(2);
    bytes += g.text('Thank you for your purchase!',
        styles: const PosStyles(align: PosAlign.center, bold: true));
    bytes += g.text('Powered by PayGala',
        styles: const PosStyles(align: PosAlign.center));
    bytes += g.feed(1);
    final appLogo = await _appLogo();
    if (appLogo != null) {
      bytes += g.imageRaster(appLogo, align: PosAlign.center);
    }
    bytes += g.feed(2);
    bytes += g.cut();
    return bytes;
  }

  /// A totals line: label on the left, money aligned to the right.
  List<int> _moneyRow(Generator g, String label, String money) => g.row([
        PosColumn(text: label, width: 6),
        PosColumn(
          text: money,
          width: 6,
          styles: const PosStyles(align: PosAlign.right),
        ),
      ]);

  // --- (de)serialisation of the saved default printer ----------------------

  Map<String, dynamic> _printerToMap(Printer p) => {
        'name': p.name,
        'address': p.address,
        'connectionType': p.connectionType?.name,
        'vendorId': p.vendorId,
        'productId': p.productId,
      };

  Printer _printerFromMap(Map<String, dynamic> m) => Printer(
        name: m['name'] as String?,
        address: m['address'] as String?,
        connectionType: ConnectionType.values.firstWhereOrNull(
          (c) => c.name == m['connectionType'],
        ),
        vendorId: m['vendorId'] as String?,
        productId: m['productId'] as String?,
      );

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
