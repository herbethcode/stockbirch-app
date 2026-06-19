import 'package:flutter/material.dart';

import 'pos_cart_panel.dart';

/// Phone presentation of the cart: a tall modal bottom sheet wrapping the
/// shared [PosCartPanel]. On tablet/desktop the panel is pinned beside the
/// product grid instead (see `pos_view.dart`).
class PosCheckoutSheet extends StatelessWidget {
  const PosCheckoutSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.9,
      child: const PosCartPanel(showHandle: true),
    );
  }
}
