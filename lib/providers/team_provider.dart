import 'package:flutter/material.dart';
import '../models/team_member_model.dart';
import '../data/static_data.dart';

class TeamProvider extends ChangeNotifier {
  List<TeamMemberModel> _members = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String? _roleFilter;

  List<TeamMemberModel> get members => _filteredMembers;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String? get roleFilter => _roleFilter;

  List<TeamMemberModel> get _filteredMembers {
    return _members.where((member) {
      final matchesSearch = _searchQuery.isEmpty ||
          member.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          member.role.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          member.skills.any((s) => s.toLowerCase().contains(_searchQuery.toLowerCase()));

      final matchesRole = _roleFilter == null || member.role == _roleFilter;

      return matchesSearch && matchesRole;
    }).toList();
  }

  List<String> get uniqueRoles {
    return _members.map((m) => m.role).toSet().toList();
  }

  Future<void> loadMembers() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _members = List.from(StaticData.teamMembers);
    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setRoleFilter(String? role) {
    _roleFilter = role;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _roleFilter = null;
    notifyListeners();
  }

  Future<void> updateMember(TeamMemberModel member) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final index = _members.indexWhere((m) => m.id == member.id);
    if (index != -1) {
      _members[index] = member;
      final staticIndex = StaticData.teamMembers.indexWhere((m) => m.id == member.id);
      if (staticIndex != -1) {
        StaticData.teamMembers[staticIndex] = member;
      }
    }
    _isLoading = false;
    notifyListeners();
  }

  TeamMemberModel? getMemberById(String id) {
    try {
      return _members.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }
}