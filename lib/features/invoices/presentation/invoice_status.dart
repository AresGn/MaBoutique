import 'package:flutter/material.dart';

import '../../../core/models/app_models.dart';

/// Label + colour of an invoice status, shared by the invoices list, the
/// invoice details and the reports history.
String invoiceStatusLabel(
  SaleStatus status, {
  bool isReturnDocument = false,
}) {
  if (isReturnDocument) return 'Retour';
  switch (status) {
    case SaleStatus.completed:
      return 'Terminée';
    case SaleStatus.partiallyReturned:
      return 'Rendue en partie';
    case SaleStatus.returned:
      return 'Rendue';
    case SaleStatus.cancelled:
      return 'Annulée';
  }
}

Color invoiceStatusColor(SaleStatus status, {bool isReturnDocument = false}) {
  if (isReturnDocument) return Colors.deepOrange;
  switch (status) {
    case SaleStatus.completed:
      return Colors.green;
    case SaleStatus.partiallyReturned:
      return Colors.amber.shade800;
    case SaleStatus.returned:
      return Colors.orange;
    case SaleStatus.cancelled:
      return Colors.red;
  }
}
