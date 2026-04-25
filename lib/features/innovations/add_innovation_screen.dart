import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../widgets/common/app_layout.dart';

class AddInnovationScreen extends StatefulWidget {
  final String role;
  const AddInnovationScreen({super.key, required this.role});

  @override
  State<AddInnovationScreen> createState() => _AddInnovationScreenState();
}

class _AddInnovationScreenState extends State<AddInnovationScreen> {
  final _formKey = GlobalKey<FormState>();
  String? selectedType;
  String? selectedDept;
  final List<Map<String, String>> contributors = [
    {'name': '', 'role': ''},
  ];
  final List<String> tags = ['Artificial Intelligence', 'Sustainable'];

  final types = [
    'Research Paper',
    'Patent',
    'Grant',
    'Startup',
    'Award',
    'Project',
  ];
  final departments = [
    'Engineering',
    'Science',
    'Arts',
    'Business',
    'Medicine',
  ];

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);

    return AppLayout(
      title: 'Add Innovation',
      role: widget.role,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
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
                        _buildLabel('Innovation Title'),
                        TextFormField(
                          decoration: _inputDec(
                            context,
                            'e.g. AI-Driven Agricultural Monitoring System',
                          ),
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabel('Innovation Type'),
                                  DropdownButtonFormField<String>(
                                    initialValue: selectedType,
                                    hint: const Text(
                                      'Select a type',
                                      style: TextStyle(fontSize: 13),
                                    ),
                                    decoration: _inputDec(context, ''),
                                    items: types
                                        .map(
                                          (tp) => DropdownMenuItem(
                                            value: tp,
                                            child: Text(
                                              tp,
                                              style: const TextStyle(
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) =>
                                        setState(() => selectedType = v),
                                    validator: (v) =>
                                        v == null ? 'Required' : null,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabel('Department'),
                                  DropdownButtonFormField<String>(
                                    initialValue: selectedDept,
                                    hint: const Text(
                                      'Select department',
                                      style: TextStyle(fontSize: 13),
                                    ),
                                    decoration: _inputDec(context, ''),
                                    items: departments
                                        .map(
                                          (d) => DropdownMenuItem(
                                            value: d,
                                            child: Text(
                                              d,
                                              style: const TextStyle(
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) =>
                                        setState(() => selectedDept = v),
                                    validator: (v) =>
                                        v == null ? 'Required' : null,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildLabel('Description'),
                        TextFormField(
                          maxLines: 4,
                          maxLength: 500,
                          decoration: _inputDec(
                            context,
                            'Describe the core functionality and impact of the innovation...',
                          ),
                          validator: (v) => v!.isEmpty ? 'Required' : null,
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
                        () => contributors.add({'name': '', 'role': ''}),
                      ),
                      icon: const Icon(Icons.add, size: 14),
                      label: const Text(
                        'Add Contributor',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                    child: Column(
                      children: contributors.asMap().entries.map((entry) {
                        final i = entry.key;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  decoration: _inputDec(
                                    context,
                                    i == 0
                                        ? 'Dr. Alex Morgan'
                                        : 'Enter collaborator name',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  decoration: _inputDec(
                                    context,
                                    i == 0
                                        ? 'Lead Researcher'
                                        : 'e.g. Co-Author',
                                  ),
                                ),
                              ),
                              if (i > 0) ...[
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                    color: AppTheme.danger,
                                  ),
                                  onPressed: () =>
                                      setState(() => contributors.removeAt(i)),
                                ),
                              ],
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildCard(
                    context,
                    title: 'Supporting Documents',
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: t.div,
                              style: BorderStyle.solid,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            color: t.bg,
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.cloud_upload_outlined,
                                size: 36,
                                color: t.muted,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Click to upload or drag and drop',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                'PDF, DOCX, JPG up to 10MB',
                                style: TextStyle(fontSize: 11, color: t.muted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildUploadedFile(
                          context,
                          'Initial_Proposal_Draft_v1.pdf',
                          '2.4 MB',
                        ),
                      ],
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
                              _buildLabel('Funding Amount Needed (\$)'),
                              TextFormField(
                                keyboardType: TextInputType.number,
                                decoration: _inputDec(context, '\$ 0.00'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Keywords'),
                              TextFormField(
                                decoration: _inputDec(
                                  context,
                                  'Add tag and press Enter',
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                children: tags
                                    .map(
                                      (tag) => Chip(
                                        label: Text(
                                          tag,
                                          style: const TextStyle(fontSize: 11),
                                        ),
                                        deleteIcon: const Icon(
                                          Icons.close,
                                          size: 12,
                                        ),
                                        onDeleted: () =>
                                            setState(() => tags.remove(tag)),
                                        backgroundColor: AppTheme.primary
                                            .withOpacity(0.1),
                                        labelStyle: TextStyle(
                                          color: AppTheme.primary,
                                        ),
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
                        onPressed: () {},
                        child: const Text('Save as Draft'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            context.go('/innovations', extra: widget.role);
                          }
                        },
                        icon: const Icon(Icons.send, size: 14),
                        label: const Text('Submit Innovation'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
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

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
    );
  }

  InputDecoration _inputDec(BuildContext context, String hint) {
    final t = TC.of(context);

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 13, color: t.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: t.div),
      ),
    );
  }

  Widget _buildUploadedFile(BuildContext context, String name, String size) {
    final t = TC.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: t.div),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.danger.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(Icons.picture_as_pdf, color: AppTheme.danger, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '$size • Uploaded just now',
                  style: TextStyle(fontSize: 11, color: t.muted),
                ),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.close, size: 16), onPressed: () {}),
        ],
      ),
    );
  }
}
