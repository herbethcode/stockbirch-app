double _d(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString()) ?? 0;
}

/// A tenant company — mirrors `CompanySerializer`. Used by the Super-Admin
/// "Companies" screen and the tenant's own store settings.
class Company {
  final String id;
  final String name;
  final String? slug;
  final String? legalName;
  final String? logo;
  final String? email;
  final String? phone;
  final String? address;
  final String? poBox;
  final String? website;
  final String? tin;
  final String currency;
  final String? timezone;
  final bool taxEnabled;
  final double taxRate;
  final String? receiptHeader;
  final String? receiptFooter;
  final bool notifyLowStock;
  final bool isActive;
  final String subscriptionStatus; // TRIAL | ACTIVE | EXPIRED
  final String? trialEndsAt;
  final int? trialDaysLeft;
  final bool accessBlocked;
  final bool mobilePaymentEnabled;
  final String? paygalaClient;
  final String? paygalaPublicKey;
  final bool paygalaSecretSet;
  final int userCount;
  final int shopCount;

  const Company({
    required this.id,
    required this.name,
    this.slug,
    this.legalName,
    this.logo,
    this.email,
    this.phone,
    this.address,
    this.poBox,
    this.website,
    this.tin,
    this.currency = 'TZS',
    this.timezone,
    this.taxEnabled = false,
    this.taxRate = 0,
    this.receiptHeader,
    this.receiptFooter,
    this.notifyLowStock = true,
    this.isActive = true,
    this.subscriptionStatus = 'TRIAL',
    this.trialEndsAt,
    this.trialDaysLeft,
    this.accessBlocked = false,
    this.mobilePaymentEnabled = false,
    this.paygalaClient,
    this.paygalaPublicKey,
    this.paygalaSecretSet = false,
    this.userCount = 0,
    this.shopCount = 0,
  });

  factory Company.fromJson(Map<String, dynamic> j) => Company(
        id: j['id']?.toString() ?? '',
        name: j['name'] as String? ?? '',
        slug: j['slug'] as String?,
        legalName: j['legal_name'] as String?,
        logo: j['logo'] as String?,
        email: j['email'] as String?,
        phone: j['phone'] as String?,
        address: j['address'] as String?,
        poBox: j['po_box'] as String?,
        website: j['website'] as String?,
        tin: j['tin'] as String?,
        currency: j['currency'] as String? ?? 'TZS',
        timezone: j['timezone'] as String?,
        taxEnabled: j['tax_enabled'] as bool? ?? false,
        taxRate: _d(j['tax_rate']),
        receiptHeader: j['receipt_header'] as String?,
        receiptFooter: j['receipt_footer'] as String?,
        notifyLowStock: j['notify_low_stock'] as bool? ?? true,
        isActive: j['is_active'] as bool? ?? true,
        subscriptionStatus: j['subscription_status'] as String? ?? 'TRIAL',
        trialEndsAt: j['trial_ends_at'] as String?,
        trialDaysLeft: (j['trial_days_left'] as num?)?.toInt(),
        accessBlocked: j['access_blocked'] as bool? ?? false,
        mobilePaymentEnabled: j['mobile_payment_enabled'] as bool? ?? false,
        paygalaClient: j['paygala_client'] as String?,
        paygalaPublicKey: j['paygala_public_key'] as String?,
        paygalaSecretSet: j['paygala_secret_set'] as bool? ?? false,
        userCount: (j['user_count'] as num?)?.toInt() ?? 0,
        shopCount: (j['shops'] as List?)?.length ?? 0,
      );

  /// Writable fields for create/update.
  Map<String, dynamic> toJson() => {
        'name': name,
        'legal_name': legalName ?? '',
        'email': email ?? '',
        'phone': phone ?? '',
        'address': address ?? '',
        'po_box': poBox ?? '',
        'website': website ?? '',
        'tin': tin ?? '',
        'currency': currency,
        'tax_enabled': taxEnabled,
        'tax_rate': taxRate,
        'receipt_header': receiptHeader ?? '',
        'receipt_footer': receiptFooter ?? '',
        'notify_low_stock': notifyLowStock,
        'is_active': isActive,
      };
}
