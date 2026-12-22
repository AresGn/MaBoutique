import 'package:flutter/material.dart';

import '../../../core/models/app_models.dart';

/// Libellé et couleur de l'état d'une vente, communs à la liste, au détail
/// et au point.
String invoiceStatusLabel(SaleStatus status) => switch (status) {
      SaleStatus.completed => 'Terminée',
      SaleStatus.cancelled => 'Annulée',
    };

Color invoiceStatusColor(SaleStatus status) => switch (status) {
      SaleStatus.completed => Colors.green,
      SaleStatus.cancelled => Colors.red,
    };
