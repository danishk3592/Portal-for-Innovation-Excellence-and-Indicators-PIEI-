import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/innovation_service.dart';
import '../../widgets/common/app_layout.dart';

// Single source of truth for departments — used everywhere
const kDepartments = [
  'Engineering',
  'Computer Science',
  'Management',
  'Arts',
  'Administration',
  'Information Tech',
];

class AddInnovationScreen extends StatefulWidget {
  final String role;
  final Innovation? innovation;
  const AddInnovationScreen({super.key, required this.role, this.innovation});

  @override
  State<AddInnovationScreen> createState() => _AddInnovationScreenState();
}

class _AddInnovationScreenState extends State<AddInnovationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(
    text: widget.innovation?.title ?? '',
  );
  late final _descController = TextEditingController(
    text: widget.innovation?.description ?? '',
  );
  late final _fundingController = TextEditingController(
    text: widget.innovation?.fundingAmount.toStringAsFixed(0) ?? '0',
  );

  bool get _isEditMode => widget.innovation != null;

  String? _selectedType;
  String? _selectedDept;
  bool _isSubmitting = false;
  bool _isDraft = false;

  @override
  void initState() {
    super.initState();
    if (widget.innovation != null) {
      _selectedType = widget.innovation!.type;
      _selectedDept = widget.innovation!.department;
    }
  }

  final List<Map<String, TextEditingController>> _contributors = [
    {'name': TextEditingController(), 'role': TextEditingController()},
  ];
  final List<String> _tags = [];
  final _tagController = TextEditingController();

  final _types = [
    'Research',
    'Patent',
    'Grant',
    'Startup',
    'Award',
    'Project',
    'Service',
    'Product',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _fundingController.dispose();
    _tagController.dispose();
    for (final c in _contributors) {
      c['name']!.dispose();
      c['role']!.dispose();
    }
    super.dispose();
  }

  Future<void> _submit({bool draft = false}) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _isDraft = draft;
    });

    try {
      final uid = AuthService.currentUserId;
      if (uid == null) throw Exception('Not authenticated');

      // FIX 1: Store submitter name at creation time so it persists
      // even if the user is later deleted
      final profile = await AuthService.getMyProfile();
      final myName = profile?.fullName ?? 'Unknown';

      final innovation = Innovation(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        type: _selectedType,
        department: _selectedDept,
        status: draft ? 'draft' : 'pending',
        submittedBy: uid,
        submitterName: myName,
        fundingAmount: double.tryParse(_fundingController.text) ?? 0,
      );

      if (_isEditMode) {
        await InnovationService.update(
          innovationId: widget.innovation!.innovationId!,
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          type: _selectedType ?? 'Research',
          department: _selectedDept ?? '',
          fundingAmount: double.tryParse(_fundingController.text) ?? 0,
        );
      } else {
        await InnovationService.create(innovation);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditMode
                  ? 'Innovation updated successfully!'
                  : draft
                  ? 'Saved as draft!'
                  : 'Innovation submitted successfully!',
            ),
            backgroundColor: AppTheme.accent,
          ),
        );
        context.go('/innovations', extra: widget.role);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: ${e.toString()}'),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
    return AppLayout(
      title: _isEditMode ? 'Edit Innovation' : 'Add Innovation',
      role: widget.role,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCard(
              context,
              title: 'Innovation Details',
              subtitle:
                  'Fill in the information below to submit a new innovation record.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label(context, 'Innovation Title *'),
                  TextFormField(
                    controller: _titleController,
                    style: TextStyle(color: t.text),
                    decoration: _inputDec(
                      context,
                      'e.g. AI-Driven Agricultural Monitoring System',
                    ),
                    validator: (v) => v!.isEmpty ? 'Title is required' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label(context, 'Innovation Type *'),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedType,
                              dropdownColor: t.card,
                              style: TextStyle(color: t.text, fontSize: 13),
                              hint: Text(
                                'Select a type',
                                style: TextStyle(fontSize: 13, color: t.muted),
                              ),
                              decoration: _inputDec(context, ''),
                              items: _types
                                  .map(
                                    (t) => DropdownMenuItem(
                                      value: t,
                                      child: Text(t),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedType = v),
                              validator: (v) => v == null ? 'Required' : null,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label(context, 'Department *'),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedDept,
                              dropdownColor: t.card,
                              style: TextStyle(color: t.text, fontSize: 13),
                              hint: Text(
                                'Select department',
                                style: TextStyle(fontSize: 13, color: t.muted),
                              ),
                              decoration: _inputDec(context, ''),
                              // FIX 3: Use kDepartments constant
                              items: kDepartments
                                  .map(
                                    (d) => DropdownMenuItem(
                                      value: d,
                                      child: Text(d),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedDept = v),
                              validator: (v) => v == null ? 'Required' : null,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _label(context, 'Description *'),
                  TextFormField(
                    controller: _descController,
                    maxLines: 4,
                    maxLength: 500,
                    style: TextStyle(color: t.text),
                    decoration: _inputDec(
                      context,
                      'Describe the core functionality and impact of the innovation...',
                    ),
                    validator: (v) =>
                        v!.isEmpty ? 'Description is required' : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildCard(
              context,
              title: 'Contributors',
              trailing: TextButton.icon(
                onPressed: () => setState(
                  () => _contributors.add({
                    'name': TextEditingController(),
                    'role': TextEditingController(),
                  }),
                ),
                icon: const Icon(Icons.add, size: 14),
                label: const Text(
                  'Add Contributor',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              child: Column(
                children: _contributors.asMap().entries.map((entry) {
                  final i = entry.key;
                  final c = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: c['name'],
                            style: TextStyle(color: TC.of(context).text),
                            decoration: _inputDec(
                              context,
                              i == 0 ? 'Your name' : 'Collaborator name',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: c['role'],
                            style: TextStyle(color: TC.of(context).text),
                            decoration: _inputDec(
                              context,
                              i == 0 ? 'Lead Researcher' : 'e.g. Co-Author',
                            ),
                          ),
                        ),
                        if (i > 0)
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: AppTheme.danger,
                            ),
                            onPressed: () =>
                                setState(() => _contributors.removeAt(i)),
                          ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            _buildCard(
              context,
              title: 'Additional Info',
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label(context, 'Funding Amount Needed (\$)'),
                        TextFormField(
                          controller: _fundingController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: t.text),
                          decoration: _inputDec(context, '0.00'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label(context, 'Keywords'),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _tagController,
                                style: TextStyle(color: t.text),
                                decoration: _inputDec(
                                  context,
                                  'Add tag and press Enter',
                                ),
                                onFieldSubmitted: (v) {
                                  if (v.isNotEmpty) {
                                    setState(() {
                                      _tags.add(v);
                                      _tagController.clear();
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          children: _tags
                              .map(
                                (tag) => Chip(
                                  label: Text(
                                    tag,
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  deleteIcon: const Icon(Icons.close, size: 12),
                                  onDeleted: () =>
                                      setState(() => _tags.remove(tag)),
                                  backgroundColor: t.primary.withOpacity(0.1),
                                  labelStyle: TextStyle(color: t.primary),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: _isSubmitting ? null : () => _submit(draft: true),
                  child: _isSubmitting && _isDraft
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save as Draft'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : () => _submit(draft: false),
                  icon: _isSubmitting && !_isDraft
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send, size: 14),
                  label: Text(
                    _isEditMode ? 'Save Changes' : 'Submit Innovation',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required String title,
    String? subtitle,
    Widget? trailing,
    required Widget child,
  }) {
    final t = TC.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: t.text,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 12, color: t.muted),
                    ),
                ],
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _label(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: TC.of(context).text,
        ),
      ),
    );
  }

  InputDecoration _inputDec(BuildContext context, String hint) {
    final t = TC.of(context);
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 13, color: t.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      filled: true,
      fillColor: t.bg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: t.div),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: t.div),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: t.primary, width: 1.5),
      ),
    );
  }
}
