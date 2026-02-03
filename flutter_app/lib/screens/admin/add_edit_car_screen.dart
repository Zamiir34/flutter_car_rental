import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/car_provider.dart';
import '../../models/car.dart';

class AddEditCarScreen extends StatefulWidget {
  final Car? car;

  const AddEditCarScreen({super.key, this.car});

  @override
  State<AddEditCarScreen> createState() => _AddEditCarScreenState();
}

class _AddEditCarScreenState extends State<AddEditCarScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _typeController;
  late TextEditingController _priceController;
  late TextEditingController _descriptionController;
  late TextEditingController _imageController;
  late TextEditingController _featuresController;
  bool _availability = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.car?.carName ?? '');
    _typeController = TextEditingController(text: widget.car?.carType ?? '');
    _priceController = TextEditingController(text: widget.car?.pricePerDay.toString() ?? '');
    _descriptionController = TextEditingController(text: widget.car?.description ?? '');
    _imageController = TextEditingController(text: widget.car?.imageUrl ?? '');
    _featuresController = TextEditingController(text: widget.car?.features.join(', ') ?? '');
    _availability = widget.car?.availability ?? true;
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      final carProvider = Provider.of<CarProvider>(context, listen: false);
      
      final Map<String, dynamic> carData = {
        'carName': _nameController.text.trim(),
        'carType': _typeController.text.trim(),
        'pricePerDay': num.tryParse(_priceController.text.trim()) ?? 0,
        'description': _descriptionController.text.trim(),
        'imageUrl': _imageController.text.trim(),
        'availability': _availability,
        'features': _featuresController.text.split(',').map((e) => e.trim()).toList(),
      };

      String? error;
      if (widget.car == null) {
        error = await carProvider.addCar(carData);
      } else {
        error = await carProvider.updateCar(widget.car!.id, carData);
      }

      if (error != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red));
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(widget.car == null ? 'Car Added' : 'Car Updated'),
          backgroundColor: Colors.green
        ));
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.car == null ? 'Add Car' : 'Edit Car')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Car Name'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _typeController,
                decoration: const InputDecoration(labelText: 'Car Type (e.g. SUV)'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Price Per Day'),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty || num.tryParse(v) == null ? 'Valid number required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
               TextFormField(
                controller: _imageController,
                decoration: const InputDecoration(labelText: 'Image URL'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _featuresController,
                decoration: const InputDecoration(labelText: 'Features (comma separated)'),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Available'),
                value: _availability,
                onChanged: (val) => setState(() => _availability = val),
              ),
              const SizedBox(height: 24),
               Consumer<CarProvider>(
                  builder: (context, provider, _) {
                    return provider.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton(
                            onPressed: _submit,
                            child: Text(widget.car == null ? 'Add Car' : 'Update Car'),
                          );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
