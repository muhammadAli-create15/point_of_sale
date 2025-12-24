import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/store_provider.dart';
import '../../services/local_db/hive_service.dart';
import '../dashboard/dashboard_screen.dart';

class StoreSelectScreen extends StatefulWidget {
  const StoreSelectScreen({super.key});

  @override
  State<StoreSelectScreen> createState() => _StoreSelectScreenState();
}

class _StoreSelectScreenState extends State<StoreSelectScreen> {
  @override
  void initState() {
    super.initState();
    // Avoid build-time notifyListeners error
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StoreProvider>(context, listen: false).fetchStores();
    });
  }

  void _handleStoreSelection(BuildContext context, Map<String, dynamic> store) {
    HiveService.saveStore(store);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final storeProvider = Provider.of<StoreProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Store'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => storeProvider.fetchStores(),
          ),
        ],
      ),
      body: storeProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : storeProvider.error != null
          ? Center(child: Text(storeProvider.error!))
          : ListView.builder(
              itemCount: storeProvider.stores.length,
              itemBuilder: (_, index) {
                final store = storeProvider.stores[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    title: Text(store['name']),
                    subtitle: Text(
                      'Currency: ${store['currency']}, Timezone: ${store['timezone']}',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () => _handleStoreSelection(context, store),
                  ),
                );
              },
            ),
    );
  }
}
