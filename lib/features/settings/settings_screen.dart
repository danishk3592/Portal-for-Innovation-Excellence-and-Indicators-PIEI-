import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/constants/app_theme.dart';
import '../../widgets/common/app_layout.dart';

class SettingsScreen extends StatefulWidget {
  final String role;
  const SettingsScreen({super.key, required this.role});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // ── Profile state ────────────────────────────────────────────────────────
  final _nameController = TextEditingController(text: 'Alex Rivera');
  final _emailController = TextEditingController(text: 'alex@institution.edu');
  String _selectedDept = 'Computer Science';
  // Password dialog controllers
  final _oldPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  // ── Preferences state ────────────────────────────────────────────────────
  bool pushNotifications = true;
  bool emailDigest = false;
  bool systemAlerts = true;
  String selectedLanguage = 'English (US)';

  // ── Indicator config (admin only) ────────────────────────────────────────
  final List<Map<String, dynamic>> indicators = [
    {
      'name': 'Academic Papers',
      'category': 'RESEARCH',
      'weight': 40,
      'active': true,
    },
    {
      'name': 'Patents Filed',
      'category': 'INNOVATION',
      'weight': 35,
      'active': true,
    },
    {
      'name': 'Conference Speakers',
      'category': 'PRESENCE',
      'weight': 25,
      'active': false,
    },
    {
      'name': 'Grants Received',
      'category': 'FUNDING',
      'weight': 30,
      'active': true,
    },
    {
      'name': 'Startups Incubated',
      'category': 'INNOVATION',
      'weight': 20,
      'active': true,
    },
  ];

  // ── Add indicator dialog state ───────────────────────────────────────────
  final _newIndicatorNameCtrl = TextEditingController();
  String? _newIndicatorCategory;
  final _newIndicatorWeightCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final tabCount = widget.role == 'admin' ? 3 : 2;
    _tabController = TabController(length: tabCount, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _oldPassCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    _newIndicatorNameCtrl.dispose();
    _newIndicatorWeightCtrl.dispose();
    super.dispose();
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  bool get _isDark => ThemeNotifier.isDark(context);

  Color get _cardColor => _isDark ? AppTheme.darkCard : AppTheme.card;
  Color get _bgColor => _isDark ? AppTheme.darkBg : AppTheme.bg;
  Color get _dividerColor => _isDark ? AppTheme.darkDivider : AppTheme.divider;
  Color get _mutedColor => _isDark ? AppTheme.darkMuted : AppTheme.muted;
  Color get _textColor => _isDark ? AppTheme.darkText : const Color(0xFF111827);
  Color get _primaryColor => _isDark ? AppTheme.darkPrimary : AppTheme.primary;
  Color get _surfaceColor => _isDark ? AppTheme.darkSurface : AppTheme.bg;

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      title: 'Settings',
      role: widget.role,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tab bar
          Container(
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(_isDark ? 0.3 : 0.05),
                  blurRadius: 8,
                ),
              ],
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: _primaryColor,
              unselectedLabelColor: _mutedColor,
              indicatorColor: _primaryColor,
              indicatorSize: TabBarIndicatorSize.label,
              tabs: [
                const Tab(text: 'Profile'),
                if (widget.role == 'admin') const Tab(text: 'Indicator Config'),
                const Tab(text: 'Preferences'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AnimatedBuilder(
            animation: _tabController,
            builder: (context, _) {
              final index = _tabController.index;
              if (widget.role == 'admin') {
                if (index == 0) return _buildProfile();
                if (index == 1) return _buildIndicatorConfig();
                return _buildPreferences();
              } else {
                if (index == 0) return _buildProfile();
                return _buildPreferences();
              }
            },
          ),
        ],
      ),
    );
  }

  // ── Profile tab ──────────────────────────────────────────────────────────

  Widget _buildProfile() {
    return Column(
      children: [
        _card(
          title: 'Profile Information',
          icon: Icons.person_outline,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar row
              Row(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: _primaryColor.withOpacity(0.15),
                        child: Text(
                          _nameController.text.isNotEmpty
                              ? _nameController.text[0]
                              : 'A',
                          style: TextStyle(
                            fontSize: 28,
                            color: _primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () => _snack(
                            'Photo upload will be available after database setup',
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: _primaryColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _nameController.text,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _textColor,
                        ),
                      ),
                      Text(
                        _emailController.text,
                        style: TextStyle(fontSize: 13, color: _mutedColor),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          widget.role[0].toUpperCase() +
                              widget.role.substring(1),
                          style: TextStyle(
                            fontSize: 11,
                            color: _primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Divider(color: _dividerColor),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Full Name'),
                        TextField(
                          controller: _nameController,
                          onChanged: (_) => setState(() {}),
                          decoration: _inputDec('Your full name'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Email Address'),
                        TextField(
                          controller: _emailController,
                          decoration: _inputDec('your@email.com'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Department'),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedDept,
                          decoration: _inputDec(''),
                          dropdownColor: _cardColor,
                          style: TextStyle(fontSize: 13, color: _textColor),
                          items:
                              [
                                    'Computer Science',
                                    'Engineering',
                                    'Science',
                                    'Arts',
                                    'Business',
                                  ]
                                  .map(
                                    (d) => DropdownMenuItem(
                                      value: d,
                                      child: Text(
                                        d,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: _textColor,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (v) => setState(() => _selectedDept = v!),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Role'),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: _dividerColor),
                            borderRadius: BorderRadius.circular(8),
                            color: _surfaceColor,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.lock_outline,
                                size: 14,
                                color: _mutedColor,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                widget.role[0].toUpperCase() +
                                    widget.role.substring(1),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: _mutedColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _showChangePasswordDialog(context),
                    icon: const Icon(Icons.lock_outline, size: 14),
                    label: const Text('Change Password'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (_nameController.text.trim().isEmpty) {
                        _snack('Name cannot be empty');
                        return;
                      }
                      if (!_emailController.text.contains('@')) {
                        _snack('Please enter a valid email');
                        return;
                      }
                      setState(() {}); // refresh avatar initials
                      _snack('Profile saved successfully!');
                    },
                    child: const Text('Save Changes'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Indicator Config tab ─────────────────────────────────────────────────

  Widget _buildIndicatorConfig() {
    return Column(
      children: [
        _card(
          title: 'Indicator Configuration',
          icon: Icons.bar_chart_outlined,
          badge: 'ADMIN ONLY',
          trailing: ElevatedButton.icon(
            onPressed: () => _showAddIndicatorDialog(context),
            icon: const Icon(Icons.add, size: 14),
            label: const Text('Add Indicator', style: TextStyle(fontSize: 12)),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: _dividerColor)),
                ),
                child: Row(
                  children: [
                    Expanded(flex: 2, child: _tableHeader('METRIC NAME')),
                    Expanded(child: _tableHeader('CATEGORY')),
                    const SizedBox(
                      width: 160,
                      child: _TableHeaderText('SCORING WEIGHT (%)'),
                    ),
                    const SizedBox(
                      width: 80,
                      child: _TableHeaderText('ACTIVE'),
                    ),
                    const SizedBox(
                      width: 80,
                      child: _TableHeaderText('ACTIONS'),
                    ),
                  ],
                ),
              ),
              // Rows
              ...indicators.asMap().entries.map((entry) {
                final i = entry.key;
                final ind = entry.value;
                final catColor = ind['category'] == 'RESEARCH'
                    ? AppTheme.primary
                    : ind['category'] == 'INNOVATION'
                    ? AppTheme.secondary
                    : ind['category'] == 'FUNDING'
                    ? AppTheme.warning
                    : AppTheme.accent;

                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: _dividerColor, width: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          ind['name'] as String,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: _textColor,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: catColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            ind['category'] as String,
                            style: TextStyle(
                              fontSize: 10,
                              color: catColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 160,
                        child: Row(
                          children: [
                            Expanded(
                              child: Slider(
                                value: (ind['weight'] as int).toDouble(),
                                min: 0,
                                max: 100,
                                divisions: 20,
                                activeColor: _primaryColor,
                                onChanged: (v) => setState(
                                  () => indicators[i]['weight'] = v.toInt(),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 36,
                              child: Text(
                                '${ind['weight']}%',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _textColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: Switch(
                          value: ind['active'] as bool,
                          activeThumbColor: AppTheme.accent,
                          onChanged: (v) =>
                              setState(() => indicators[i]['active'] = v),
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 36,
                              height: 36,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: Icon(
                                  Icons.edit_outlined,
                                  size: 16,
                                  color: _mutedColor,
                                ),
                                tooltip: 'Edit',
                                onPressed: () =>
                                    _showEditIndicatorDialog(context, i),
                              ),
                            ),
                            SizedBox(
                              width: 36,
                              height: 36,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 16,
                                  color: AppTheme.danger,
                                ),
                                tooltip: 'Delete',
                                onPressed: () =>
                                    _confirmDeleteIndicator(context, i),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => _snack('Indicator configuration saved!'),
                  child: const Text('Save Configuration'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Preferences tab ──────────────────────────────────────────────────────

  Widget _buildPreferences() {
    final themeNotifier = ThemeNotifier.of(context);

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Notifications card
            Expanded(
              child: _card(
                title: 'Notification Preferences',
                icon: Icons.notifications_outlined,
                child: Column(
                  children: [
                    _switchTile(
                      title: 'Push Notifications',
                      subtitle: 'Alerts for system updates',
                      value: pushNotifications,
                      onChanged: (v) => setState(() => pushNotifications = v),
                    ),
                    _switchTile(
                      title: 'Email Weekly Digest',
                      subtitle: 'Summary of portal activity',
                      value: emailDigest,
                      onChanged: (v) => setState(() => emailDigest = v),
                    ),
                    _switchTile(
                      title: 'System Alert Criticals',
                      subtitle: 'Important system notifications',
                      value: systemAlerts,
                      onChanged: (v) => setState(() => systemAlerts = v),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () =>
                            _snack('Notification preferences saved!'),
                        child: const Text('Save Notifications'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            // System / theme card
            Expanded(
              child: _card(
                title: 'System Preferences',
                icon: Icons.tune_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Default Language'),
                    DropdownButtonFormField<String>(
                      initialValue: selectedLanguage,
                      decoration: _inputDec(''),
                      dropdownColor: _cardColor,
                      style: TextStyle(fontSize: 13, color: _textColor),
                      items:
                          [
                                'English (US)',
                                'Hindi',
                                'Marathi',
                                'French',
                                'Spanish',
                              ]
                              .map(
                                (l) => DropdownMenuItem(
                                  value: l,
                                  child: Text(
                                    l,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: _textColor,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (v) => setState(() => selectedLanguage = v!),
                    ),
                    const SizedBox(height: 20),
                    _label('Interface Theme'),
                    // Visual toggle cards
                    Row(
                      children: [
                        _themeOption(
                          label: 'Light',
                          icon: Icons.light_mode_outlined,
                          isSelected: !themeNotifier.value,
                          onTap: () {
                            if (themeNotifier.value) {
                              themeNotifier.value = false;
                            }
                          },
                        ),
                        const SizedBox(width: 8),
                        _themeOption(
                          label: 'Dark',
                          icon: Icons.dark_mode_outlined,
                          isSelected: themeNotifier.value,
                          onTap: () {
                            if (!themeNotifier.value) {
                              themeNotifier.value = true;
                            }
                          },
                          isDarkCard: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Switch mirrors the visual cards
                    ValueListenableBuilder<bool>(
                      valueListenable: themeNotifier,
                      builder: (ctx, dark, _) => _switchTile(
                        title: 'Dark Mode',
                        subtitle: dark
                            ? 'Ashborn dark theme active'
                            : 'Switch to Ashborn dark theme',
                        value: dark,
                        onChanged: (v) => themeNotifier.value = v,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _snack('Preferences saved!'),
                        child: const Text('Save Preferences'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Data & compliance
        _card(
          title: 'Data & Compliance',
          icon: Icons.shield_outlined,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Personal Data',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: _textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Download or export all your personal data stored in the portal.',
                      style: TextStyle(fontSize: 12, color: _mutedColor),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => _snack(
                        'Personal data export will be available after database setup',
                      ),
                      icon: const Icon(Icons.download, size: 14),
                      label: const Text(
                        'Download Personal Data',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'System Logs',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: _textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Export system activity logs for audit purposes.',
                      style: TextStyle(fontSize: 12, color: _mutedColor),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => _snack(
                        'System logs export will be available after database setup',
                      ),
                      icon: const Icon(Icons.description_outlined, size: 14),
                      label: const Text(
                        'Export System Logs',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Helper widgets ────────────────────────────────────────────────────────

  Widget _card({
    required String title,
    required IconData icon,
    String? badge,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDark ? 0.3 : 0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: _primaryColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: _textColor,
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.warning.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppTheme.warning,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              ?trailing,
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _switchTile({
    required String title,
    required String subtitle,
    required bool value,
    required void Function(bool) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _textColor,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: _mutedColor),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: AppTheme.accent,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _themeOption({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    bool isDarkCard = false,
  }) {
    final bg = isDarkCard
        ? (isSelected ? AppTheme.darkPrimary : AppTheme.darkCard)
        : (isSelected ? _primaryColor : _surfaceColor);
    final fg = isSelected ? Colors.white : _mutedColor;
    final border = isSelected ? _primaryColor : _dividerColor;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: fg),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: fg,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              if (isDarkCard && isSelected) ...[
                const SizedBox(height: 4),
                Text(
                  'Ashborn',
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.white.withOpacity(0.6),
                    letterSpacing: 1,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: _textColor,
        ),
      ),
    );
  }

  Widget _tableHeader(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: _mutedColor,
      ),
    );
  }

  InputDecoration _inputDec(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 13, color: _mutedColor),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      filled: true,
      fillColor: _surfaceColor,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: _dividerColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: _primaryColor, width: 1.5),
      ),
    );
  }

  // ── Dialogs ───────────────────────────────────────────────────────────────

  void _showChangePasswordDialog(BuildContext context) {
    _oldPassCtrl.clear();
    _newPassCtrl.clear();
    _confirmPassCtrl.clear();
    setState(() {
      _obscureOld = true;
      _obscureNew = true;
      _obscureConfirm = true;
    });

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: _cardColor,
          title: Text('Change Password', style: TextStyle(color: _textColor)),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _passField(
                  ctrl: _oldPassCtrl,
                  label: 'Current Password',
                  obscure: _obscureOld,
                  toggle: () => setDlg(() => _obscureOld = !_obscureOld),
                ),
                const SizedBox(height: 12),
                _passField(
                  ctrl: _newPassCtrl,
                  label: 'New Password',
                  obscure: _obscureNew,
                  toggle: () => setDlg(() => _obscureNew = !_obscureNew),
                ),
                const SizedBox(height: 12),
                _passField(
                  ctrl: _confirmPassCtrl,
                  label: 'Confirm New Password',
                  obscure: _obscureConfirm,
                  toggle: () =>
                      setDlg(() => _obscureConfirm = !_obscureConfirm),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_oldPassCtrl.text.isEmpty) {
                  _snack('Please enter your current password');
                  return;
                }
                if (_newPassCtrl.text.length < 6) {
                  _snack('New password must be at least 6 characters');
                  return;
                }
                if (_newPassCtrl.text != _confirmPassCtrl.text) {
                  _snack('New passwords do not match');
                  return;
                }
                Navigator.pop(ctx);
                _snack('Password updated successfully!');
              },
              child: const Text('Update Password'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _passField({
    required TextEditingController ctrl,
    required String label,
    required bool obscure,
    required VoidCallback toggle,
  }) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      style: TextStyle(color: _textColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: _mutedColor),
        filled: true,
        fillColor: _surfaceColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: _dividerColor),
        ),
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            size: 18,
            color: _mutedColor,
          ),
          onPressed: toggle,
        ),
      ),
    );
  }

  void _showAddIndicatorDialog(BuildContext context) {
    _newIndicatorNameCtrl.clear();
    _newIndicatorWeightCtrl.clear();
    _newIndicatorCategory = null;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: _cardColor,
          title: Text('Add Indicator', style: TextStyle(color: _textColor)),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _newIndicatorNameCtrl,
                  style: TextStyle(color: _textColor),
                  decoration: InputDecoration(
                    labelText: 'Metric Name',
                    labelStyle: TextStyle(color: _mutedColor),
                    filled: true,
                    fillColor: _surfaceColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: _dividerColor),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _newIndicatorCategory,
                  hint: Text(
                    'Select Category',
                    style: TextStyle(color: _mutedColor),
                  ),
                  dropdownColor: _cardColor,
                  style: TextStyle(fontSize: 13, color: _textColor),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: _surfaceColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: _dividerColor),
                    ),
                  ),
                  items: ['RESEARCH', 'INNOVATION', 'FUNDING', 'PRESENCE']
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(c, style: TextStyle(color: _textColor)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setDlg(() => _newIndicatorCategory = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _newIndicatorWeightCtrl,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: _textColor),
                  decoration: InputDecoration(
                    labelText: 'Scoring Weight (%)',
                    labelStyle: TextStyle(color: _mutedColor),
                    filled: true,
                    fillColor: _surfaceColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: _dividerColor),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = _newIndicatorNameCtrl.text.trim();
                final weightStr = _newIndicatorWeightCtrl.text.trim();
                if (name.isEmpty) {
                  _snack('Metric name is required');
                  return;
                }
                if (_newIndicatorCategory == null) {
                  _snack('Please select a category');
                  return;
                }
                final weight = int.tryParse(weightStr);
                if (weight == null || weight < 0 || weight > 100) {
                  _snack('Weight must be a number between 0–100');
                  return;
                }
                setState(() {
                  indicators.add({
                    'name': name,
                    'category': _newIndicatorCategory!,
                    'weight': weight,
                    'active': true,
                  });
                });
                Navigator.pop(ctx);
                _snack('Indicator "$name" added!');
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditIndicatorDialog(BuildContext context, int index) {
    final ind = indicators[index];
    final nameCtrl = TextEditingController(text: ind['name'] as String);
    final weightCtrl = TextEditingController(
      text: (ind['weight'] as int).toString(),
    );
    String? cat = ind['category'] as String;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: _cardColor,
          title: Text('Edit Indicator', style: TextStyle(color: _textColor)),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  style: TextStyle(color: _textColor),
                  decoration: InputDecoration(
                    labelText: 'Metric Name',
                    labelStyle: TextStyle(color: _mutedColor),
                    filled: true,
                    fillColor: _surfaceColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: _dividerColor),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: cat,
                  dropdownColor: _cardColor,
                  style: TextStyle(fontSize: 13, color: _textColor),
                  decoration: InputDecoration(
                    labelText: 'Category',
                    labelStyle: TextStyle(color: _mutedColor),
                    filled: true,
                    fillColor: _surfaceColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: _dividerColor),
                    ),
                  ),
                  items: ['RESEARCH', 'INNOVATION', 'FUNDING', 'PRESENCE']
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(c, style: TextStyle(color: _textColor)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setDlg(() => cat = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: weightCtrl,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: _textColor),
                  decoration: InputDecoration(
                    labelText: 'Scoring Weight (%)',
                    labelStyle: TextStyle(color: _mutedColor),
                    filled: true,
                    fillColor: _surfaceColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: _dividerColor),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                final weight = int.tryParse(weightCtrl.text.trim());
                if (name.isEmpty) {
                  _snack('Name cannot be empty');
                  return;
                }
                if (weight == null || weight < 0 || weight > 100) {
                  _snack('Weight must be 0–100');
                  return;
                }
                setState(() {
                  indicators[index]['name'] = name;
                  indicators[index]['category'] = cat;
                  indicators[index]['weight'] = weight;
                });
                Navigator.pop(ctx);
                _snack('Indicator updated!');
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteIndicator(BuildContext context, int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _cardColor,
        title: Text('Delete Indicator', style: TextStyle(color: _textColor)),
        content: Text(
          'Are you sure you want to delete "${indicators[index]['name']}"?',
          style: TextStyle(color: _mutedColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = indicators[index]['name'];
              setState(() => indicators.removeAt(index));
              Navigator.pop(context);
              _snack('Indicator "$name" deleted');
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// Small helper widget to avoid const-vs-param issues on header cells
class _TableHeaderText extends StatelessWidget {
  final String text;
  const _TableHeaderText(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppTheme.muted,
      ),
    );
  }
}
