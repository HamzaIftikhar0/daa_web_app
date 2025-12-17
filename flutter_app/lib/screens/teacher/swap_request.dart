import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/timetable_provider.dart';
import '../../models/timetable_slot.dart';
import '../../services/api_service.dart';

class RequestSwapScreen extends StatefulWidget {
  const RequestSwapScreen({Key? key}) : super(key: key);

  @override
  State<RequestSwapScreen> createState() => _RequestSwapScreenState();
}

class _RequestSwapScreenState extends State<RequestSwapScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  TimetableSlot? _currentSlot;
  TimetableSlot? _requestedSlot;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timetableProvider = Provider.of<TimetableProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Swap'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select your current class to swap:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<TimetableSlot>(
                value: _currentSlot,
                decoration: const InputDecoration(
                  labelText: 'Current Class',
                  border: OutlineInputBorder(),
                ),
                items: timetableProvider.slots.map((slot) {
                  return DropdownMenuItem(
                    value: slot,
                    child: Text('${slot.day} - ${slot.timeSlot} - ${slot.courseName}'),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _currentSlot = value),
                validator: (value) => value == null ? 'Please select a class' : null,
              ),
              const SizedBox(height: 24),
              const Text(
                'Select the slot you want to swap with:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<TimetableSlot>(
                value: _requestedSlot,
                decoration: const InputDecoration(
                  labelText: 'Requested Slot',
                  border: OutlineInputBorder(),
                ),
                items: timetableProvider.slots.map((slot) {
                  return DropdownMenuItem(
                    value: slot,
                    child: Text('${slot.day} - ${slot.timeSlot} - ${slot.courseName}'),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _requestedSlot = value),
                validator: (value) => value == null ? 'Please select a slot' : null,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _reasonController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Reason for swap',
                  border: OutlineInputBorder(),
                  hintText: 'Explain why you need this swap...',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please provide a reason';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitRequest,
                  child: const Text('Submit Request'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await ApiService.submitSwapRequest(
        currentSlotId: _currentSlot!.id,
        requestedSlotId: _requestedSlot!.id,
        reason: _reasonController.text.trim(),
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Swap request submitted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        _formKey.currentState!.reset();
        setState(() {
          _currentSlot = null;
          _requestedSlot = null;
          _reasonController.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
