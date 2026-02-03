import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/car_provider.dart';
import 'add_edit_car_screen.dart';

class ManageCarsScreen extends StatefulWidget {
  const ManageCarsScreen({super.key});

  @override
  State<ManageCarsScreen> createState() => _ManageCarsScreenState();
}

class _ManageCarsScreenState extends State<ManageCarsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      Provider.of<CarProvider>(context, listen: false).fetchCars();
    });
  }

  Future<void> _deleteCar(String id) async {
    final confirm = await Get.defaultDialog<bool>(
      title: 'Delete Car',
      middleText: 'Are you sure you want to delete this car?',
      textConfirm: 'Yes',
      textCancel: 'No',
      confirmTextColor: Colors.white,
      onConfirm: () => Get.back(result: true),
      onCancel: () => Get.back(result: false),
    );

    if (confirm == true && mounted) {
      final error = await Provider.of<CarProvider>(context, listen: false).deleteCar(id);
      if (error != null) {
        Get.snackbar('Error', error, backgroundColor: Colors.red.withAlpha(50), snackPosition: SnackPosition.BOTTOM);
      } else {
        Get.snackbar('Success', 'Car Deleted', backgroundColor: Colors.green.withAlpha(50), snackPosition: SnackPosition.BOTTOM);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Cars')),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => Get.to(() => const AddEditCarScreen()),
      ),
      body: Consumer<CarProvider>(
        builder: (context, carProvider, child) {
          if (carProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (carProvider.error != null) {
            return Center(child: Text(carProvider.error!));
          }

          if (carProvider.cars.isEmpty) {
            return const Center(child: Text('No cars found'));
          }

          return ListView.builder(
            itemCount: carProvider.cars.length,
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemBuilder: (context, index) {
              final car = carProvider.cars[index];
              return Card(
                elevation: 0,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: car.imageUrl != null 
                        ? Image.network(car.imageUrl!, width: 60, height: 60, fit: BoxFit.cover, errorBuilder: (c,e,s) => const Icon(Icons.car_repair, size: 40)) 
                        : const Icon(Icons.car_repair, size: 40),
                  ),
                  title: Text(car.carName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('\$${car.pricePerDay}/day - ${car.availability ? 'Available' : 'Booked'}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => Get.to(() => AddEditCarScreen(car: car)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteCar(car.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
