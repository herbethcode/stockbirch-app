import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_colors.dart';
import '../modules/shared/paginated_list_controller.dart';

/// Rounded search field used on every list screen.
class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search),
        isDense: true,
      ),
    );
  }
}

/// Centered icon + message for empty / error states, with an optional retry.
class StatusPlaceholder extends StatelessWidget {
  const StatusPlaceholder({
    super.key,
    required this.icon,
    required this.message,
    this.retryLabel,
    this.onRetry,
  });

  final IconData icon;
  final String message;
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.secondary),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(retryLabel ?? 'Search'.tr),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Reactive list bound to a [PaginatedListController]: handles loading, error,
/// empty, pull-to-refresh and infinite scroll. Supply an [itemBuilder] and an
/// [emptyMessage].
class PaginatedListView<T> extends StatelessWidget {
  const PaginatedListView({
    super.key,
    required this.controller,
    required this.itemBuilder,
    required this.emptyMessage,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 24),
    this.separator,
    this.header,
  });

  final PaginatedListController<T> controller;
  final Widget Function(BuildContext, T) itemBuilder;
  final String emptyMessage;
  final EdgeInsets padding;
  final Widget? separator;

  /// Optional widget rendered above the list (scrolls with it) — e.g. a stats
  /// / charts panel. Shown even when the list itself is empty.
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.items.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.error.value != null && controller.items.isEmpty) {
        return StatusPlaceholder(
          icon: Icons.cloud_off,
          message: controller.error.value!,
          retryLabel: 'Search'.tr,
          onRetry: controller.refreshList,
        );
      }
      if (controller.items.isEmpty) {
        return RefreshIndicator(
          onRefresh: controller.refreshList,
          child: ListView(
            padding: padding,
            children: [
              ?header,
              SizedBox(height: MediaQuery.of(context).size.height * 0.18),
              StatusPlaceholder(
                icon: Icons.inbox_outlined,
                message: emptyMessage,
              ),
            ],
          ),
        );
      }

      final headerCount = header != null ? 1 : 0;
      return RefreshIndicator(
        onRefresh: controller.refreshList,
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.pixels >= n.metrics.maxScrollExtent - 240) {
              controller.loadMore();
            }
            return false;
          },
          child: ListView.separated(
            padding: padding,
            itemCount: controller.items.length + 1 + headerCount,
            separatorBuilder: (_, _) =>
                separator ?? const SizedBox(height: 10),
            itemBuilder: (context, index) {
              if (headerCount == 1 && index == 0) return header!;
              final i = index - headerCount;
              if (i >= controller.items.length) {
                return Obx(
                  () => controller.isLoadingMore.value
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : const SizedBox.shrink(),
                );
              }
              return itemBuilder(context, controller.items[i]);
            },
          ),
        ),
      );
    });
  }
}
