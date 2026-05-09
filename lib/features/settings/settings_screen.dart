import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/settings_service.dart';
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

  // ── Loading state ─────────────────────────────────────────────────────────
  bool _loading = true;
  bool _saving = false;
  String? _error;

  // ── Profile state (loaded from DB) ────────────────────────────────────────
  Profile? _profile;
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  String _selectedDept = 'Computer Science';

  // Password dialog
  final _oldPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  // ── Preferences state (loaded from DB) ────────────────────────────────────
  UserPreferences? _prefs;
  bool pushNotifications = true;
  bool emailDigest = false;
  bool systemAlerts = true;

  // ── Indicator config (admin — loaded from DB) ─────────────────────────────
  List<Indicator> _dbIndicators = [];
  // Local display list (mirrors DB + unsaved additions)
  List<Map<String, dynamic>> indicators = [];

  // Add indicator dialog
  final _newIndicatorNameCtrl = TextEditingController();
  final _newIndicatorWeightCtrl = TextEditingController();
  String? _newIndicatorCategory;

  @override
  void initState() {
    super.initState();
    final tabCount = widget.role == 'admin' ? 3 : 2;
    _tabController = TabController(length: tabCount, vsync: this);
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _load();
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

  // ── Data loading ──────────────────────────────────────────────────────────

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final uid = AuthService.currentUserId;

      // Profile
      _profile = uid != null ? await AuthService.getMyProfile() : null;
      if (_profile != null) {
        _nameController.text = _profile!.fullName ?? '';
        _emailController.text = _profile!.email ?? '';
        // All valid dropdown values — must match the items list exactly
        const validDepts = [
          'Computer Science',
          'Engineering',
          'Science',
          'Arts',
          'Business',
          'Management',
          'Information Tech',
          'Administration',
          'Medicine',
          'Other',
        ];
        final rawDept = _profile!.department ?? 'Computer Science';
        _selectedDept = validDepts.contains(rawDept) ? rawDept : 'Other';
      }

      // Preferences
      if (uid != null) {
        _prefs = await SettingsService.fetchPreferences(uid);
        if (_prefs != null) {
          pushNotifications = _prefs!.pushNotifications;
          emailDigest = _prefs!.emailDigest;
          systemAlerts = _prefs!.systemAlerts;
          // Apply saved dark mode preference to the theme
          if (_prefs!.darkMode != ThemeNotifier.isDark(context)) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ThemeNotifier.of(context).value = _prefs!.darkMode;
            });
          }
        }
      }

      // Indicators (admin only)
      if (widget.role == 'admin') {
        _dbIndicators = await SettingsService.fetchIndicators();
        indicators = _dbIndicators
            .map(
              (ind) => {
                'id': ind.indicatorId,
                'name': ind.name,
                'category':
                    'RESEARCH', // DB doesn't store category; default gracefully
                'weight': (ind.weight * 100).toInt().clamp(0, 100),
                'active': true,
              },
            )
            .toList();
      }

      setState(() => _loading = false);
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  // ── Save helpers ──────────────────────────────────────────────────────────

  Future<void> _saveProfile() async {
    if (_nameController.text.trim().isEmpty) {
      _snack('Name cannot be empty');
      return;
    }
    if (!_emailController.text.contains('@')) {
      _snack('Please enter a valid email');
      return;
    }
    setState(() => _saving = true);
    try {
      await AuthService.updateProfile(
        fullName: _nameController.text.trim(),
        department: _selectedDept,
      );
      setState(() => _saving = false);
      _snack('Profile saved successfully!');
    } catch (e) {
      setState(() => _saving = false);
      _snack('Failed to save profile: $e');
    }
  }

  Future<void> _savePreferences() async {
    final uid = AuthService.currentUserId;
    if (uid == null) {
      _snack('Not logged in');
      return;
    }
    setState(() => _saving = true);
    try {
      final prefs = UserPreferences(
        userId: uid,
        darkMode: ThemeNotifier.isDark(context),
        pushNotifications: pushNotifications,
        emailDigest: emailDigest,
        systemAlerts: systemAlerts,
        language: 'English (US)',
      );
      await SettingsService.savePreferences(prefs);
      setState(() => _saving = false);
      _snack('Preferences saved!');
    } catch (e) {
      setState(() => _saving = false);
      _snack('Failed to save preferences: $e');
    }
  }

  Future<void> _saveIndicatorWeight(int index) async {
    final ind = indicators[index];
    final dbId = ind['id'] as int?;
    if (dbId == null) return; // locally added, not yet in DB
    try {
      await SettingsService.updateIndicator(
        indicatorId: dbId,
        weight: (ind['weight'] as int) / 100.0,
      );
    } catch (e) {
      _snack('Failed to save: $e');
    }
  }

  Future<void> _saveAllIndicators() async {
    setState(() => _saving = true);
    try {
      for (int i = 0; i < indicators.length; i++) {
        await _saveIndicatorWeight(i);
      }
      setState(() => _saving = false);
      _snack('Indicator configuration saved!');
    } catch (e) {
      setState(() => _saving = false);
      _snack('Failed to save indicators: $e');
    }
  }

  Future<void> _addIndicatorToDB(String name, double weight) async {
    try {
      final created = await SettingsService.createIndicator(
        Indicator(name: name, weight: weight),
      );
      setState(() {
        indicators.add({
          'id': created.indicatorId,
          'name': name,
          'category': _newIndicatorCategory ?? 'RESEARCH',
          'weight': (weight * 100).toInt(),
          'active': true,
        });
      });
      _snack('Indicator "$name" added!');
    } catch (e) {
      _snack('Failed to add indicator: $e');
    }
  }

  Future<void> _changePassword() async {
    if (_oldPassCtrl.text.isEmpty) {
      _snack('Enter your current password');
      return;
    }
    if (_newPassCtrl.text.length < 6) {
      _snack('New password must be at least 6 characters');
      return;
    }
    if (_newPassCtrl.text != _confirmPassCtrl.text) {
      _snack('Passwords do not match');
      return;
    }
    setState(() => _saving = true);
    try {
      // Supabase password update (requires user to be signed in)
      await AuthService.updatePassword(_newPassCtrl.text);
      setState(() => _saving = false);
      if (mounted) Navigator.pop(context);
      _snack('Password updated successfully!');
    } catch (e) {
      setState(() => _saving = false);
      _snack('Failed: $e');
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ── Theme helpers (same as before) ───────────────────────────────────────

  bool get _isDark => ThemeNotifier.isDark(context);
  Color get _cardColor => _isDark ? AppTheme.darkCard : AppTheme.card;
  Color get _bgColor => _isDark ? AppTheme.darkBg : AppTheme.bg;
  Color get _divColor => _isDark ? AppTheme.darkDivider : AppTheme.divider;
  Color get _mutedColor => _isDark ? AppTheme.darkMuted : AppTheme.muted;
  Color get _textColor => _isDark ? AppTheme.darkText : const Color(0xFF111827);
  Color get _primaryColor => _isDark ? AppTheme.darkPrimary : AppTheme.primary;
  Color get _surfaceColor => _isDark ? AppTheme.darkSurface : AppTheme.bg;

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      title: 'Settings',
      role: widget.role,
      child: _loading
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(60),
                child: CircularProgressIndicator(),
              ),
            )
          : _error != null
          ? _buildError()
          : Column(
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
                      if (widget.role == 'admin')
                        const Tab(text: 'Indicator Config'),
                      const Tab(text: 'Preferences'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AnimatedBuilder(
                  animation: _tabController,
                  builder: (context, _) {
                    final i = _tabController.index;
                    if (widget.role == 'admin') {
                      if (i == 0) return _buildProfile();
                      if (i == 1) return _buildIndicatorConfig();
                      return _buildPreferences();
                    } else {
                      if (i == 0) return _buildProfile();
                      return _buildPreferences();
                    }
                  },
                ),
              ],
            ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: AppTheme.danger, size: 40),
          const SizedBox(height: 12),
          Text(
            'Failed to load settings',
            style: TextStyle(color: _textColor, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            _error ?? '',
            style: TextStyle(color: _mutedColor, fontSize: 12),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh, size: 14),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  // ── Profile tab ───────────────────────────────────────────────────────────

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
                        backgroundImage:
                            (_profile?.avatarUrl != null &&
                                _profile!.avatarUrl!.isNotEmpty)
                            ? NetworkImage(_profile!.avatarUrl!)
                            : null,
                        child:
                            (_profile?.avatarUrl == null ||
                                _profile!.avatarUrl!.isEmpty)
                            ? Text(
                                _nameController.text.isNotEmpty
                                    ? _nameController.text[0].toUpperCase()
                                    : 'U',
                                style: TextStyle(
                                  fontSize: 28,
                                  color: _primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () => _snack(
                            'Photo upload requires storage integration',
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
                        _nameController.text.isNotEmpty
                            ? _nameController.text
                            : 'Unknown',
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
              Divider(color: _divColor),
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
                          style: TextStyle(color: _textColor),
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
                          // Email changes require Supabase Admin API — disable editing
                          readOnly: true,
                          style: TextStyle(color: _mutedColor),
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
                                    'Management',
                                    'Information Tech',
                                    'Administration',
                                    'Medicine',
                                    'Other',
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
                            border: Border.all(color: _divColor),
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
                    onPressed: _saving ? null : _saveProfile,
                    child: _saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Save Changes'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Indicator Config tab (admin) ──────────────────────────────────────────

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
              // Table header
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: _divColor)),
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
                      bottom: BorderSide(color: _divColor, width: 0.5),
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
                                onChangeEnd: (_) => _saveIndicatorWeight(i),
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
                  onPressed: _saving ? null : _saveAllIndicators,
                  child: _saving
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save Configuration'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Preferences tab ───────────────────────────────────────────────────────

  Widget _buildPreferences() {
    final themeNotifier = ThemeNotifier.of(context);

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                        onPressed: _saving ? null : _savePreferences,
                        child: _saving
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Save Notifications'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _card(
                title: 'System Preferences',
                icon: Icons.tune_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _label('Interface Theme'),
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
                          isDarkCard: true,
                          onTap: () {
                            if (!themeNotifier.value) {
                              themeNotifier.value = true;
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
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
                        onPressed: _saving ? null : _savePreferences,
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
                        'Personal data export requires storage integration',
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
                        'System logs export requires storage integration',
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

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? _primaryColor : _divColor),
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

  Widget _label(String text) => Padding(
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

  Widget _tableHeader(String text) => Text(
    text,
    style: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: _mutedColor,
    ),
  );

  InputDecoration _inputDec(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(fontSize: 13, color: _mutedColor),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    filled: true,
    fillColor: _surfaceColor,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: _divColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: _primaryColor, width: 1.5),
    ),
  );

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
              onPressed: _saving ? null : _changePassword,
              child: _saving
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Update Password'),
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
          borderSide: BorderSide(color: _divColor),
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
                _dlgField(ctrl: _newIndicatorNameCtrl, label: 'Metric Name'),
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
                      borderSide: BorderSide(color: _divColor),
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
                _dlgField(
                  ctrl: _newIndicatorWeightCtrl,
                  label: 'Scoring Weight (%)',
                  keyboardType: TextInputType.number,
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
                final weight = int.tryParse(
                  _newIndicatorWeightCtrl.text.trim(),
                );
                if (name.isEmpty) {
                  _snack('Name is required');
                  return;
                }
                if (_newIndicatorCategory == null) {
                  _snack('Select a category');
                  return;
                }
                if (weight == null || weight < 0 || weight > 100) {
                  _snack('Weight must be 0–100');
                  return;
                }
                Navigator.pop(ctx);
                _addIndicatorToDB(name, weight / 100.0);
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
                _dlgField(ctrl: nameCtrl, label: 'Metric Name'),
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
                      borderSide: BorderSide(color: _divColor),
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
                _dlgField(
                  ctrl: weightCtrl,
                  label: 'Scoring Weight (%)',
                  keyboardType: TextInputType.number,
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
                _saveIndicatorWeight(index);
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

  Widget _dlgField({
    required TextEditingController ctrl,
    required String label,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      style: TextStyle(color: _textColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: _mutedColor),
        filled: true,
        fillColor: _surfaceColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: _divColor),
        ),
      ),
    );
  }
}

class _TableHeaderText extends StatelessWidget {
  final String text;
  const _TableHeaderText(this.text);
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: AppTheme.muted,
    ),
  );
}
