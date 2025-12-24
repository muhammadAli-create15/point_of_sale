import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart' as path_provider;

class HiveService {
  static const String productBoxName = 'products';
  static const String saleBoxName = 'sales';
  static const String customerBoxName = 'customers';
  static const String storeBoxName = 'store';
  static const String settingsBoxName = 'settings';
  static const String receiptBoxName = 'receipts';

  static Future<void> init() async {
    final appDir = await path_provider.getApplicationDocumentsDirectory();
    Hive.init(appDir.path);

    // ❌ Remove adapter registration (we're storing maps, not typed objects)

    // ✅ Open all required boxes as generic
    await Hive.openBox(productBoxName);
    await Hive.openBox(saleBoxName);
    await Hive.openBox(customerBoxName);
    await Hive.openBox(settingsBoxName);
    await Hive.openBox(storeBoxName);
    await Hive.openBox(receiptBoxName);
  }

  // ✅ Box getters (all generic)
  static Box get productBox => Hive.box(productBoxName);
  static Box get saleBox => Hive.box(saleBoxName);
  static Box get customerBox => Hive.box(customerBoxName);
  static Box get settingsBox => Hive.box(settingsBoxName);
  static Box get storeBox => Hive.box(storeBoxName);

  // ✅ Store helper
  static void saveStore(Map<String, dynamic> store) {
    print('Saving store: ${store['name']}');
    storeBox.put('selected_id', store['id']);
    storeBox.put('store_name', store['name']);
    storeBox.put('store_currency', store['currency']);
    storeBox.put('store_timezone', store['timezone']);
  }
}

// ✅ Sale helper
Future<void> saveSaleToHive(Map<String, dynamic> sale) async {
  final box = Hive.isBoxOpen(HiveService.saleBoxName)
      ? Hive.box(HiveService.saleBoxName)
      : await Hive.openBox(HiveService.saleBoxName);

  final saleId = sale['id'].toString();
  await box.put(saleId, sale);
}
