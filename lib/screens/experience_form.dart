import 'package:material_ui/material_ui.dart';

import '../models/experience.dart';
import '../services/api_client.dart';
import '../services/auth_state.dart';
import '../widgets/auth_guard.dart';

import 'package:provider/provider.dart';

import '../widgets/left_drawer.dart';
import '../theme.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();

  static const Map<String, String> _categories = Experience.categoryLabels;

  String _title = '';
  String _description = '';
  String _category = 'full-time';
  String _thumbnail = '';
  DateTime? _startedAt;
  DateTime? _endedAt;
  bool _isOngoing = false;
  bool _isSubmitting = false;

  String? _validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label tidak boleh kosong!';
    }
    return null;
  }

  String? _validateUrl(String? value, {bool required = true}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return required ? 'URL tidak boleh kosong!' : null;
    }
    final uri = Uri.tryParse(text);
    final valid =
        uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    return valid ? null : 'Masukkan URL yang valid (http:// atau https://)';
  }

  InputDecoration _decoration(
    String label, {
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint ?? label,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _toApiDateTime(DateTime d) => '${_formatDate(d)}T00:00:00Z';

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final firstDate = isStart ? DateTime(1990) : (_startedAt ?? DateTime(1990));
    final lastDate = DateTime(now.year + 5);

    // initialDate harus berada di antara firstDate dan lastDate
    DateTime initial = (isStart ? _startedAt : _endedAt) ?? now;
    if (initial.isBefore(firstDate)) initial = firstDate;
    if (initial.isAfter(lastDate)) initial = lastDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked == null || !mounted) return;

    setState(() {
      if (isStart) {
        _startedAt = picked;
        // kalau end date jadi lebih awal dari start date baru, kosongkan
        if (_endedAt != null && _endedAt!.isBefore(picked)) {
          _endedAt = null;
        }
      } else {
        _endedAt = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final ok = await ensureLoggedIn(context);
    if (!ok || !mounted) return;

    final auth = context.read<AuthState>();
    final token = auth.token;
    if (token == null) return;

    setState(() => _isSubmitting = true);

    final newExperience = Experience(
      title: _title.trim(),
      description: _description.trim(),
      category: _category,
      startedAt: _toApiDateTime(_startedAt!),
      endedAt: (_isOngoing || _endedAt == null)
          ? null
          : _toApiDateTime(_endedAt!),
      thumbnail: _thumbnail.trim(),
    );

    try {
      await context.read<ApiClient>().createExperience(
        newExperience,
        token: token,
      );
      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Pengalaman berhasil ditambahkan!'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Judul: ${newExperience.title}'),
                Text('Deskripsi: ${newExperience.description}'),
                Text('Kategori: ${newExperience.categoryLabel}'),
                Text('Mulai: ${newExperience.startedDate}'),
                Text('Selesai: ${newExperience.endedDate}'),
                if (newExperience.thumbnail.isNotEmpty)
                  Text('URL Thumbnail: ${newExperience.thumbnail}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(dialogContext),
            ),
          ],
        ),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await auth.logout();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sesi habis. Silakan login kembali.')),
        );
        await ensureLoggedIn(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan pengalaman (${e.statusCode})'),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak bisa terhubung ke server.')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(
          child: Text(
            'Add Experience Form',
            style: TextStyle(color: Colors.white),
          ),
        ),
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // === Title ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: _decoration('Title'),
                  onChanged: (value) => _title = value,
                  validator: (value) => _validateRequired(value, 'Title'),
                ),
              ),

              // === Description ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLines: 5,
                  decoration: _decoration('Description'),
                  onChanged: (value) => _description = value,
                  validator: (value) => _validateRequired(value, 'Description'),
                ),
              ),

              // === Category ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: DropdownButtonFormField<String>(
                  decoration: _decoration('Category'),
                  initialValue: _category,
                  items: _categories.entries
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.key,
                          child: Text(c.value),
                        ),
                      )
                      .toList(),
                  onChanged: (String? newValue) {
                    setState(() => _category = newValue!);
                  },
                ),
              ),

              // === Started At ===
              // key berubah saat tanggal berubah -> field dibuat ulang
              // dengan initialValue yang baru (pengganti controller)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  key: ValueKey('started-$_startedAt'),
                  initialValue: _startedAt == null
                      ? ''
                      : _formatDate(_startedAt!),
                  readOnly: true,
                  onTap: () => _pickDate(isStart: true),
                  decoration: _decoration(
                    'Started At',
                    hint: 'Pilih tanggal mulai',
                    suffixIcon: const Icon(Icons.calendar_today_outlined),
                  ),
                  validator: (value) =>
                      _validateRequired(value, 'Tanggal mulai'),
                ),
              ),

              // === Ended At ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  key: ValueKey('ended-$_endedAt-$_isOngoing'),
                  initialValue: _endedAt == null ? '' : _formatDate(_endedAt!),
                  readOnly: true,
                  enabled: !_isOngoing,
                  onTap: () {
                    // End date hanya bisa dipilih kalau start sudah ada
                    if (_startedAt == null) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text('Pick the start date first!'),
                          ),
                        );
                      return;
                    }
                    _pickDate(isStart: false);
                  },
                  decoration: _decoration(
                    'Ended At',
                    hint: 'Pilih tanggal selesai',
                    suffixIcon: const Icon(Icons.calendar_today_outlined),
                  ),
                  validator: (value) {
                    if (_isOngoing) return null;
                    if (value == null || value.isEmpty) {
                      return "Tanggal selesai tidak boleh kosong (atau centang 'Currently ongoing')";
                    }
                    return null;
                  },
                ),
              ),

              // === Currently ongoing ===
              CheckboxListTile(
                value: _isOngoing,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text('Currently ongoing'),
                onChanged: (bool? value) {
                  setState(() {
                    _isOngoing = value ?? false;
                    if (_isOngoing) _endedAt = null;
                  });
                },
              ),

              // === Thumbnail URL (Optional) ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  keyboardType: TextInputType.url,
                  decoration: _decoration(
                    'Thumbnail URL (Optional)',
                    hint: 'https://contoh.com/gambar.png',
                  ),
                  onChanged: (value) => _thumbnail = value,
                  validator: (value) => _validateUrl(value, required: false),
                ),
              ),

              // === Tombol Simpan ===
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(AppColors.muted),
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            'Save',
                            style: TextStyle(color: Colors.white),
                          ),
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
