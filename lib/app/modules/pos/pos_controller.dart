import 'dart:async';

import 'package:get/get.dart';

import '../../data/models/customer_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/shop_model.dart';
import '../../data/providers/api_provider.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/printer_service.dart';
import '../../global_widgets/snackbars.dart';
import '../../utils/barcode_scanner.dart';
import '../../utils/formatters.dart';

/// One line in the current sale.
///
/// A line sells either the product's base unit ([unit] == null) or one of its
/// extra wholesale units (dozen, crate…), mirroring the admin POS. The chosen
/// unit drives both the price and how many base units each item consumes.
class CartLine {
  final Product product;
  double qty;
  ProductUnit? unit; // null = base unit
  CartLine(this.product, {this.qty = 1, this.unit});

  /// Base units consumed per item of the selected unit (1 for the base unit).
  double get factor => unit?.factor ?? 1;
  double get unitPrice => unit?.price ?? product.price;
  double get lineTotal => unitPrice * qty;

  /// Quantity expressed in base units — what stock is checked against.
  double get baseQuantity => qty * factor;
  double get lineTax =>
      product.taxRate == null ? 0 : lineTotal * product.taxRate! / 100;

  /// The label shown for the selected unit (e.g. "pcs", "Dozen").
  String get unitLabel {
    if (unit != null && unit!.unitCode.isNotEmpty) return unit!.unitCode;
    return product.baseUnitCode ?? product.unit ?? 'unit';
  }

  /// The units the cashier can pick from: base first, then any extra units.
  List<ProductUnit?> get unitOptions => [null, ...product.units];
}

// Backend `Sale.Payment` choices — values must match exactly (uppercase).
class PaymentMethod {
  static const cash = 'CASH';
  static const credit = 'CREDIT';
  static const mobile = 'MOBILE';
}

class PosController extends GetxController {
  final ProductRepository _productRepo = ProductRepository();
  final CustomerRepository _customerRepo = CustomerRepository();
  final ShopRepository _shopRepo = ShopRepository();
  final SaleRepository _saleRepo = SaleRepository();
  final AuthService _auth = Get.find<AuthService>();

  // --- catalog state ---
  final shops = <Shop>[].obs;
  final products = <Product>[].obs;
  final customers = <Customer>[].obs;
  final selectedShopId = RxnString();
  final isLoading = false.obs;
  final error = RxnString();
  final searchTerm = ''.obs;
  Timer? _debounce;

  // --- cart state ---
  final cart = <String, CartLine>{}.obs; // productId -> line
  final selectedCustomer = Rxn<Customer>();
  final paymentMethod = PaymentMethod.cash.obs;
  final mobilePhone = ''.obs;
  final discount = 0.0.obs;
  final isCheckingOut = false.obs;

  Shop? get selectedShop =>
      shops.firstWhereOrNull((s) => s.id == selectedShopId.value);

  @override
  void onInit() {
    super.onInit();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    isLoading.value = true;
    error.value = null;
    try {
      final s = await _shopRepo.list(pageSize: 200);
      shops.assignAll(s.results);
      // Default to the user's assigned shop, else the first one.
      final userShop = _auth.currentUser.value?.shop;
      selectedShopId.value = userShop ??
          (shops.isNotEmpty ? shops.first.id : null);

      final c = await _customerRepo.list(pageSize: 200);
      customers.assignAll(c.results);

      await loadProducts();
    } on ApiException catch (e) {
      error.value = e.message;
    } catch (_) {
      error.value = 'Failed to load POS data.'.tr;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadProducts() async {
    final shopId = selectedShopId.value;
    final res = await _productRepo.list(
      search: searchTerm.value,
      pageSize: 200,
      extra: {'shop': ?shopId},
    );
    products.assignAll(res.results);
  }

  void onSearchChanged(String term) {
    searchTerm.value = term;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        await loadProducts();
      } catch (_) {}
    });
  }

  Future<void> changeShop(String? shopId) async {
    selectedShopId.value = shopId;
    cart.clear();
    try {
      await loadProducts();
    } catch (_) {}
  }

  /// Open the continuous camera scanner: each accepted scan resolves a product
  /// and adds it to the cart, with the result fed back to the on-screen list.
  Future<void> scanToCart() async {
    try {
      await openProductScanner((code) async {
        final match = await resolveProduct(code);
        if (match == null) {
          return ScanHit(ok: false, key: code, label: code);
        }
        addToCart(match);
        final line = cart[match.id];
        return ScanHit(
          ok: true,
          key: match.id,
          label: match.name,
          qty: line?.qty ?? 0,
          amount: line == null ? null : Formatters.money(line.lineTotal),
        );
      });
    } catch (e) {
      Snack.error('Could not open the scanner: @e'.trParams({'e': '$e'}));
    }
  }

  /// Resolve a scanned/typed [code] to a product (its SKU is the barcode value).
  /// Checks the loaded list first, then the backend. Lenient: exact SKU, then a
  /// unique partial SKU hit. Returns null when nothing matches. No side effects.
  Future<Product?> resolveProduct(String code) async {
    final needle = code.trim().toLowerCase();
    if (needle.isEmpty) return null;

    Product? pickFrom(List<Product> list) {
      final exact =
          list.firstWhereOrNull((p) => p.sku.trim().toLowerCase() == needle);
      if (exact != null) return exact;
      final partial = list
          .where((p) => p.sku.trim().toLowerCase().contains(needle))
          .toList();
      return partial.length == 1 ? partial.first : null;
    }

    final local = pickFrom(products);
    if (local != null) return local;

    try {
      final res = await _productRepo.list(
        search: code.trim(),
        pageSize: 20,
        extra: {'shop': ?selectedShopId.value},
      );
      return pickFrom(res.results) ??
          (res.results.length == 1 ? res.results.first : null);
    } catch (_) {
      return null;
    }
  }

  // --- cart operations ---
  void addToCart(Product p) {
    final line = cart[p.id] ?? CartLine(p, qty: 0);
    if ((line.qty + 1) * line.factor > p.effectiveStock) {
      Snack.error(_stockMsg(p, p.effectiveStock));
      return;
    }
    line.qty += 1;
    cart[p.id] = line;
    cart.refresh();
  }

  void setQty(String productId, double qty) {
    final line = cart[productId];
    if (line == null) return;
    if (qty <= 0) {
      cart.remove(productId);
      return;
    }
    if (qty * line.factor > line.product.effectiveStock) {
      Snack.error(_stockMsg(line.product, line.product.effectiveStock));
      return;
    }
    line.qty = qty;
    cart.refresh();
  }

  /// Switch the selling unit for a line, clamping the quantity to what stock
  /// allows for the (possibly larger) new unit.
  void changeLineUnit(String productId, ProductUnit? unit) {
    final line = cart[productId];
    if (line == null) return;
    line.unit = unit;
    final maxQty = (line.product.effectiveStock / line.factor).floor();
    if (line.qty > maxQty) line.qty = maxQty < 1 ? 1 : maxQty.toDouble();
    cart.refresh();
  }

  String _stockMsg(Product p, double stock) =>
      'Only {n} {unit} of {name} in stock at this shop.'
          .tr
          .replaceAll('{n}', Formatters.number(stock))
          .replaceAll('{unit}', p.unit ?? '')
          .replaceAll('{name}', p.name);

  void removeLine(String productId) => cart.remove(productId);

  void clearCart() {
    cart.clear();
    selectedCustomer.value = null;
    discount.value = 0;
    paymentMethod.value = PaymentMethod.cash;
    mobilePhone.value = '';
  }

  // --- totals ---
  int get itemCount => cart.values.fold(0, (sum, l) => sum + l.qty.ceil());
  double get subtotal => cart.values.fold(0, (sum, l) => sum + l.lineTotal);
  double get taxTotal => cart.values.fold(0, (sum, l) => sum + l.lineTax);
  double get total => subtotal - discount.value + taxTotal;

  // --- checkout ---
  Future<void> checkout() async {
    if (cart.isEmpty) {
      Snack.error('Cart is empty.'.tr);
      return;
    }
    if (selectedShopId.value == null) {
      Snack.error('No shop selected to sell from.'.tr);
      return;
    }
    if (paymentMethod.value == PaymentMethod.credit &&
        selectedCustomer.value == null) {
      Snack.error('Select a customer for credit sales.'.tr);
      return;
    }
    if (paymentMethod.value == PaymentMethod.mobile &&
        mobilePhone.value.trim().isEmpty &&
        (selectedCustomer.value?.phone ?? '').isEmpty) {
      Snack.error('Enter the mobile number to send the payment prompt to.'.tr);
      return;
    }

    isCheckingOut.value = true;
    try {
      final payload = <String, dynamic>{
        'shop': selectedShopId.value,
        if (selectedCustomer.value != null)
          'customer': selectedCustomer.value!.id,
        'discount': discount.value,
        'payment_method': paymentMethod.value,
        'items': cart.values
            .map((l) => {
                  'product': l.product.id,
                  'quantity': l.qty,
                  if (l.unit != null) 'product_unit': l.unit!.id,
                })
            .toList(),
        if (paymentMethod.value == PaymentMethod.mobile)
          'mobile_phone': mobilePhone.value.trim(),
      };

      final sale = await _saleRepo.checkout(payload);
      final ref = sale['reference']?.toString() ?? '';
      final status = sale['status']?.toString() ?? '';
      clearCart();
      await loadProducts(); // refresh stock figures
      // Mobile sales come back PENDING — the customer still has to approve the
      // push on their phone, so don't claim it's paid.
      if (sale['payment_method'] == PaymentMethod.mobile && status == 'PENDING') {
        Snack.info(
          'Waiting for the customer to approve the payment on their phone…'.tr,
          title: '${'Sale'.tr} $ref',
        );
      } else {
        Snack.success('${'Sale'.tr} $ref', title: 'OK'.tr);
        // Print the receipt to the configured thermal printer (if any).
        await _printReceipt(sale);
      }
    } on ApiException catch (e) {
      Snack.error(e.message, title: 'Checkout failed.'.tr);
    } catch (_) {
      Snack.error('Checkout failed.'.tr);
    } finally {
      isCheckingOut.value = false;
    }
  }

  /// Print the just-completed sale to the configured thermal printer. Silently
  /// does nothing when no printer is set up; warns only if a print fails.
  Future<void> _printReceipt(Map<String, dynamic> sale) async {
    // Never print a pending (not-yet-paid) sale.
    if ('${sale['status'] ?? ''}'.toUpperCase() == 'PENDING') return;
    if (!Get.isRegistered<PrinterService>()) return;
    final printer = Get.find<PrinterService>();
    if (printer.selected.value == null) return;

    double d(dynamic v) =>
        v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;

    final items = ((sale['items'] as List?) ?? const [])
        .map((e) {
          final m = (e as Map).cast<String, dynamic>();
          return ReceiptItem(
            m['name']?.toString() ?? '',
            d(m['quantity']),
            d(m['line_total']),
          );
        })
        .toList();

    final ok = await printer.printReceipt(
      reference: sale['reference']?.toString() ?? '',
      items: items,
      subtotal: d(sale['subtotal']),
      total: d(sale['total']),
      discount: d(sale['discount']),
      tax: d(sale['tax']),
      storeName: selectedShop?.name,
      logoUrl: sale['company_logo']?.toString(),
      customerName: sale['customer_name']?.toString(),
      paymentMethod: sale['payment_method_display']?.toString(),
    );
    if (!ok) Snack.error('Could not print the receipt.'.tr);
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }
}
