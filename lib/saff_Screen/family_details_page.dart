import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ratnakokshi_application/saff_Screen/nominee_details_page.dart';

class FamilyDetailsPage extends StatefulWidget {
  const FamilyDetailsPage({super.key});

  @override
  State<FamilyDetailsPage> createState() => _FamilyDetailsPageState();
}

class _FamilyDetailsPageState extends State<FamilyDetailsPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _fatherNameController = TextEditingController();
  final TextEditingController _spouseNameController = TextEditingController();

  // Spouse fields
  DateTime? _spouseDob;
  String? _spouseBloodGroup;

  // Children toggle
  bool _hasChildren = false;

  // List of children
  List<ChildDetails> _children = [];

  final List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-',
  ];
  final List<String> _maritalStatuses = [
    'Unmarried',
    'Married',
    'Divorced',
    'Widowed',
  ];
  final List<String> _relations = ['Son', 'Daughter'];

  @override
  void dispose() {
    _fatherNameController.dispose();
    _spouseNameController.dispose();
    for (var child in _children) {
      child.dispose();
    }
    super.dispose();
  }

  Future<void> _selectDate(
    BuildContext context,
    bool isSpouse, [
    int? childIndex,
  ]) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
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
        if (isSpouse) {
          _spouseDob = picked;
        } else if (childIndex != null) {
          _children[childIndex].dob = picked;
        }
      });
    }
  }

  void _addChild() {
    setState(() {
      _children.add(ChildDetails());
    });
  }

  void _removeChild(int index) {
    setState(() {
      _children[index].dispose();
      _children.removeAt(index);
    });
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Validate children if hasChildren is true
      bool childrenValid = true;
      if (_hasChildren) {
        for (int i = 0; i < _children.length; i++) {
          final child = _children[i];
          if (child.nameController.text.trim().isEmpty) {
            childrenValid = false;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Child ${i + 1}: Name is required'),
                backgroundColor: Colors.red,
              ),
            );
            break;
          }
          if (child.relation == null) {
            childrenValid = false;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Child ${i + 1}: Relation is required'),
                backgroundColor: Colors.red,
              ),
            );
            break;
          }
          if (child.dob == null) {
            childrenValid = false;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Child ${i + 1}: Date of Birth is required'),
                backgroundColor: Colors.red,
              ),
            );
            break;
          }
        }
      }

      if (childrenValid) {
        // Here you would save the data
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Family details saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        print('Father: ${_fatherNameController.text}');
        print('Spouse: ${_spouseNameController.text}');
        print('Children count: ${_children.length}');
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
          validator: required
              ? (value) => _validateRequired(value, label)
              : null,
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

  Widget _buildDateField({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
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
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 20,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    date != null
                        ? DateFormat('dd-MM-yyyy').format(date)
                        : 'Select date',
                    style: TextStyle(
                      color: date != null
                          ? Colors.black87
                          : Colors.grey.shade500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChildCard(int index) {
    final child = _children[index];
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Child ${index + 1}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_children.length > 1)
                  IconButton(
                    icon: const Icon(Icons.remove_circle, color: Colors.red),
                    onPressed: () => _removeChild(index),
                    tooltip: 'Remove Child',
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _buildTextField(
              label: 'Name',
              controller: child.nameController,
              required: true,
            ),
            const SizedBox(height: 12),
            _buildDropdownField(
              label: 'Relation',
              items: _relations,
              value: child.relation,
              onChanged: (val) => setState(() => child.relation = val),
              required: true,
            ),
            const SizedBox(height: 12),
            _buildDateField(
              label: 'Date of Birth',
              date: child.dob,
              onTap: () => _selectDate(context, false, index),
              required: true,
            ),
            const SizedBox(height: 12),
            _buildDropdownField(
              label: 'Blood Group',
              items: _bloodGroups,
              value: child.bloodGroup,
              onChanged: (val) => setState(() => child.bloodGroup = val),
            ),
            const SizedBox(height: 12),
            _buildDropdownField(
              label: 'Marital Status',
              items: _maritalStatuses,
              value: child.maritalStatus,
              onChanged: (val) => setState(() => child.maritalStatus = val),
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
          'Family Details',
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
                'Family Information',
                Column(
                  children: [
                    _buildTextField(
                      label: "Father's Name",
                      controller: _fatherNameController,
                      required: true,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      label: 'Spouse Name',
                      controller: _spouseNameController,
                    ),
                    const SizedBox(height: 16),
                    _buildDateField(
                      label: 'Spouse Date of Birth',
                      date: _spouseDob,
                      onTap: () => _selectDate(context, true),
                    ),
                    const SizedBox(height: 16),
                    _buildDropdownField(
                      label: 'Spouse Blood Group',
                      items: _bloodGroups,
                      value: _spouseBloodGroup,
                      onChanged: (val) =>
                          setState(() => _spouseBloodGroup = val),
                    ),
                    const SizedBox(height: 24),
                    Divider(color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Do you have Children?',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Radio<bool>(
                              value: true,
                              groupValue: _hasChildren,
                              onChanged: (val) => setState(() {
                                _hasChildren = val!;
                                if (!_hasChildren) _children.clear();
                              }),
                              activeColor: Colors.red,
                            ),
                            const Text('Yes'),

                            const SizedBox(width: 20),

                            Radio<bool>(
                              value: false,
                              groupValue: _hasChildren,
                              onChanged: (val) => setState(() {
                                _hasChildren = val!;
                                if (!_hasChildren) _children.clear();
                              }),
                              activeColor: Colors.red,
                            ),
                            const Text('No'),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_hasChildren) ...[
                _buildSectionCard(
                  'Children Details',
                  Column(
                    children: [
                      ...List.generate(
                        _children.length,
                        (i) => _buildChildCard(i),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: _addChild,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Child'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade50,
                          foregroundColor: Colors.red,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              // Next Button - aligned to left
              Align(
                alignment: Alignment.bottomRight,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NomineeDetailsPage(),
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
  }
}

// Model class for each child
class ChildDetails {
  final TextEditingController nameController = TextEditingController();
  String? relation;
  DateTime? dob;
  String? bloodGroup;
  String? maritalStatus;

  void dispose() {
    nameController.dispose();
  }
}
