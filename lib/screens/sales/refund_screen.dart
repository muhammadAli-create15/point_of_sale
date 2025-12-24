import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RefundScreen extends StatefulWidget {
  const RefundScreen({super.key});

  @override
  State<RefundScreen> createState() => _RefundScreenState();
}

class _RefundScreenState extends State<RefundScreen> {
  final _formKey = GlobalKey<FormState>();
  final _receiptController = TextEditingController();
  String? _reason;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Process Refund')),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _receiptController,
                decoration: const InputDecoration(
                  labelText: 'Receipt Number',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Enter receipt number' : null,
              ),
              SizedBox(height: 16.h),
              DropdownButtonFormField<String>(
                value: _reason,
                items:
                    [
                          'Item Defective',
                          'Wrong Item',
                          'Customer Cancelled',
                          'Other',
                        ]
                        .map(
                          (reason) => DropdownMenuItem(
                            value: reason,
                            child: Text(reason),
                          ),
                        )
                        .toList(),
                onChanged: (value) => setState(() => _reason = value),
                decoration: const InputDecoration(
                  labelText: 'Refund Reason',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null ? 'Select a reason' : null,
              ),
              SizedBox(height: 24.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Refund processed successfully!'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Confirm Refund'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
