import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../models/team_member_model.dart';
import '../providers/team_provider.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';

class TeamMemberProfileScreen extends StatefulWidget {
  final TeamMemberModel member;

  const TeamMemberProfileScreen({super.key, required this.member});

  @override
  State<TeamMemberProfileScreen> createState() => _TeamMemberProfileScreenState();
}

class _TeamMemberProfileScreenState extends State<TeamMemberProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _roleController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _skillsController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.member.name);
    _roleController = TextEditingController(text: widget.member.role);
    _emailController = TextEditingController(text: widget.member.email);
    _phoneController = TextEditingController(text: widget.member.phone);
    _skillsController = TextEditingController(text: widget.member.skills.join(', '));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? _validateRole(String? value) {
    if (value == null || value.isEmpty) {
      return 'Role is required';
    }
    return null;
  }

  Future<void> _handleSave() async {
    if (_validateName(_nameController.text) != null ||
        _validateEmail(_emailController.text) != null ||
        _validateRole(_roleController.text) != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields correctly'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    final skills = _skillsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final updatedMember = widget.member.copyWith(
      name: _nameController.text.trim(),
      role: _roleController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      skills: skills,
    );

    await context.read<TeamProvider>().updateMember(updatedMember);

    setState(() {
      _isEditing = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Team Member'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 16),
            Stack(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.primaryColor,
                      width: 3,
                    ),
                    image: DecorationImage(
                      image: NetworkImage(widget.member.avatarUrl),
                      fit: BoxFit.cover,
                      onError: (_, __) {},
                    ),
                  ),
                  child: widget.member.avatarUrl.isEmpty
                      ? Center(
                          child: Text(
                            widget.member.name[0].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        )
                      : null,
                ),
                if (_isEditing)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            if (!_isEditing) ..._buildViewMode() else ..._buildEditMode(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildViewMode() {
    return [
      Text(
        widget.member.name,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 4),
      Text(
        widget.member.role,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppTheme.primaryColor,
            ),
      ),
      const SizedBox(height: 24),
      Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Active Tasks',
              widget.member.activeTasks.toString(),
              AppTheme.warningColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildStatCard(
              'Completed',
              widget.member.completedTasks.toString(),
              AppTheme.successColor,
            ),
          ),
        ],
      ),
      const SizedBox(height: 24),
      _buildInfoSection(),
      const SizedBox(height: 24),
      _buildSkillsSection(),
    ];
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contact Information',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.email_outlined, widget.member.email),
          const SizedBox(height: 12),
          _buildInfoRow(Icons.phone_outlined, widget.member.phone),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ],
    );
  }

  Widget _buildSkillsSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Skills',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.member.skills.map((skill) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.primaryColor.withOpacity(0.5),
                  ),
                ),
                child: Text(
                  skill,
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontSize: 13,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildEditMode() {
    return [
      CustomTextField(
        controller: _nameController,
        label: 'Name',
        hint: 'Enter name',
        prefixIcon: Icons.person_outline,
        validator: _validateName,
      ),
      const SizedBox(height: 16),
      CustomTextField(
        controller: _roleController,
        label: 'Role',
        hint: 'Enter role',
        prefixIcon: Icons.work_outline,
        validator: _validateRole,
      ),
      const SizedBox(height: 16),
      CustomTextField(
        controller: _emailController,
        label: 'Email',
        hint: 'Enter email',
        prefixIcon: Icons.email_outlined,
        keyboardType: TextInputType.emailAddress,
        validator: _validateEmail,
      ),
      const SizedBox(height: 16),
      CustomTextField(
        controller: _phoneController,
        label: 'Phone',
        hint: 'Enter phone number',
        prefixIcon: Icons.phone_outlined,
        keyboardType: TextInputType.phone,
      ),
      const SizedBox(height: 16),
      CustomTextField(
        controller: _skillsController,
        label: 'Skills',
        hint: 'Enter skills (comma separated)',
        prefixIcon: Icons.star_outline,
        maxLines: 2,
      ),
      const SizedBox(height: 32),
      Consumer<TeamProvider>(
        builder: (context, teamProvider, _) {
          return CustomButton(
            text: 'Save Changes',
            onPressed: _handleSave,
            isLoading: teamProvider.isLoading,
          );
        },
      ),
      const SizedBox(height: 16),
      TextButton(
        onPressed: () {
          setState(() {
            _isEditing = false;
            _nameController.text = widget.member.name;
            _roleController.text = widget.member.role;
            _emailController.text = widget.member.email;
            _phoneController.text = widget.member.phone;
            _skillsController.text = widget.member.skills.join(', ');
          });
        },
        child: const Text('Cancel'),
      ),
    ];
  }
}