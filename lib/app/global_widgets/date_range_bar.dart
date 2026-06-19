import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// A compact From/To date-range picker bar. Calls [onChanged] whenever either
/// bound changes; pass `null` for an open-ended bound. Includes a clear action.
class DateRangeBar extends StatelessWidget {
  const DateRangeBar({
    super.key,
    required this.from,
    required this.to,
    required this.onChanged,
  });

  final DateTime? from;
  final DateTime? to;
  final void Function(DateTime? from, DateTime? to) onChanged;

  static final _fmt = DateFormat('dd MMM yyyy');

  Future<void> _pick(BuildContext context, bool isFrom) async {
    final initial = (isFrom ? from : to) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    onChanged(isFrom ? picked : from, isFrom ? to : picked);
  }

  @override
  Widget build(BuildContext context) {
    final hasRange = from != null || to != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _pick(context, true),
              icon: const Icon(Icons.calendar_today, size: 16),
              label: Text(from == null ? 'From'.tr : _fmt.format(from!),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _pick(context, false),
              icon: const Icon(Icons.event, size: 16),
              label: Text(to == null ? 'To'.tr : _fmt.format(to!),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
          if (hasRange)
            IconButton(
              tooltip: 'Clear'.tr,
              icon: const Icon(Icons.clear),
              onPressed: () => onChanged(null, null),
            ),
        ],
      ),
    );
  }
}
