import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/utils/validators.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';

class ProjectFormPage extends StatefulWidget {
  const ProjectFormPage({super.key});

  @override
  State<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends State<ProjectFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _slugController = TextEditingController();
  final _roleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _thumbnailController = TextEditingController();
  final _projectUrlController = TextEditingController();
  bool _isFeatured = false;
  bool _slugEdited = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _slugController.dispose();
    _roleController.dispose();
    _descriptionController.dispose();
    _thumbnailController.dispose();
    _projectUrlController.dispose();
    super.dispose();
  }

  String _slugify(String value) {
    return value
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }

  void _onTitleChanged(String value) {
    if (!_slugEdited) {
      _slugController.text = _slugify(value);
    }
  }

  Future<void> _showSuccessDialog(Project project) async {
    final goToList = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Proyek berhasil ditambahkan!'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Judul: ${project.title}'),
                Text('Slug: ${project.slug}'),
                if (project.role.isNotEmpty) Text('Role: ${project.role}'),
                Text('Deskripsi: ${project.description}'),
                if (project.projectUrl.isNotEmpty)
                  Text('Tautan: ${project.projectUrl}'),
                if (project.thumbnail.isNotEmpty)
                  Text('Thumbnail: ${project.thumbnail}'),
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
      MaterialPageRoute(builder: (context) => const ProjectListScreen()),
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
      final project = Project(
        title: _titleController.text.trim(),
        slug: _slugController.text.trim(),
        role: _roleController.text.trim(),
        description: _descriptionController.text.trim(),
        thumbnail: _thumbnailController.text.trim(),
        projectUrl: _projectUrlController.text.trim(),
        isFeatured: _isFeatured,
      );
      final created = await context.read<ApiClient>().createProject(
        project,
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
            content: Text('Gagal menambahkan proyek (${error.statusCode}).'),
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
        title: const Text('Add Project Form'),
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
                    hintText: "Nama proyek",
                    labelText: "Title",
                    border: border,
                  ),
                  onChanged: _onTitleChanged,
                  validator: (String? value) => validateRequired(
                    value,
                    label: "Judul proyek",
                    minLength: 3,
                    maxLength: 100,
                  ),
                ),
                const SizedBox(height: 16.0),
                TextFormField(
                  controller: _slugController,
                  decoration: InputDecoration(
                    hintText: "contoh-slug",
                    labelText: "Slug",
                    helperText: "Otomatis dari judul, bisa diubah.",
                    border: border,
                  ),
                  onChanged: (_) {
                    _slugEdited = true;
                  },
                  validator: (String? value) => validateSlug(value),
                ),
                const SizedBox(height: 16.0),
                TextFormField(
                  controller: _roleController,
                  decoration: InputDecoration(
                    hintText: "Contoh: Frontend Developer (opsional)",
                    labelText: "Role",
                    border: border,
                  ),
                  validator: (String? value) {
                    final text = value?.trim() ?? '';
                    if (text.length > 150) {
                      return 'Role maksimal 150 karakter!';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16.0),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: "Deskripsi proyek",
                    labelText: "Description",
                    border: border,
                  ),
                  validator: (String? value) => validateRequired(
                    value,
                    label: "Deskripsi proyek",
                    minLength: 10,
                    maxLength: 500,
                  ),
                ),
                const SizedBox(height: 16.0),
                TextFormField(
                  controller: _thumbnailController,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    hintText: "https://contoh.com/gambar.png (opsional)",
                    labelText: "Thumbnail URL",
                    border: border,
                  ),
                  validator: (String? value) =>
                      validateOptionalUrl(value, label: "Thumbnail"),
                ),
                const SizedBox(height: 16.0),
                TextFormField(
                  controller: _projectUrlController,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    hintText: "https://contoh.com (opsional)",
                    labelText: "Project URL",
                    border: border,
                  ),
                  validator: (String? value) =>
                      validateOptionalUrl(value, label: "Project URL"),
                ),
                const SizedBox(height: 8.0),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Featured'),
                  subtitle: const Text(
                    'Tampilkan proyek ini sebagai unggulan.',
                  ),
                  value: _isFeatured,
                  onChanged: (value) {
                    setState(() {
                      _isFeatured = value;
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
