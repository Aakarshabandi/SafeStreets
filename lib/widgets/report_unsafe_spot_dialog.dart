import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class ReportUnsafeSpotDialog extends StatefulWidget {
  final Function(double, double, String, int, String?) onReport;

  const ReportUnsafeSpotDialog({super.key, required this.onReport});

  @override
  State<ReportUnsafeSpotDialog> createState() => _ReportUnsafeSpotDialogState();
}

class _ReportUnsafeSpotDialogState extends State<ReportUnsafeSpotDialog> {
  String _selectedType = 'crime';
  int _severity = 3;
  final _descriptionController = TextEditingController();
  LatLng? _currentLocation;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);
    try {
      final position = await Geolocator.getCurrentPosition();
      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
        _isLoading = false;
      });
    } catch (e) {
      // Fallback location
      setState(() {
        _currentLocation = const LatLng(17.3850, 78.4867);
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_currentLocation != null) {
      widget.onReport(
        _currentLocation!.latitude,
        _currentLocation!.longitude,
        _selectedType,
        _severity,
        _descriptionController.text.isEmpty ? null : _descriptionController.text,
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Report Unsafe Spot'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Type:'),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'crime', label: Text('Crime')),
                ButtonSegment(value: 'lighting', label: Text('Lighting')),
              ],
              selected: {_selectedType},
              onSelectionChanged: (Set<String> newSelection) {
                setState(() {
                  _selectedType = newSelection.first;
                });
              },
            ),
            const SizedBox(height: 16),
            Text('Severity: $_severity/5'),
            Slider(
              value: _severity.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: '$_severity',
              onChanged: (value) {
                setState(() {
                  _severity = value.round();
                });
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_currentLocation != null)
              Text(
                'Location: ${_currentLocation!.latitude.toStringAsFixed(4)}, ${_currentLocation!.longitude.toStringAsFixed(4)}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _currentLocation != null ? _submit : null,
          child: const Text('Report'),
        ),
      ],
    );
  }
}

