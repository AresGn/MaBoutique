import 'package:flutter/material.dart';

import '../../../core/models/app_models.dart';
import '../../../core/widgets/cards.dart';
import '../../../core/widgets/etat_visuel.dart';

/// Libellé et pastille de l'état d'une vente, communs à la liste, au détail
/// et au point.
String invoiceStatusLabel(SaleStatus status) => switch (status) {
      SaleStatus.completed => 'Terminée',
      SaleStatus.cancelled => 'Annulée',
    };

/// Une vente annulée est grise : le rouge est réservé aux dettes et au stock bas.
Widget invoiceStatusChip(SaleStatus status) => switch (status) {
      SaleStatus.completed =>
        EtatChip(etat: EtatVisuel.bon, label: invoiceStatusLabel(status)),
      SaleStatus.cancelled =>
        StatusChip(label: invoiceStatusLabel(status), color: Colors.blueGrey),
    };
