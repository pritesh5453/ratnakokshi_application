import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ratnakokshi_application/services/pin_code.dart';
import 'package:ratnakokshi_application/services/diksharthi_service.dart';

class AddDiksharthiForm extends StatefulWidget {
  const AddDiksharthiForm({super.key, this.initialData});

  final Map<String, dynamic>? initialData;

  @override
  State<AddDiksharthiForm> createState() => _AddDiksharthiFormState();
}

class _AddDiksharthiFormState extends State<AddDiksharthiForm> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController samudaayController = TextEditingController();
  final TextEditingController guruNameController = TextEditingController();
  final TextEditingController acharyaController = TextEditingController();
  final TextEditingController gachadhipatiController = TextEditingController();
  final TextEditingController summaryController = TextEditingController();

  final TextEditingController familyFirstNameController =
      TextEditingController();
  final TextEditingController familyLastNameController =
      TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController alternateMobileController =
      TextEditingController();

  final TextEditingController permanentAddressController =
      TextEditingController();
  final TextEditingController currentAddressController =
      TextEditingController();
  final TextEditingController pinCodeController = TextEditingController();
  final TextEditingController villageController = TextEditingController();
  final TextEditingController talukaController = TextEditingController();
  final TextEditingController districtController = TextEditingController();
  final TextEditingController stateController = TextEditingController();

  // Samadhi controllers
  final TextEditingController samadhiDateController = TextEditingController();
  final TextEditingController samadhiPlaceController = TextEditingController();

  // Vihar Location controller (shown when isAlive == 'Yes')
  final TextEditingController viharLocationController = TextEditingController();

  // Dropdown/Radio values
  String? gender;
  String? selectedPad;
  String? isAlive;
  String? rbfCriteria;
  String? relationToMs;
  String? rbfAssistanceRequired;
  String? maritalStatus;

  List<String> selectedAssistance = [];

  String? photoPath;
  String? documentPath;

  bool sameAsPermanent = false;
  DateTime? _dob;

  final List<String> _padOptions = ['Acharya', 'Upadyay'];
  final List<String> _yesNoOptions = ['Yes', 'No'];
  final List<String> _allRelationOptions = [
    'Father',
    'Mother',
    'Brother',
    'Sister',
    'Spouse',
    'Son',
    'Daughter',
    'Other',
    'Husband',
    'Wife',
  ];
  final List<String> _assistanceOptions = [
    'Medical',
    'Education',
    'Job',
    'Food',
    'Rent',
    'Housing',
    'Vaiyavacch',
    'LivelihoodExpenses',
    'Business',
  ];

  List<String> get _filteredRelationOptions {
    if (gender == 'Sadhu')
      return _allRelationOptions.where((opt) => opt != 'Wife').toList();
    if (gender == 'Sadhvi')
      return _allRelationOptions.where((opt) => opt != 'Husband').toList();
    return _allRelationOptions;
  }

  @override
  void initState() {
    super.initState();
    _populateInitialData();
    pinCodeController.addListener(() {
      if (pinCodeController.text.length == 6)
        fetchPincodeDetails(pinCodeController.text);
    });
  }

  void _populateInitialData() {
    final data = widget.initialData;
    if (data == null) return;

    nameController.text = (data['name'] ?? '').toString();
    dobController.text = (data['dob'] ?? '').toString();
    ageController.text = (data['age'] ?? '').toString();
    samudaayController.text = (data['samudaay'] ?? '').toString();
    guruNameController.text = (data['guruName'] ?? '').toString();
    acharyaController.text = (data['acharyaJi'] ?? '').toString();
    gachadhipatiController.text = (data['gachadhipati'] ?? '').toString();
    summaryController.text = (data['summary'] ?? '').toString();
    familyFirstNameController.text = (data['familyFirstName'] ?? '').toString();
    familyLastNameController.text = (data['familyLastName'] ?? '').toString();
    mobileController.text = (data['mobile'] ?? '').toString();
    alternateMobileController.text = (data['alternateMobile'] ?? '').toString();
    permanentAddressController.text = (data['permanentAddress'] ?? '')
        .toString();
    currentAddressController.text = (data['currentAddress'] ?? '').toString();
    pinCodeController.text = (data['pinCode'] ?? '').toString();
    villageController.text = (data['village'] ?? '').toString();
    talukaController.text = (data['taluka'] ?? '').toString();
    districtController.text = (data['district'] ?? '').toString();
    stateController.text = (data['state'] ?? '').toString();

    samadhiDateController.text = (data['samadhiDate'] ?? '').toString();
    samadhiPlaceController.text = (data['samadhiPlace'] ?? '').toString();
    viharLocationController.text = (data['viharLocation'] ?? '').toString();

    gender = data['gender']?.toString();
    selectedPad = data['pad']?.toString();
    isAlive = data['isAlive']?.toString();
    rbfCriteria = data['rbfCriteria']?.toString();
    relationToMs = data['relationToMs']?.toString();
    rbfAssistanceRequired = data['rbfAssistanceRequired']?.toString();
    maritalStatus = data['maritalStatus']?.toString();
    photoPath = data['photoPath']?.toString();
    documentPath = data['documentPath']?.toString();
    selectedAssistance = List<String>.from(data['selectedAssistance'] ?? []);
    sameAsPermanent =
        permanentAddressController.text.isNotEmpty &&
        permanentAddressController.text == currentAddressController.text;

    final dobText = dobController.text.trim();
    if (dobText.isNotEmpty) {
      try {
        _dob = DateFormat('dd-MM-yyyy').parseStrict(dobText);
      } catch (_) {}
    }
  }

  Future<void> fetchPincodeDetails(String pincode) async {
    final data = await PincodeService.getPincodeDetails(pincode);
    if (data != null) {
      setState(() {
        districtController.text = data['district']!;
        stateController.text = data['state']!;
        villageController.text = data['village']!;
        talukaController.text = data['taluka']!;
      });
    } else {
      _showError('Invalid Pincode');
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    dobController.dispose();
    ageController.dispose();
    samudaayController.dispose();
    guruNameController.dispose();
    acharyaController.dispose();
    gachadhipatiController.dispose();
    summaryController.dispose();
    familyFirstNameController.dispose();
    familyLastNameController.dispose();
    mobileController.dispose();
    alternateMobileController.dispose();
    permanentAddressController.dispose();
    currentAddressController.dispose();
    pinCodeController.dispose();
    villageController.dispose();
    talukaController.dispose();
    districtController.dispose();
    stateController.dispose();
    samadhiDateController.dispose();
    samadhiPlaceController.dispose();
    viharLocationController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Colors.red,
            onPrimary: Colors.white,
            onSurface: Colors.black,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _dob = picked;
        dobController.text = DateFormat('dd-MM-yyyy').format(picked);
        int age = DateTime.now().year - picked.year;
        if (DateTime.now().month < picked.month ||
            (DateTime.now().month == picked.month &&
                DateTime.now().day < picked.day))
          age--;
        ageController.text = age.toString();
      });
    }
  }

  Future<void> _selectSamadhiDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Colors.red,
            onPrimary: Colors.white,
            onSurface: Colors.black,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        samadhiDateController.text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  Future<void> _pickPhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (image != null) setState(() => photoPath = image.path);
  }

  Future<void> _pickPhotoFromCamera() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );
    if (image != null) setState(() => photoPath = image.path);
  }

  void _showPhotoPickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.red),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickPhoto();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.red),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickPhotoFromCamera();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDocument() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.any,
      );
      if (result != null && result.files.single.path != null) {
        setState(() => documentPath = result.files.single.path);
      }
    } catch (e) {
      debugPrint('Error picking document: $e');
    }
  }

  void _copyAddress(bool value) {
    setState(() {
      sameAsPermanent = value;
      if (value)
        currentAddressController.text = permanentAddressController.text;
      else
        currentAddressController.clear();
    });
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) return '$fieldName ';
    return null;
  }

  String? _validateMobile(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) return '$fieldName ';
    if (!RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) return '$fieldName 10 ';
    return null;
  }

  bool _isLoading = false;

  void _saveForm() async {
    if (_formKey.currentState!.validate()) {
      if (gender == null) {
        _showError('Gender ');
        return;
      }
      if (selectedPad == null) {
        _showError('Pad ');
        return;
      }
      if (isAlive == null) {
        _showError('MS ');
        return;
      }
      if (rbfCriteria == null) {
        _showError('RBF Criteria ');
        return;
      }
      if (relationToMs == null) {
        _showError('Relation to MS ');
        return;
      }
      if (relationToMs == 'Sister' && maritalStatus == null) {
        _showError('Marital Status ');
        return;
      }

      if (rbfCriteria == 'Yes') {
        if (rbfAssistanceRequired == null) {
          _showError('RBF Assistance Required ');
          return;
        }
        if (rbfAssistanceRequired == 'Yes' && selectedAssistance.isEmpty) {
          _showError(' Assistance प्');
          return;
        }
      } else {
        rbfAssistanceRequired = null;
        selectedAssistance.clear();
      }

      setState(() {
        _isLoading = true;
      });

      final formData = {
        'user_id': '6',
        'sadhvi_sadhvi_name': nameController.text.trim(),
        'dob': dobController.text.trim(),
        'age': ageController.text.trim(),
        'gender': gender,
        'pad': selectedPad,
        'samudaay': samudaayController.text.trim(),
        'guru_name': guruNameController.text.trim(),
        'acharya': acharyaController.text.trim(),
        'gadipati': gachadhipatiController.text.trim(),
        'is_alive': isAlive,
        'rbf_criteria': rbfCriteria,
        'relation': relationToMs,
        'relation_name': '',
        'is_married': maritalStatus,
        'family_member_firstName': familyFirstNameController.text.trim(),
        'family_member_lastName': familyLastNameController.text.trim(),
        'mobile_no': mobileController.text.trim(),
        'alt_mobile_no': alternateMobileController.text.trim(),
        'permanent_address': permanentAddressController.text.trim(),
        'current_address': currentAddressController.text.trim(),
        'village': villageController.text.trim(),
        'taluka': talukaController.text.trim(),
        'district': districtController.text.trim(),
        'state': stateController.text.trim(),
        'pin_code': pinCodeController.text.trim(),
        'assistance': rbfAssistanceRequired == 'Yes'
            ? selectedAssistance.join(',')
            : '',
        'assistance_received': '',
        'summary': summaryController.text.trim(),
        'samadhi_date': samadhiDateController.text.trim(),
        'samadhi_place': samadhiPlaceController.text.trim(),
        'vihar_location': viharLocationController.text.trim(),
      };

      try {
        final success = await DiksharthiService.createDiksharthi(formData);

        if (success) {
          _showSuccess('M.S. successfully saved!');
          Navigator.pop(context, formData);
        } else {
          _showError('Failed to save M.S. Please try again.');
        }
      } catch (e) {
        _showError('An error occurred while saving. Please try again.');
        print('Save Error: $e');
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  // ---------- UI widgets ----------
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
    bool readOnly = false,
    VoidCallback? onTap,
    Widget? suffixIcon,
    int? maxLines = 1,
    int? maxLength,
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
          readOnly: readOnly,
          onTap: onTap,
          maxLines: maxLines,
          maxLength: maxLength,
          inputFormatters: keyboardType == TextInputType.phone
              ? [FilteringTextInputFormatter.digitsOnly]
              : null,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: suffixIcon,
            counterText: maxLength != null ? null : '',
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
              (required ? (v) => _validateRequired(v, label) : null),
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
    // Ensure the value is in the items list, otherwise use null
    final validValue = value != null && items.contains(value) ? value : null;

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
          value: validValue,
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
          validator: required ? (v) => v == null ? '$label ' : null : null,
        ),
      ],
    );
  }

  Widget _buildRadioGroup({
    required String label,
    required List<String> options,
    required String? groupValue,
    required void Function(String?) onChanged,
    bool required = false,
    String? showFieldFor,
    Widget? conditionalField,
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
        Wrap(
          spacing: 24,
          children: options
              .map(
                (option) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Radio<String>(
                      value: option,
                      groupValue: groupValue,
                      onChanged: onChanged,
                      activeColor: Colors.red,
                    ),
                    Text(option),
                  ],
                ),
              )
              .toList(),
        ),
        if (showFieldFor != null &&
            conditionalField != null &&
            groupValue == showFieldFor)
          Column(children: [const SizedBox(height: 16), conditionalField]),
      ],
    );
  }

  Widget _buildFilePickerButton(
    String label,
    String? filePath,
    VoidCallback onTap, {
    bool isPhoto = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onTap,
          icon: const Icon(Icons.upload_file, color: Colors.red),
          label: Text(
            filePath != null
                ? (isPhoto ? 'Photo Selected' : 'Document Selected')
                : (isPhoto ? 'Upload Photo' : 'Upload Document'),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            side: const BorderSide(color: Colors.red),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        if (filePath != null && isPhoto) ...[
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            padding: const EdgeInsets.all(8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(filePath),
                height: 100,
                width: 100,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
        if (filePath != null && !isPhoto)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              filePath.split('/').last,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialData == null ? 'Add M.S.' : 'Edit M.S.',
          style: const TextStyle(fontWeight: FontWeight.bold),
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
              // 1. Basic Information
              _buildSectionCard(
                'Basic Information',
                LayoutBuilder(
                  builder: (context, constraints) => Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: _buildTextField(
                          label: 'Name of P. Pujya Sadhu/Sadhvi Ji',
                          controller: nameController,
                          required: true,
                          hint: 'Enter full name',
                        ),
                      ),
                      SizedBox(
                        width: constraints.maxWidth > 600
                            ? 250
                            : double.infinity,
                        child: _buildTextField(
                          label: 'Date of Birth',
                          controller: dobController,
                          required: true,
                          hint: 'dd-mm-yyyy',
                          readOnly: true,
                          onTap: _selectDate,
                          suffixIcon: const Icon(
                            Icons.calendar_today,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: constraints.maxWidth > 600
                            ? 150
                            : double.infinity,
                        child: _buildTextField(
                          label: 'Age',
                          controller: ageController,
                          required: true,
                          readOnly: true,
                        ),
                      ),
                      SizedBox(
                        width: constraints.maxWidth > 600
                            ? 250
                            : double.infinity,
                        child: _buildRadioGroup(
                          label: 'Gender',
                          options: ['Sadhu', 'Sadhvi'],
                          groupValue: gender,
                          onChanged: (v) => setState(() => gender = v),
                          required: true,
                        ),
                      ),
                      SizedBox(
                        width: constraints.maxWidth > 600
                            ? 200
                            : double.infinity,
                        child: _buildDropdownField(
                          label: 'Pad',
                          items: _padOptions,
                          value: selectedPad,
                          onChanged: (v) => setState(() => selectedPad = v),
                          required: true,
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: _buildTextField(
                          label: 'Samudaay',
                          controller: samudaayController,
                          required: true,
                          hint: 'Enter Samudaay',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // 2. Guru & Acharya
              _buildSectionCard(
                'Guru & Acharya Details',
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: _buildTextField(
                        label: 'Name of respected Guru / Guruni',
                        controller: guruNameController,
                        required: true,
                        hint: 'Enter Guru name',
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: _buildTextField(
                        label: 'Under which Acharya ji',
                        controller: acharyaController,
                        required: true,
                        hint: 'Enter Acharya name',
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: _buildTextField(
                        label: 'Name of Gachadhipati',
                        controller: gachadhipatiController,
                        required: true,
                        hint: 'Enter Gachadhipati name',
                      ),
                    ),
                  ],
                ),
              ),
              // 3. Status & RBF Criteria
              _buildSectionCard(
                'Status & RBF Criteria',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        SizedBox(
                          width: 200,
                          child: _buildDropdownField(
                            label: 'Is MS currently alive?',
                            items: _yesNoOptions,
                            value: isAlive,
                            onChanged: (v) => setState(() => isAlive = v),
                            required: true,
                          ),
                        ),
                        if (isAlive == 'No') ...[
                          const SizedBox(height: 16),
                          _buildTextField(
                            label: 'Samadhi Date (Optional)',
                            controller: samadhiDateController,
                            hint: 'dd-mm-yyyy',
                            readOnly: true,
                            onTap: _selectSamadhiDate,
                            suffixIcon: const Icon(
                              Icons.calendar_today,
                              color: Colors.grey,
                            ),
                          ),
                          _buildTextField(
                            label: 'Samadhi Place (Optional)',
                            controller: samadhiPlaceController,
                            hint: 'Enter place of Samadhi',
                          ),
                        ],
                        if (isAlive == 'Yes') ...[
                          const SizedBox(height: 16),
                          _buildTextField(
                            label: 'Vihar Location *',
                            controller: viharLocationController,
                            required: true,
                            hint: 'Enter current Vihar location',
                          ),
                        ],
                        _buildFilePickerButton(
                          'Photo of P. Pujya Sadhu/Sadhvi Ji',
                          photoPath,
                          _showPhotoPickerOptions,
                          isPhoto: true,
                        ),
                        SizedBox(
                          width: 200,
                          child: _buildRadioGroup(
                            label: 'RBF Criteria',
                            options: _yesNoOptions,
                            groupValue: rbfCriteria,
                            onChanged: (v) {
                              setState(() {
                                rbfCriteria = v;
                                if (v != 'Yes') {
                                  rbfAssistanceRequired = null;
                                  selectedAssistance.clear();
                                }
                              });
                            },
                            required: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 4. If RBF Criteria == Yes → Show Family, Address, Assistance (with photo+doc)
              if (rbfCriteria == 'Yes') ...[
                _buildSectionCard(
                  'Family & Contact Details',
                  LayoutBuilder(
                    builder: (context, constraints) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: constraints.maxWidth > 600
                              ? 200
                              : double.infinity,
                          child: _buildDropdownField(
                            label: 'Relation to MS',
                            items: _filteredRelationOptions,
                            value: relationToMs,
                            onChanged: (v) => setState(() {
                              relationToMs = v;
                              if (v != 'Sister') maritalStatus = null;
                            }),
                            required: true,
                          ),
                        ),
                        if (relationToMs == 'Sister') ...[
                          const SizedBox(height: 16),
                          _buildRadioGroup(
                            label: 'Married status',
                            options: _yesNoOptions,
                            groupValue: maritalStatus,
                            onChanged: (v) => setState(() => maritalStatus = v),
                            required: true,
                          ),
                        ],
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: constraints.maxWidth > 600
                                  ? double.infinity
                                  : double.infinity,
                              child: _buildTextField(
                                label: 'Family Member First Name',
                                controller: familyFirstNameController,
                                required: true,
                                hint: 'First name',
                              ),
                            ),
                            SizedBox(
                              width: constraints.maxWidth > 600
                                  ? double.infinity
                                  : double.infinity,
                              child: _buildTextField(
                                label: 'Family Member Last Name',
                                controller: familyLastNameController,
                                required: true,
                                hint: 'Last name',
                              ),
                            ),
                            SizedBox(
                              width: constraints.maxWidth > 600
                                  ? 250
                                  : double.infinity,
                              child: _buildTextField(
                                label: 'Mobile Number',
                                controller: mobileController,
                                required: true,
                                hint: '10-digit mobile',
                                keyboardType: TextInputType.phone,
                                maxLength: 10,
                                customValidator: (v) =>
                                    _validateMobile(v, 'Mobile Number'),
                              ),
                            ),
                            SizedBox(
                              width: constraints.maxWidth > 600
                                  ? 250
                                  : double.infinity,
                              child: _buildTextField(
                                label: 'Alternate Mobile Number',
                                controller: alternateMobileController,
                                hint: 'Optional',
                                keyboardType: TextInputType.phone,
                                maxLength: 10,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                _buildSectionCard(
                  'Address Details',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextField(
                        label: 'Permanent Address',
                        controller: permanentAddressController,
                        required: true,
                        hint: 'Full permanent address',
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Checkbox(
                            value: sameAsPermanent,
                            onChanged: (v) => _copyAddress(v ?? false),
                            activeColor: Colors.red,
                          ),
                          const Text('Same as Permanent Address'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Current Address',
                        controller: currentAddressController,
                        required: true,
                        hint: 'Full current address',
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          SizedBox(
                            width: 150,
                            child: _buildTextField(
                              label: 'Pin Code',
                              controller: pinCodeController,
                              required: true,
                              keyboardType: TextInputType.number,
                              customValidator: (v) {
                                if (v == null || v.isEmpty) return 'Pin Code ';
                                if (v.length != 6) return '6 Digit Pin Code ';
                                return null;
                              },
                            ),
                          ),
                          SizedBox(
                            width: 200,
                            child: _buildTextField(
                              label: 'Village / Post Office',
                              controller: villageController,
                              required: true,
                            ),
                          ),
                          SizedBox(
                            width: 200,
                            child: _buildTextField(
                              label: 'Taluka',
                              controller: talukaController,
                              required: true,
                            ),
                          ),
                          SizedBox(
                            width: 200,
                            child: _buildTextField(
                              label: 'District / City',
                              controller: districtController,
                              required: true,
                            ),
                          ),
                          SizedBox(
                            width: 200,
                            child: _buildTextField(
                              label: 'State',
                              controller: stateController,
                              required: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _buildSectionCard(
                  'Assistance & Documents',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRadioGroup(
                        label: 'RBF Assistance Required ?',
                        options: _yesNoOptions,
                        groupValue: rbfAssistanceRequired,
                        onChanged: (v) {
                          setState(() {
                            rbfAssistanceRequired = v;
                            if (v != 'Yes') selectedAssistance.clear();
                          });
                        },
                        required: true,
                        showFieldFor: 'Yes',
                        conditionalField: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Select Assistance Types',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(width: 4),
                                const Text(
                                  ' *',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 16,
                              runSpacing: 8,
                              children: _assistanceOptions
                                  .map(
                                    (option) => CheckboxListTile(
                                      title: Text(option),
                                      value: selectedAssistance.contains(
                                        option,
                                      ),
                                      onChanged: (checked) {
                                        setState(() {
                                          if (checked == true)
                                            selectedAssistance.add(option);
                                          else
                                            selectedAssistance.remove(option);
                                        });
                                      },
                                      controlAffinity:
                                          ListTileControlAffinity.leading,
                                      dense: true,
                                      activeColor: Colors.red,
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (rbfAssistanceRequired == 'Yes')
                        _buildFilePickerButton(
                          'Upload Documents',
                          documentPath,
                          _pickDocument,
                        ),
                    ],
                  ),
                ),
              ],

              // 6. Summary (always shown)
              _buildSectionCard(
                'Summary',
                _buildTextField(
                  label: 'Summary',
                  controller: summaryController,
                  hint: 'Additional notes (optional)',
                  maxLines: 4,
                ),
              ),

              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              widget.initialData == null ? 'Save' : 'Update',
                              style: const TextStyle(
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
