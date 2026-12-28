import 'card_identity.dart';
import 'card_printing.dart';

class CardCatalogEntry {
  const CardCatalogEntry({
    required this.card,
    required this.printing,
  });

  final CardIdentity card;
  final CardPrinting printing;
}
