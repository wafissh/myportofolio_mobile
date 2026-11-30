import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/utils/date_format.dart';
import 'package:myportofolio_mobile/utils/validators.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _startedController = TextEditingController();
  final _endedController = TextEditingController();

  DateTime? _startedAt;
  DateTime? _endedAt;
  bool _isOngoing = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _startedController.dispose();
    _endedController.dispose();
    super.dispose();
  }

  DateTime _asUtc(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  Future<void> _pickStartedAt() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startedAt ?? DateTime(now.year - 4),
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year + 10),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _startedAt = _asUtc(picked);
      _startedController.text = formatDate(picked);
      if (_endedAt != null && _endedAt!.isBefore(_startedAt!)) {
        _endedAt = null;
        _endedController.clear();
      }
    });
  }

  Future<void> _pickEndedAt() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _endedAt ?? _startedAt ?? now,
      firstDate: _startedAt ?? DateTime(1950),
      lastDate: DateTime(now.year + 10),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _endedAt = _asUtc(picked);
      _endedController.text = formatDate(picked);
    });
  }

  Future<void> _showSuccessDialog(Education education) async {
    final goToList = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Pendidikan berhasil ditambahkan!'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Judul: ${education.title}'),
                Text('Lokasi: ${education.educationLoc}'),
                Text(
                  'Periode: ${formatDateRange(education.startedAt, education.endedAt)}',
                ),
                Text(
                  'Status: ${education.isOngoing ? 'Masih berlangsung' : 'Selesai'}',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Tutup'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Lihat Daftar'),
            ),
          ],
        );
      },
    );
    if (!mounted || goToList != true) {
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const EducationListScreen()),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final loggedIn = await ensureLoggedIn(context);
    if (!mounted || !loggedIn) {
      return;
    }

    final authState = context.read<AuthState>();
    final token = authState.token;
    if (token == null) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final education = Education(
        title: _titleController.text.trim(),
        startedAt: _startedAt!,
        endedAt: _isOngoing ? null : _endedAt,
        educationLoc: _locationController.text.trim(),
      );
      final created = await context.read<ApiClient>().createEducation(
        education,
        token: token,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
      });
      await _showSuccessDialog(created);
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      if (error.statusCode == 401) {
        await authState.logout();
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi berakhir. Silakan login kembali.'),
          ),
        );
        setState(() {
          _isSubmitting = false;
        });
        await ensureLoggedIn(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menambahkan pendidikan (${error.statusCode}).',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(5.0));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Education Form'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText:
                        "Contoh: S1 Sistem Informasi Universitas Indonesia",
                    labelText: "Title",
                    border: border,
                  ),
                  validator: (String? value) => validateRequired(
                    value,
                    label: "Judul pendidikan",
                    minLength: 3,
                    maxLength: 255,
                  ),
                ),
                const SizedBox(height: 16.0),
                TextFormField(
                  controller: _locationController,
                  decoration: InputDecoration(
                    hintText: "Contoh: Depok, Jawa Barat",
                    labelText: "Education Location",
                    border: border,
                  ),
                  validator: (String? value) => validateRequired(
                    value,
                    label: "Lokasi pendidikan",
                    minLength: 3,
                    maxLength: 255,
                  ),
                ),
                const SizedBox(height: 16.0),
                TextFormField(
                  controller: _startedController,
                  readOnly: true,
                  decoration: InputDecoration(
                    hintText: "Pilih tanggal mulai",
                    labelText: "Tanggal Mulai",
                    border: border,
                    suffixIcon: const Icon(Icons.calendar_today_outlined),
                  ),
                  onTap: _pickStartedAt,
                  validator: (String? value) {
                    if (_startedAt == null) {
                      return "Tanggal mulai wajib diisi!";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16.0),
                TextFormField(
                  controller: _endedController,
                  readOnly: true,
                  enabled: !_isOngoing,
                  decoration: InputDecoration(
                    hintText: _isOngoing
                        ? "Masih berlangsung"
                        : "Pilih tanggal selesai",
                    labelText: "Tanggal Selesai",
                    border: border,
                    suffixIcon: const Icon(Icons.calendar_today_outlined),
                  ),
                  onTap: _pickEndedAt,
                  validator: (String? value) {
                    if (_isOngoing) {
                      return null;
                    }
                    if (_endedAt == null) {
                      return "Tanggal selesai wajib diisi!";
                    }
                    if (_startedAt != null && _endedAt!.isBefore(_startedAt!)) {
                      return "Tanggal selesai tidak boleh sebelum tanggal mulai!";
                    }
                    return null;
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Masih berlangsung'),
                  subtitle: const Text(
                    'Aktifkan jika pendidikan ini belum selesai.',
                  ),
                  value: _isOngoing,
                  onChanged: (value) {
                    setState(() {
                      _isOngoing = value;
                      if (value) {
                        _endedAt = null;
                        _endedController.clear();
                      }
                    });
                  },
                ),
                const SizedBox(height: 16.0),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14.0),
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text("Save"),
                  ),
                ),
                const SizedBox(height: 16.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
