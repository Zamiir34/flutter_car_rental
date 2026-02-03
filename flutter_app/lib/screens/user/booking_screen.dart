import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/car.dart';
import '../../providers/booking_provider.dart';

class BookingScreen extends StatefulWidget {
  final Car car;

  const BookingScreen({super.key, required this.car});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart 
          ? DateTime.now() 
          : (_startDate != null ? _startDate!.add(const Duration(days: 1)) : DateTime.now().add(const Duration(days: 1))),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
           // Reset end date if it's before start date
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = null;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  double get _totalPrice {
    if (_startDate == null || _endDate == null) return 0;
    final duration = _endDate!.difference(_startDate!).inDays;
    // Minimum 1 day charge even if same day return (though logic above ensures endDate > startDate usually, or user picks same day)
    // If same user picks same day, diff is 0.
    int days = duration == 0 ? 1 : duration;
    if (days < 0) days = 0; // Should not happen with UI checks
    return days * widget.car.pricePerDay.toDouble();
  }

  Future<void> _submitBooking() async {
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select start and end dates')),
      );
      return;
    }

    final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
    final error = await bookingProvider.createBooking({
      'carId': widget.car.id,
      'startDate': _startDate!.toIso8601String(),
      'endDate': _endDate!.toIso8601String(),
      'totalPrice': _totalPrice,
    });

    if (!mounted) return;

    if (error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking created successfully!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context); // Go back
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Car')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Booking ${widget.car.carName}',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ListTile(
              title: Text(_startDate == null ? 'Select Start Date' : 'Start Date: ${_dateFormat.format(_startDate!)}'),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _selectDate(context, true),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: const BorderSide(color: Colors.grey)),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: Text(_endDate == null ? 'Select End Date' : 'End Date: ${_dateFormat.format(_endDate!)}'),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _selectDate(context, false), // Fix: Ensure _startDate is selected first or handle null
              enabled: _startDate != null,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: _startDate != null ? Colors.grey : Colors.grey[300]!)),
            ),
             if (_startDate == null)
              const Padding(
                padding: EdgeInsets.only(left: 16, top: 4),
                child: Text('Please select start date first', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Price per day:', style: TextStyle(fontSize: 16)),
                        Text('\$${widget.car.pricePerDay}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Price:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('\$${_totalPrice.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            Consumer<BookingProvider>(
              builder: (context, booking, _) {
                return booking.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _startDate != null && _endDate != null ? _submitBooking : null,
                        child: const Text('Confirm Booking', style: TextStyle(fontSize: 18)),
                      );
              },
            ),
          ],
        ),
      ),
    );
  }
}
