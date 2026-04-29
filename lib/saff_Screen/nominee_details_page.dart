import 'package:flutter/material.dart';
import 'package:ratnakokshi_application/saff_Screen/payment_details_page.dart';

class NomineeDetailsPage extends StatefulWidget {
  const NomineeDetailsPage({super.key});

  @override
  State<NomineeDetailsPage> createState() => _NomineeDetailsPageState();
}

class _NomineeDetailsPageState extends State<NomineeDetailsPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for nominee fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();
  final TextEditingController _companyNameController = TextEditingController();
  final TextEditingController _companyContactController =
      TextEditingController();
  final TextEditingController _companyAddressController =
      TextEditingController();

  // Dropdown value
  String? _relation;

  // Company toggle
  bool _hasCompany = false;

  final List<String> _relations = [
    'Father',
    'Mother',
    'Spouse',
    'Son',
    'Daughter',
    'Brother',
    'Sister',
    'Friend',
    'Other',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    _companyNameController.dispose();
    _companyContactController.dispose();
    _companyAddressController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  String? _validateMobile(String? value) {
    if (value == null || value.isEmpty) {
      return 'Contact number is required';
    }
    if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
      return 'Enter valid 10-digit mobile number';
    }
    return null;
  }

  String? _validatePincode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Pincode is required';
    }
    if (!RegExp(r'^[0-9]{6}$').hasMatch(value)) {
      return 'Enter valid 6-digit pincode';
    }
    return null;
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Additional validation for company fields if hasCompany is true
      bool companyValid = true;
      if (_hasCompany) {
        if (_companyNameController.text.trim().isEmpty) {
          companyValid = false;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Company Name is required'),
              backgroundColor: Colors.red,
            ),
          );
        } else if (_companyContactController.text.trim().isEmpty) {
          companyValid = false;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Company Contact Number is required'),
              backgroundColor: Colors.red,
            ),
          );
        } else if (!RegExp(
          r'^[0-9]{10}$',
        ).hasMatch(_companyContactController.text.trim())) {
          companyValid = false;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Enter valid 10-digit company contact number'),
              backgroundColor: Colors.red,
            ),
          );
        } else if (_companyAddressController.text.trim().isEmpty) {
          companyValid = false;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Company Address is required'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }

      if (companyValid) {
        // Save data here
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nominee details saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        print('Nominee Name: ${_nameController.text}');
        print('Relation: $_relation');
        print('Has Company: $_hasCompany');
      }
    }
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
          decoration: InputDecoration(
            hintText: hint,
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

  Widget _buildDropdownField({
    required String label,
    required List<String> items,
    required String? value,
    required void Function(String?) onChanged,
    bool required = false,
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
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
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
          items: items
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
          onChanged: onChanged,
          validator: required
              ? (value) => value == null ? '$label is required' : null
              : null,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Nominee Details',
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
                'Nominee Information',
                Column(
                  children: [
                    // Row 1: Name, Contact Number
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: constraints.maxWidth > 600
                                  ? 250
                                  : double.infinity,
                              child: _buildTextField(
                                label: 'Name',
                                controller: _nameController,
                                required: true,
                                hint: 'Full name of nominee',
                              ),
                            ),
                            SizedBox(
                              width: constraints.maxWidth > 600
                                  ? 250
                                  : double.infinity,
                              child: _buildTextField(
                                label: 'Contact Number',
                                controller: _contactController,
                                required: true,
                                hint: '10-digit mobile number',
                                keyboardType: TextInputType.phone,
                                customValidator: _validateMobile,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // Row 2: Address, City, Pincode
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: constraints.maxWidth > 600
                                  ? 300
                                  : double.infinity,
                              child: _buildTextField(
                                label: 'Address',
                                controller: _addressController,
                                required: true,
                                hint: 'House/Street/Area',
                              ),
                            ),
                            SizedBox(
                              width: constraints.maxWidth > 600
                                  ? 200
                                  : double.infinity,
                              child: _buildTextField(
                                label: 'City',
                                controller: _cityController,
                                required: true,
                                hint: 'City name',
                              ),
                            ),
                            SizedBox(
                              width: constraints.maxWidth > 600
                                  ? 200
                                  : double.infinity,
                              child: _buildTextField(
                                label: 'Pin Code',
                                controller: _pincodeController,
                                required: true,
                                hint: '6-digit pincode',
                                keyboardType: TextInputType.number,
                                customValidator: _validatePincode,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // Row 3: Relation dropdown and Company radio
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: constraints.maxWidth > 600
                                  ? 250
                                  : double.infinity,
                              child: _buildDropdownField(
                                label: 'Relation',
                                items: _relations,
                                value: _relation,
                                onChanged: (val) =>
                                    setState(() => _relation = val),
                                required: true,
                              ),
                            ),
                            SizedBox(
                              width: constraints.maxWidth > 600
                                  ? 300
                                  : double.infinity,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Do you have Company?',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Radio<bool>(
                                        value: true,
                                        groupValue: _hasCompany,
                                        onChanged: (val) =>
                                            setState(() => _hasCompany = val!),
                                        activeColor: Colors.red,
                                      ),
                                      const Text('Yes'),
                                      const SizedBox(width: 16),
                                      Radio<bool>(
                                        value: false,
                                        groupValue: _hasCompany,
                                        onChanged: (val) =>
                                            setState(() => _hasCompany = val!),
                                        activeColor: Colors.red,
                                      ),
                                      const Text('No'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Company Details Section (shown only if hasCompany is true)
              if (_hasCompany)
                _buildSectionCard(
                  'Company Details',
                  LayoutBuilder(
                    builder: (context, constraints) {
                      return Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          SizedBox(
                            width: constraints.maxWidth > 600
                                ? 350
                                : double.infinity,
                            child: _buildTextField(
                              label: 'Company Name',
                              controller: _companyNameController,
                              required: true,
                              hint: 'Enter company name',
                            ),
                          ),
                          SizedBox(
                            width: constraints.maxWidth > 600
                                ? 350
                                : double.infinity,
                            child: _buildTextField(
                              label: 'Company Contact Number',
                              controller: _companyContactController,
                              required: true,
                              hint: '10-digit number',
                              keyboardType: TextInputType.phone,
                              customValidator: _validateMobile,
                            ),
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: _buildTextField(
                              label: 'Company Address',
                              controller: _companyAddressController,
                              required: true,
                              hint: 'Full company address',
                              // maxLines: 2,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

              const SizedBox(height: 24),

              // Submit Button
              Align(
                alignment: Alignment.bottomRight,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PaymentDetailsPage(),
                      ),
                    );
                    // Add next navigation action here
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC107), // yellow
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    "NEXT",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    //     const SizedBox(height: 16),
  }
}
