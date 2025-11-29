import 'package:flutter/material.dart';

class MahasiswaFormPage extends StatefulWidget {
  const MahasiswaFormPage({super.key});

  @override
  State<MahasiswaFormPage> createState() => _MahasiswaFormPageState();
}

class _MahasiswaFormPageState extends State<MahasiswaFormPage> {
  final _formKeyStep1 = GlobalKey<FormState>();
  final _formKeyStep2 = GlobalKey<FormState>();

  // --- CONTROLLERS ---
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  // --- FOCUS NODES (Untuk navigasi keyboard "Next") ---
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();

  // --- STATE VARIABLES ---
  int _currentStep = 0;
  String? _selectedJurusan;
  double _semester = 1.0;
  bool _isAgreed = false;

  final Map<String, bool> _hobbies = {
    'Membaca': false,
    'Olahraga': false,
    'Coding': false,
    'Musik': false,
  };

  final List<String> _jurusanList = [
    'Statistika', 'Sistem Informasi', 'Fisika', 'Kedokteran'
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  // --- LOGIKA VALIDASI MANUAL ---
  bool _validateNonTextInputs() {
    bool hasHobby = _hobbies.containsValue(true);
    if (!hasHobby) {
      _showErrorSnack('Pilih minimal satu hobi!');
      return false;
    }
    return true;
  }

  void _showErrorSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          const Icon(Icons.error_outline, color: Colors.white),
          const SizedBox(width: 8),
          Text(message),
        ]),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // --- DIALOG HASIL DATA ---
  void _showResultDialog() {
    List<String> selectedHobbies = _hobbies.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.assignment_ind, color: Colors.indigo),
              SizedBox(width: 10),
              Text('Konfirmasi Data'),
            ],
          ),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                _buildResultRow('Nama', _nameController.text),
                _buildResultRow('Email', _emailController.text),
                _buildResultRow('No HP', _phoneController.text),
                const Divider(),
                _buildResultRow('Jurusan', _selectedJurusan ?? '-'),
                _buildResultRow('Semester', _semester.round().toString()),
                _buildResultRow('Hobi', selectedHobbies.isEmpty ? '-' : selectedHobbies.join(', ')),
                const Divider(),
                _buildResultRow('Status', 'Siap Dikirim', isBold: true),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
              child: const Text('Kirim Sekarang'),
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Data berhasil dikirim ke server!'),
                      backgroundColor: Colors.green
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildResultRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text('$label:', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
          Expanded(child: Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: isBold ? Colors.green : Colors.black87))),
        ],
      ),
    );
  }

  // --- UI UTAMA ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrasi Mahasiswa', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
      ),
      body: Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(primary: Colors.indigo),
        ),
        child: Stepper(
          type: StepperType.vertical,
          currentStep: _currentStep,
          elevation: 0,

          controlsBuilder: (context, details) {
            return Padding(
              padding: const EdgeInsets.only(top: 20.0),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: details.onStepContinue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(_currentStep == 2 ? 'KIRIM DATA' : 'LANJUT'),
                    ),
                  ),
                  if (_currentStep > 0) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: details.onStepCancel,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          side: const BorderSide(color: Colors.indigo),
                        ),
                        child: const Text('KEMBALI'),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },

          onStepContinue: () {
            bool isValid = false;
            // Validasi per Step
            if (_currentStep == 0) {
              isValid = _formKeyStep1.currentState!.validate();
            } else if (_currentStep == 1) {
              if (_formKeyStep2.currentState!.validate()) {
                isValid = _validateNonTextInputs();
              }
            } else if (_currentStep == 2) {
              if (!_isAgreed) {
                _showErrorSnack('Anda harus menyetujui persyaratan!');
                isValid = false;
              } else {
                isValid = true;
              }
            }

            if (isValid) {
              if (_currentStep < 2) {
                setState(() => _currentStep += 1);
              } else {
                _showResultDialog();
              }
            }
          },

          onStepCancel: () {
            if (_currentStep > 0) setState(() => _currentStep -= 1);
          },

          steps: [
            // STEP 1: Identitas
            Step(
              title: const Text('Identitas Diri', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Lengkapi data pribadi anda'),
              isActive: _currentStep >= 0,
              state: _currentStep > 0 ? StepState.complete : StepState.indexed,
              content: Form(
                key: _formKeyStep1,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameController,
                      focusNode: _nameFocus,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap',
                        prefixIcon: Icon(Icons.person_outline),
                        hintText: 'Nama Lengkap Anda',
                      ),
                      onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_emailFocus),
                      validator: (value) => value!.isEmpty ? 'Nama wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      focusNode: _emailFocus,
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                        hintText: 'contoh@email.com',
                      ),
                      onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_phoneFocus),
                      validator: (value) {
                        if (value!.isEmpty) return 'Email wajib diisi';
                        if (!value.contains('@')) return 'Format email tidak valid';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      focusNode: _phoneFocus,
                      textInputAction: TextInputAction.done,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Nomor HP',
                        prefixIcon: Icon(Icons.phone_android),
                        hintText: '08xx-xxxx-xxxx',
                      ),
                      validator: (value) {
                        if (value!.isEmpty) return 'Nomor HP wajib diisi';
                        if (double.tryParse(value) == null) return 'Hanya boleh angka';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),

            // STEP 2: Akademik
            Step(
              title: const Text('Akademik & Minat', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Informasi perkuliahan'),
              isActive: _currentStep >= 1,
              state: _currentStep > 1 ? StepState.complete : StepState.indexed,
              content: Form(
                key: _formKeyStep2,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedJurusan,
                      decoration: const InputDecoration(
                        labelText: 'Jurusan',
                        prefixIcon: Icon(Icons.school_outlined),
                      ),
                      items: _jurusanList.map((j) => DropdownMenuItem(value: j, child: Text(j))).toList(),
                      onChanged: (v) => setState(() => _selectedJurusan = v),
                      validator: (v) => v == null ? 'Pilih Jurusan' : null,
                    ),
                    const SizedBox(height: 24),
                    Text('Semester Saat Ini: ${_semester.round()}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: Colors.indigo,
                        thumbColor: Colors.indigo,
                        overlayColor: Colors.indigo.withOpacity(0.2),
                      ),
                      child: Slider(
                        min: 1, max: 14, divisions: 13,
                        value: _semester,
                        label: _semester.round().toString(),
                        onChanged: (v) => setState(() => _semester = v),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text('Hobi (Pilih Minimal 1)', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        children: _hobbies.keys.map((key) => CheckboxListTile(
                          title: Text(key),
                          value: _hobbies[key],
                          activeColor: Colors.indigo,
                          controlAffinity: ListTileControlAffinity.leading,
                          onChanged: (v) => setState(() => _hobbies[key] = v!),
                        )).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // STEP 3: Konfirmasi
            Step(
              title: const Text('Konfirmasi', style: TextStyle(fontWeight: FontWeight.bold)),
              isActive: _currentStep >= 2,
              content: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.indigo.shade100),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.verified_user_outlined, size: 48, color: Colors.indigo),
                    const SizedBox(height: 12),
                    const Text(
                      'Pastikan semua data yang Anda masukkan sudah benar sebelum mengirim.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.indigo),
                    ),
                    const SizedBox(height: 20),
                    SwitchListTile(
                      title: const Text('Saya menyetujui syarat & ketentuan yang berlaku', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      value: _isAgreed,
                      activeColor: Colors.indigo,
                      onChanged: (v) => setState(() => _isAgreed = v),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}