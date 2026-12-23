import 'package:flutter/material.dart';

import '../../../core/models/app_models.dart';
import '../../../core/widgets/cards.dart';
import '../../../core/widgets/etat_visuel.dart';

/// Pastille de l'état d'une vente, commune à la liste, au détail et au point.
/// Une vente à crédit reste en alerte tant qu'elle n'est pas payée. Une vente
/// annulée est grise : le rouge est réservé aux dettes et au stock bas.
Widget invoiceStatusChip(SaleSummary sale) => switch (sale.status) {
      SaleStatus.completed when sale.resteDu > 0 =>
        const EtatChip(etat: EtatVisuel.alerte, label: 'Crédit'),
      SaleStatus.completed => const EtatChip(etat: EtatVisuel.bon, label: 'Terminée'),
      SaleStatus.cancelled => const StatusChip(label: 'Annulée', color: Colors.blueGrey),
    };
