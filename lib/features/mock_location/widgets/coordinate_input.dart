import 'package:flutter/material.dart';

class CoordinateInput extends StatefulWidget {
  final void Function(double latitude, double longitude) onSubmit;

  const CoordinateInput({super.key, required this.onSubmit});

  @override
  State<CoordinateInput> createState() => _CoordinateInputState();
}

class _CoordinateInputState extends State<CoordinateInput> {
  final _formKey = GlobalKey<FormState>();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  String? _validateLatitude(String? value) {
    if (value == null || value.isEmpty) return 'Required';
    final lat = double.tryParse(value);
    if (lat == null) return 'Invalid number';
    if (lat < -90 || lat > 90) return 'Must be between -90 and 90';
    return null;
  }

  String? _validateLongitude(String? value) {
    if (value == null || value.isEmpty) return 'Required';
    final lng = double.tryParse(value);
    if (lng == null) return 'Invalid number';
    if (lng < -180 || lng > 180) return 'Must be between -180 and 180';
    return null;
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final lat = double.parse(_latController.text);
      final lng = double.parse(_lngController.text);
      widget.onSubmit(lat, lng);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Mock location set to ($lat, $lng)'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Manual Coordinates',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _latController,
                      decoration: const InputDecoration(
                        labelText: 'Latitude',
                        hintText: '40.7128',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true, signed: true),
                      validator: _validateLatitude,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _lngController,
                      decoration: const InputDecoration(
                        labelText: 'Longitude',
                        hintText: '-74.0060',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true, signed: true),
                      validator: _validateLongitude,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.my_location),
                  label: const Text('Set Mock Location'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
