import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';

import 'package:ratnakokshi_application/saff_Screen/family_details_page.dart';

class AddDonorFormPage extends StatefulWidget {
  const AddDonorFormPage({super.key});

  @override
  State<AddDonorFormPage> createState() => _AddDonorFormPageState();
}

class _AddDonorFormPageState extends State<AddDonorFormPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for text fields
  late Map<String, TextEditingController> _controllers;

  // Dropdown values
  String? _salutation;
  String? _gender;
  String? _bloodGroup;
  String? _motherTongue;
  String? selectedValue;

  // Date picker values
  DateTime? _dob;
  DateTime? _anniversary;

  // Image files for documents
  XFile? _aadharImage;
  XFile? _panImage;

  final List<String> _salutations = ['Mr', 'Mrs', 'Miss', 'Dr', 'Prof'];
  final List<String> _genders = ['Male', 'Female', 'Other'];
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
  final List<String> _motherTongues = [
    'Marathi',
    'Hindi',
    'English',
    'Gujarati',
    'Punjabi',
    'Tamil',
    'Telugu',
    'Kannada',
    'Bengali',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    _controllers = {
      'firstName': TextEditingController(),
      'lastName': TextEditingController(),
      'mobile': TextEditingController(),
      'altMobile': TextEditingController(),
      'email': TextEditingController(),
      'nativePlace': TextEditingController(),
      'aadhaar': TextEditingController(),
      'pan': TextEditingController(),
      'Members and Contributions': TextEditingController(),
      'contactPersonName': TextEditingController(),
      'contactPersonMobile': TextEditingController(),
      'resAddress': TextEditingController(),
      'resCity': TextEditingController(),
      'resPincode': TextEditingController(),
      'resContactCode': TextEditingController(),
      'resContactNumber': TextEditingController(),
      'commAddress1': TextEditingController(),
      'commAddress2': TextEditingController(),
      'companyName': TextEditingController(),
      'companyNumber': TextEditingController(),
      'companyAddress': TextEditingController(),
    };
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isDob) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isDob
          ? (_dob ?? DateTime.now())
          : (_anniversary ?? DateTime.now()),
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
        if (isDob) {
          _dob = picked;
        } else {
          _anniversary = picked;
        }
      });
    }
  }

  // Request storage permission and pick image
  Future<void> _pickImageFromGallery(bool isAadhar) async {
    // Check and request permission
    var status = await Permission.photos.status;
    if (!status.isGranted) {
      // For Android 13+ use photos, for older versions use storage
      if (Platform.isAndroid) {
        status = await Permission.storage.request();
        if (!status.isGranted) {
          status = await Permission.photos.request();
        }
      } else {
        status = await Permission.photos.request();
      }
    }

    if (!status.isGranted) {
      // Show dialog if permission denied
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Permission Required'),
            content: const Text(
              'Please grant storage permission to pick images from gallery.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
      return;
    }

    // Pick image from gallery
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80, // Compress to reduce size
      );
      if (image != null) {
        setState(() {
          if (isAadhar) {
            _aadharImage = image;
          } else {
            _panImage = image;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Helper to show image preview dialog
  void _showImagePreview(XFile image) {
    showDialog(
      context: context,
      builder: (context) =>
          Dialog(child: InteractiveViewer(child: Image.file(File(image.path)))),
    );
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  String? _validateMobile(String? value) {
    if (value == null || value.isEmpty) {
      return 'Mobile number is required';
    }
    if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
      return 'Enter valid 10-digit mobile number';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email ID is required';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Enter valid email address';
    }
    return null;
  }

  String? _validateAadhaar(String? value) {
    if (value == null || value.isEmpty) {
      return 'Aadhaar number is required';
    }
    if (!RegExp(r'^[0-9]{12}$').hasMatch(value)) {
      return 'Enter valid 12-digit Aadhaar number';
    }
    return null;
  }

  String? _validatePAN(String? value) {
    if (value == null || value.isEmpty) {
      return 'PAN number is required';
    }
    if (!RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$').hasMatch(value)) {
      return 'Enter valid PAN number';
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
      // Form is valid, process the data
      // Here you can access _aadharImage and _panImage files
      // For demo, just show snackbar with image info
      String imageStatus = '';
      if (_aadharImage != null) imageStatus += '📄q Aadhar photo selected. ';
      if (_panImage != null) imageStatus += '📄 PAN photo selected. ';
      if (imageStatus.isEmpty) imageStatus = 'No document photos selected.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Donor added successfully!\n$imageStatus'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
      // Here you would typically upload images and save data to backend
      print('Form submitted successfully');
      print('Aadhar image path: ${_aadharImage?.path}');
      print('PAN image path: ${_panImage?.path}');
    }
  }

  // Reusable image picker tile
  Widget _buildImagePickerTile({
    required String title,
    required XFile? imageFile,
    required VoidCallback onPick,
    required VoidCallback onPreview,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Icon(Icons.photo_library, color: Colors.red.shade300),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(
          imageFile != null
              ? '${imageFile.name.length > 30 ? imageFile.name.substring(0, 27) + '...' : imageFile.name}'
              : 'No image selected',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imageFile != null)
              IconButton(
                icon: const Icon(Icons.visibility, color: Colors.blue),
                onPressed: onPreview,
                tooltip: 'Preview',
              ),
            IconButton(
              icon: const Icon(Icons.upload_file, color: Colors.red),
              onPressed: onPick,
              tooltip: 'Pick from gallery',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormField({
    required String label,
    required String controllerKey,
    bool required = false,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    int? maxLines = 1,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? customValidator,
    TextCapitalization textCapitalization = TextCapitalization.none,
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
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ]
                : [],
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _controllers[controllerKey],
          keyboardType: keyboardType,
          maxLines: maxLines,
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400),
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
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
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
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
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
          items: items.map((item) {
            return DropdownMenuItem(value: item, child: Text(item));
          }).toList(),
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
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add New Donor',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: false,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Personal Details Section
              _buildSectionCard(
                'Personal Details',
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 200
                              : double.infinity,
                          child: _buildDropdownField(
                            label: 'Salutation',
                            items: _salutations,
                            value: _salutation,
                            onChanged: (value) =>
                                setState(() => _salutation = value),
                            required: true,
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 250
                              : double.infinity,
                          child: _buildFormField(
                            label: 'First Name',
                            controllerKey: 'firstName',
                            required: true,
                            hint: 'Enter first name',
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 250
                              : double.infinity,
                          child: _buildFormField(
                            label: 'Last Name',
                            controllerKey: 'lastName',
                            required: true,
                            hint: 'Enter last name',
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 200
                              : double.infinity,
                          child: _buildDropdownField(
                            label: 'Gender',
                            items: _genders,
                            value: _gender,
                            onChanged: (value) =>
                                setState(() => _gender = value),
                            required: true,
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 250
                              : double.infinity,
                          child: _buildDateField(
                            label: 'Date of Birth',
                            date: _dob,
                            onTap: () => _selectDate(context, true),
                            required: true,
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 250
                              : double.infinity,
                          child: _buildDateField(
                            label: 'Anniversary',
                            date: _anniversary,
                            onTap: () => _selectDate(context, false),
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 250
                              : double.infinity,
                          child: _buildFormField(
                            label: 'Mobile Number',
                            controllerKey: 'mobile',
                            required: true,
                            hint: 'Enter 10-digit mobile number',
                            keyboardType: TextInputType.phone,
                            customValidator: _validateMobile,
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 250
                              : double.infinity,
                          child: _buildFormField(
                            label: 'Alternative Mobile Number',
                            controllerKey: 'altMobile',
                            hint: 'Enter alternate number',
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 250
                              : double.infinity,
                          child: _buildFormField(
                            label: 'Email ID',
                            controllerKey: 'email',
                            required: true,
                            hint: 'example@domain.com',
                            keyboardType: TextInputType.emailAddress,
                            customValidator: _validateEmail,
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 200
                              : double.infinity,
                          child: _buildDropdownField(
                            label: 'Blood Group',
                            items: _bloodGroups,
                            value: _bloodGroup,
                            onChanged: (value) =>
                                setState(() => _bloodGroup = value),
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 200
                              : double.infinity,
                          child: _buildDropdownField(
                            label: 'Mother Tongue',
                            items: _motherTongues,
                            value: _motherTongue,
                            onChanged: (value) =>
                                setState(() => _motherTongue = value),
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 250
                              : double.infinity,
                          child: _buildFormField(
                            label: 'Native Place',
                            controllerKey: 'nativePlace',
                            required: true,
                            hint: 'Enter native place',
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 250
                              : double.infinity,
                          child: _buildFormField(
                            label: 'Aadhaar Number',
                            controllerKey: 'aadhaar',
                            required: true,
                            hint: '12-digit Aadhaar number',
                            keyboardType: TextInputType.number,
                            customValidator: _validateAadhaar,
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 250
                              : double.infinity,
                          child: _buildFormField(
                            label: 'PAN Number',
                            controllerKey: 'pan',
                            required: true,
                            hint: 'ABCDE1234F',
                            textCapitalization: TextCapitalization.characters,
                            customValidator: _validatePAN,
                          ),
                        ),

                        // String? selectedValue;
                        DropdownButtonFormField<String>(
                          value: selectedValue,
                          decoration: InputDecoration(
                            label: Text('Members and Contributions'),

                            filled: true,
                            fillColor: Colors.grey.shade100, // 👈 same bg
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 18,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                12,
                              ), // 👈 same radius
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.blue),
                            ),
                          ),
                          hint: const Text('Select'),
                          items: const [
                            DropdownMenuItem(
                              value: 'Esteemed Members',
                              child: Text('Esteemed Members'),
                            ),
                            DropdownMenuItem(
                              value: 'Voluntary Contributions',
                              child: Text('Voluntary Contributions'),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              selectedValue = value;
                            });
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),

              // NEW: Document Photos Section (Aadhar & PAN)
              _buildSectionCard(
                'Document Photos',
                Column(
                  children: [
                    _buildImagePickerTile(
                      title: 'Aadhar Card Photo',
                      imageFile: _aadharImage,
                      onPick: () => _pickImageFromGallery(true),
                      onPreview: () {
                        if (_aadharImage != null) {
                          _showImagePreview(_aadharImage!);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildImagePickerTile(
                      title: 'PAN Card Photo',
                      imageFile: _panImage,
                      onPick: () => _pickImageFromGallery(false),
                      onPreview: () {
                        if (_panImage != null) {
                          _showImagePreview(_panImage!);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the upload icon to pick photos from gallery',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),

              // Contact Person Section
              _buildSectionCard(
                'Contact Person Details',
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
                          child: _buildFormField(
                            label: 'Contact Person Name',
                            controllerKey: 'contactPersonName',
                            required: true,
                            hint: 'Full name of contact person',
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 350
                              : double.infinity,
                          child: _buildFormField(
                            label: 'Contact Person Mobile',
                            controllerKey: 'contactPersonMobile',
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
              ),

              // Residential Address Section
              _buildSectionCard(
                'Residential Address',
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 400
                              : double.infinity,
                          child: _buildFormField(
                            label: 'Address',
                            controllerKey: 'resAddress',
                            required: true,
                            hint: 'House number, street, area',
                            maxLines: 2,
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 250
                              : double.infinity,
                          child: _buildFormField(
                            label: 'City',
                            controllerKey: 'resCity',
                            required: true,
                            hint: 'Enter city name',
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 250
                              : double.infinity,
                          child: _buildFormField(
                            label: 'Pincode',
                            controllerKey: 'resPincode',
                            required: true,
                            hint: '6-digit pincode',
                            keyboardType: TextInputType.number,
                            customValidator: _validatePincode,
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 250
                              : double.infinity,
                          child: _buildFormField(
                            label: 'Contact Code',
                            controllerKey: 'resContactCode',
                            required: true,
                            hint: 'Area/STD code',
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 250
                              : double.infinity,
                          child: _buildFormField(
                            label: 'Contact Number',
                            controllerKey: 'resContactNumber',
                            required: true,
                            hint: 'Landline number',
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // Communication Address Section
              _buildSectionCard(
                'Communication Address',
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 500
                              : double.infinity,
                          child: _buildFormField(
                            label: 'Address Line 1',
                            controllerKey: 'commAddress1',
                            required: true,
                            hint: 'House/building number, street',
                            maxLines: 2,
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 500
                              : double.infinity,
                          child: _buildFormField(
                            label: 'Address Line 2',
                            controllerKey: 'commAddress2',
                            hint: 'Landmark, area (optional)',
                            maxLines: 2,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // Company Details Section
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
                          child: _buildFormField(
                            label: 'Company Name',
                            controllerKey: 'companyName',
                            required: true,
                            hint: 'Enter company/organization name',
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 350
                              : double.infinity,
                          child: _buildFormField(
                            label: 'Company Contact Number',
                            controllerKey: 'companyNumber',
                            required: true,
                            hint: 'Company phone number',
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                        SizedBox(
                          width: double.infinity,
                          child: _buildFormField(
                            label: 'Company Address',
                            controllerKey: 'companyAddress',
                            required: true,
                            hint: 'Complete company address',
                            maxLines: 2,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Next Button - aligned to left
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const FamilyDetailsPage(),
                      ),
                    );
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
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
