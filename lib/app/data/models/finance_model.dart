double _d(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString()) ?? 0;
}

/// A ledger account — mirrors `AccountSerializer`.
/// `type` is ASSET, LIABILITY, EQUITY, INCOME or EXPENSE.
class Account {
  final String id;
  final String code;
  final String name;
  final String type;
  final String typeDisplay;
  final String normalBalance;
  final bool isCash;
  final bool isSystem;
  final bool isActive;
  final String? description;
  final double balance;

  const Account({
    required this.id,
    required this.code,
    required this.name,
    this.type = '',
    this.typeDisplay = '',
    this.normalBalance = '',
    this.isCash = false,
    this.isSystem = false,
    this.isActive = true,
    this.description,
    this.balance = 0,
  });

  factory Account.fromJson(Map<String, dynamic> j) => Account(
        id: j['id']?.toString() ?? '',
        code: j['code'] as String? ?? '',
        name: j['name'] as String? ?? '',
        type: j['type'] as String? ?? '',
        typeDisplay: j['type_display'] as String? ?? '',
        normalBalance: j['normal_balance'] as String? ?? '',
        isCash: j['is_cash'] as bool? ?? false,
        isSystem: j['is_system'] as bool? ?? false,
        isActive: j['is_active'] as bool? ?? true,
        description: j['description'] as String?,
        balance: _d(j['balance']),
      );
}

/// One side of a journal entry — mirrors `JournalLineSerializer`.
class JournalLine {
  final String id;
  final String? account;
  final String accountCode;
  final String accountName;
  final double debit;
  final double credit;
  final String? memo;

  const JournalLine({
    required this.id,
    this.account,
    this.accountCode = '',
    this.accountName = '',
    this.debit = 0,
    this.credit = 0,
    this.memo,
  });

  factory JournalLine.fromJson(Map<String, dynamic> j) => JournalLine(
        id: j['id']?.toString() ?? '',
        account: j['account']?.toString(),
        accountCode: j['account_code'] as String? ?? '',
        accountName: j['account_name'] as String? ?? '',
        debit: _d(j['debit']),
        credit: _d(j['credit']),
        memo: j['memo'] as String?,
      );
}

/// A double-entry journal entry — mirrors `JournalEntrySerializer`.
class JournalEntry {
  final String id;
  final String? date;
  final String reference;
  final String? memo;
  final String source;
  final String sourceDisplay;
  final double total;
  final List<JournalLine> lines;
  final String? createdAt;

  const JournalEntry({
    required this.id,
    this.date,
    this.reference = '',
    this.memo,
    this.source = '',
    this.sourceDisplay = '',
    this.total = 0,
    this.lines = const [],
    this.createdAt,
  });

  factory JournalEntry.fromJson(Map<String, dynamic> j) => JournalEntry(
        id: j['id']?.toString() ?? '',
        date: j['date'] as String?,
        reference: j['reference'] as String? ?? '',
        memo: j['memo'] as String?,
        source: j['source'] as String? ?? '',
        sourceDisplay: j['source_display'] as String? ?? '',
        total: _d(j['total']),
        lines: (j['lines'] as List? ?? const [])
            .map((e) => JournalLine.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        createdAt: j['created_at'] as String?,
      );
}

/// A recorded expense — mirrors `ExpenseSerializer`.
class Expense {
  final String id;
  final String? date;
  final String? account;
  final String accountName;
  final String? paidFrom;
  final String paidFromName;
  final double amount;
  final String? payee;
  final String? memo;
  final String? reference;

  const Expense({
    required this.id,
    this.date,
    this.account,
    this.accountName = '',
    this.paidFrom,
    this.paidFromName = '',
    this.amount = 0,
    this.payee,
    this.memo,
    this.reference,
  });

  factory Expense.fromJson(Map<String, dynamic> j) => Expense(
        id: j['id']?.toString() ?? '',
        date: j['date'] as String?,
        account: j['account']?.toString(),
        accountName: j['account_name'] as String? ?? '',
        paidFrom: j['paid_from']?.toString(),
        paidFromName: j['paid_from_name'] as String? ?? '',
        amount: _d(j['amount']),
        payee: j['payee'] as String?,
        memo: j['memo'] as String?,
        reference: j['reference'] as String?,
      );
}
