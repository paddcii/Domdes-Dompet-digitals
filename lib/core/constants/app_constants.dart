import 'package:flutter/material.dart';

class AppConstants {
  static const appName = 'Domde';
  static const appVersion = '1.2.0';
  static const budgetWarningRatio = 0.8;
  static const lockAfterSeconds = 30;
  static const pinLength = 6;

  static const walletTypes = ['Cash', 'Bank', 'E-Wallet', 'Kartu'];

  static const _icons = <String, IconData>{
    'restaurant': Icons.restaurant,
    'directions_car': Icons.directions_car,
    'receipt_long': Icons.receipt_long,
    'shopping_bag': Icons.shopping_bag,
    'movie': Icons.movie,
    'medical_services': Icons.medical_services,
    'school': Icons.school,
    'category': Icons.category,
    'payments': Icons.payments,
    'card_giftcard': Icons.card_giftcard,
    'savings': Icons.savings,
  };

  static IconData icon(String? key) => _icons[key] ?? Icons.category;

  static IconData walletIcon(String type) => switch (type) {
        'Bank' => Icons.account_balance,
        'E-Wallet' => Icons.phone_android,
        'Kartu' => Icons.credit_card,
        _ => Icons.payments,
      };

  static int walletColor(String type) => switch (type) {
        'Bank' => 0xFF1565C0,
        'E-Wallet' => 0xFF6A1B9A,
        'Kartu' => 0xFFEF6C00,
        _ => 0xFF2E7D32,
      };

  /// (nama, ikon, warna)
  static const expenseSeeds = <(String, String, int)>[
    ('Makanan', 'restaurant', 0xFFEF6C00),
    ('Transportasi', 'directions_car', 0xFF1E88E5),
    ('Tagihan', 'receipt_long', 0xFF8E24AA),
    ('Belanja', 'shopping_bag', 0xFFD81B60),
    ('Hiburan', 'movie', 0xFF00ACC1),
    ('Kesehatan', 'medical_services', 0xFF43A047),
    ('Pendidikan', 'school', 0xFF5E35B1),
    ('Lainnya', 'category', 0xFF757575),
  ];

  static const incomeSeeds = <(String, String, int)>[
    ('Gaji', 'payments', 0xFF2E7D32),
    ('Bonus', 'card_giftcard', 0xFF00897B),
    ('Pemasukan Lain', 'savings', 0xFF558B2F),
  ];

  static const fallbackExpenseCategory = 'Lainnya';

  /// Kata kunci untuk saran kategori otomatis (huruf kecil).
  static const categoryKeywords = <String, List<String>>{
    'Makanan': [
      'indomie', 'mie', 'roti', 'teh', 'kopi', 'nasi', 'ayam', 'susu', 'snack',
      'makan', 'resto', 'warung', 'bakso', 'burger', 'pizza', 'minum', 'aqua',
      'telur', 'beras', 'starbucks', 'kfc', 'mcdonald', 'coklat', 'biskuit',
    ],
    'Transportasi': [
      'pertalite', 'pertamax', 'shell', 'bensin', 'solar', 'bbm', 'parkir',
      'tol', 'gojek', 'grab', 'ojek', 'krl', 'transjakarta', 'pertamina',
      'spbu', 'vivo',
    ],
    'Tagihan': [
      'pulsa', 'internet', 'listrik', 'pln', 'token', 'wifi', 'indihome',
      'paket data', 'pdam', 'bpjs', 'telkomsel',
    ],
    'Belanja': [
      'sabun', 'shampoo', 'deterjen', 'pakaian', 'baju', 'sepatu', 'tas',
      'tokopedia', 'shopee', 'lazada', 'tisu',
    ],
    'Hiburan': ['bioskop', 'cinema', 'xxi', 'netflix', 'spotify', 'game', 'steam', 'tiket'],
    'Kesehatan': ['apotek', 'obat', 'vitamin', 'klinik', 'dokter', 'rumah sakit', 'kimia farma', 'guardian', 'watsons'],
    'Pendidikan': ['buku', 'kursus', 'spp', 'kuliah', 'alat tulis', 'fotokopi', 'print'],
  };

  static const knownMerchants = [
    'indomaret', 'alfamart', 'alfamidi', 'lawson', 'circle k', 'familymart',
    'shell', 'pertamina', 'starbucks', 'kfc', 'mcdonald', 'hypermart',
    'superindo', 'giant', 'guardian', 'kimia farma', 'watsons',
  ];
}
