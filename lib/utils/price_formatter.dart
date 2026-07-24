// lib/utils/price_formatter.dart
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class PriceInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Supprime tout sauf les chiffres
    final text = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Limite à 15 caractères
    if (text.length > 15) {
      return oldValue;
    }

    // ✅ Formate avec des espaces tous les 3 chiffres
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      if (i > 0 && (text.length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(text[i]);
    }

    final formatted = buffer.toString();

    return newValue.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

// ✅ InputFormatter pour les nombres simples (sans formatage)
class NumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Supprime tout sauf les chiffres et espaces
    final text = newValue.text.replaceAll(RegExp(r'[^0-9\s]'), '');

    if (text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Limite à 10 caractères
    if (text.length > 10) {
      return oldValue;
    }

    return newValue.copyWith(text: text);
  }
}

// ✅ Utilitaires pour les prix
class PriceUtils {
  // ✅ Nettoyer un prix (supprime espaces, virgules, points)
  static String cleanPrice(String value) {
    return value.replaceAll(RegExp(r'[.,\s]'), '');
  }

  // ✅ Parser un prix
  static double? parsePrice(String value) {
    final cleaned = cleanPrice(value);
    return double.tryParse(cleaned);
  }

  // ✅ Parser un entier
  static int? parseInt(String value) {
    final cleaned = cleanPrice(value);
    return int.tryParse(cleaned);
  }

  // ✅ Formater un prix
  static String formatPrice(double price) {
    return '${price.toStringAsFixed(0)} CFA';
  }

  // ✅ Formater un prix avec séparateurs
  static String formatPriceWithSeparator(double price) {
    final formatter = NumberFormat.decimalPattern('fr_FR');
    return '${formatter.format(price)} CFA';
  }

  // ✅ Calculer la marge
  static double calculateMargin(double purchasePrice, double sellingPrice) {
    if (purchasePrice == 0) return 0;
    return ((sellingPrice - purchasePrice) / purchasePrice) * 100;
  }

  // ✅ Formatter la marge
  static String formatMargin(double purchasePrice, double sellingPrice) {
    final margin = calculateMargin(purchasePrice, sellingPrice);
    return '${margin.toStringAsFixed(1)}%';
  }
}