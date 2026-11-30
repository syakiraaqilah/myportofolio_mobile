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
      return '$label must not be empty.';
    }
    return null;
  }

  String? _validateUrl(String? value, {bool required = true}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return required ? 'URL must not be empty.' : null;
    }
    final uri = Uri.tryParse(text);
    final valid =
        uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    return valid ? null : 'Enter a valid URL (http:// or https://).';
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

    // Keep initialDate between firstDate and lastDate.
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
        // Clear the end date if it is earlier than the updated start date.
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
          title: const Text('Experience added successfully!'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Title: ${newExperience.title}'),
                Text('Description: ${newExperience.description}'),
                Text('Category: ${newExperience.categoryLabel}'),
                Text('Started At: ${newExperience.startedDate}'),
                Text('Ended At: ${newExperience.endedDate}'),
                if (newExperience.thumbnail.isNotEmpty)
                  Text('Thumbnail URL: ${newExperience.thumbnail}'),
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
          const SnackBar(content: Text('Session expired. Please log in again.')),
        );
        await ensureLoggedIn(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save experience (${e.statusCode}).'),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to connect to the server.')),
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
              // Recreate the field with the updated initialValue when its date changes.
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
                    hint: 'Select a start date',
                    suffixIcon: const Icon(Icons.calendar_today_outlined),
                  ),
                  validator: (value) =>
                      _validateRequired(value, 'Start date'),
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
                    // The end date can only be selected after a start date.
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
                    hint: 'Select an end date',
                    suffixIcon: const Icon(Icons.calendar_today_outlined),
                  ),
                  validator: (value) {
                    if (_isOngoing) return null;
                    if (value == null || value.isEmpty) {
                      return "End date must not be empty (or select 'Currently ongoing').";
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
                    hint: 'https://example.com/image.png',
                  ),
                  onChanged: (value) => _thumbnail = value,
                  validator: (value) => _validateUrl(value, required: false),
                ),
              ),

              // === Save button ===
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
