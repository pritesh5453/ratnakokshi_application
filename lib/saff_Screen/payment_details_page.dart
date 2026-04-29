import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PaymentDetailsPage extends StatefulWidget {
  const PaymentDetailsPage({super.key});

  @override
  State<PaymentDetailsPage> createState() => _PaymentDetailsPageState();
}

class _PaymentDetailsPageState extends State<PaymentDetailsPage> {
  final _formKey = GlobalKey<FormState>();

  int _installmentCount = 2;
  final TextEditingController _totalAmountController = TextEditingController();

  List<TextEditingController> _amountControllers = [];
  List<TextEditingController> _dateControllers = [];
  List<DateTime?> _dueDates = [];

  final List<int> _installmentOptions = [1, 2, 3, 4, 5];

  @override
  void initState() {
    super.initState();
    _initializeInstallments();
  }

  void _initializeInstallments() {
    _amountControllers = List.generate(
      _installmentCount,
      (index) => TextEditingController(),
    );
    _dateControllers = List.generate(
      _installmentCount,
      (index) => TextEditingController(),
    );
    _dueDates = List.generate(_installmentCount, (index) => null);
  }

  void _updateInstallmentCount(int? newCount) {
    if (newCount == null) return;
    setState(() {
      _installmentCount = newCount;
      _disposeInstallmentControllers();
      _initializeInstallments();
    });
  }

  void _disposeInstallmentControllers() {
    for (var c in _amountControllers) c.dispose();
    for (var c in _dateControllers) c.dispose();
  }

  Future<void> _selectDueDate(int index) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.red,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dueDates[index] = picked;
        _dateControllers[index].text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  String? _validateAmount(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    final amount = double.tryParse(value);
    if (amount == null || amount <= 0) {
      return 'Enter a valid positive amount';
    }
    return null;
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Validate total amount
      final totalAmount = double.tryParse(_totalAmountController.text);
      if (totalAmount == null || totalAmount <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enter valid total amount'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Validate each installment
      double sumInstallments = 0;
      for (int i = 0; i < _installmentCount; i++) {
        final amountText = _amountControllers[i].text;
        if (amountText.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Installment ${i + 1}: Amount is required'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
        final amount = double.tryParse(amountText);
        if (amount == null || amount <= 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Installment ${i + 1}: Enter valid positive amount',
              ),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
        sumInstallments += amount;

        if (_dueDates[i] == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Installment ${i + 1}: Due date is required'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      }

      // Optional: Check sum matches total
      if (sumInstallments != totalAmount) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Sum of installments (₹$sumInstallments) does not equal total amount (₹$totalAmount)',
            ),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      // All valid
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment details saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      print('Total Amount: $totalAmount');
      print('Number of Installments: $_installmentCount');
      for (int i = 0; i < _installmentCount; i++) {
        print(
          'Installment ${i + 1}: ${_amountControllers[i].text}, Due: ${_dateControllers[i].text}',
        );
      }
    }
  }

  void _goBack() {
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _totalAmountController.dispose();
    _disposeInstallmentControllers();
    super.dispose();
  }

  Widget _buildSectionCard(String title, Widget content) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            content,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool required = false,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? customValidator,
    bool readOnly = false,
    VoidCallback? onTap,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
            children: required
                ? [
                    const TextSpan(
                      text: ' *',
                      style: TextStyle(color: Colors.red),
                    ),
                  ]
                : [],
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: readOnly,
          onTap: onTap,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: suffixIcon,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          validator:
              customValidator ??
              (required ? (value) => _validateRequired(value, label) : null),
        ),
      ],
    );
  }

  Widget _buildInstallmentCard(int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Installment ${index + 1}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    SizedBox(
                      width: constraints.maxWidth > 500 ? 250 : double.infinity,
                      child: _buildTextField(
                        label: 'Installment Amount',
                        controller: _amountControllers[index],
                        required: true,
                        hint: 'Enter amount',
                        keyboardType: TextInputType.number,
                        customValidator: (value) =>
                            _validateAmount(value, 'Installment Amount'),
                      ),
                    ),
                    SizedBox(
                      width: constraints.maxWidth > 500 ? 250 : double.infinity,
                      child: _buildTextField(
                        label: 'Due Date',
                        controller: _dateControllers[index],
                        required: true,
                        hint: 'Select date',
                        readOnly: true,
                        onTap: () => _selectDueDate(index),
                        suffixIcon: const Icon(
                          Icons.calendar_today,
                          size: 18,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Payment Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildSectionCard(
                'Payment Information',
                Column(
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: constraints.maxWidth > 500
                                  ? 250
                                  : double.infinity,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Number of Installments',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  DropdownButtonFormField<int>(
                                    value: _installmentCount,
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: Colors.grey.shade300,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(
                                          color: Colors.red,
                                          width: 2,
                                        ),
                                      ),
                                      filled: true,
                                      fillColor: Colors.white,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 14,
                                          ),
                                    ),
                                    items: _installmentOptions
                                        .map(
                                          (e) => DropdownMenuItem(
                                            value: e,
                                            child: Text(e.toString()),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: _updateInstallmentCount,
                                    validator: (value) => value == null
                                        ? 'Number of installments is required'
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: constraints.maxWidth > 500
                                  ? 250
                                  : double.infinity,
                              child: _buildTextField(
                                label: 'Total Installment Amount',
                                controller: _totalAmountController,
                                required: true,
                                hint: 'Enter total amount',
                                keyboardType: TextInputType.number,
                                customValidator: (value) =>
                                    _validateAmount(value, 'Total Amount'),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Installment Details',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(
                      _installmentCount,
                      (i) => _buildInstallmentCard(i),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 31, 160, 35),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'SUBMIT',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
