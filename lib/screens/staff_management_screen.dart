import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../app_strings.dart';

class StaffManagementScreen extends StatelessWidget {
  const StaffManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: clinicQUrdu,
      builder: (context, urdu, _) {
        final s = AppStrings(urdu);
        return Scaffold(
          appBar: AppBar(title: Text(s.manageStaff)),
          body: SafeArea(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('staff')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text(s.somethingWrong));
                }
                final List<QueryDocumentSnapshot<Map<String, dynamic>>>
                    staff = List<
                        QueryDocumentSnapshot<Map<String, dynamic>>>.from(
                  snapshot.data?.docs ??
                      <QueryDocumentSnapshot<Map<String, dynamic>>>[],
                );
                staff.sort((a, b) {
                  final aRole = (a.data()['role'] ?? '').toString();
                  final bRole = (b.data()['role'] ?? '').toString();
                  final roleCompare = _roleOrder(aRole).compareTo(
                    _roleOrder(bRole),
                  );
                  if (roleCompare != 0) return roleCompare;
                  return (a.data()['name'] ?? '')
                      .toString()
                      .compareTo((b.data()['name'] ?? '').toString());
                });

                return ListView(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
                  children: [
                    Text(
                      s.staffMembers,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.newStaffNote,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (staff.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border:
                              Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Text(s.noStaffFound),
                      ),
                    for (final doc in staff) ...[
                      _StaffCard(strings: s, doc: doc),
                      const SizedBox(height: 14),
                    ],
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  int _roleOrder(String role) {
    switch (role) {
      case 'Admin':
        return 0;
      case 'Doctor':
        return 1;
      case 'Receptionist':
        return 2;
      default:
        return 3;
    }
  }
}

class _StaffCard extends StatelessWidget {
  final AppStrings strings;
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;

  const _StaffCard({required this.strings, required this.doc});

  @override
  Widget build(BuildContext context) {
    final data = doc.data();
    final name = (data['name'] ?? '').toString();
    final email = (data['email'] ?? '').toString();
    final role = (data['role'] ?? '').toString();
    final doctorId = (data['doctorId'] ?? '').toString();
    final color = _roleColor(role);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => _openEditor(context),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 29,
                backgroundColor: color.withValues(alpha: 0.13),
                child: Icon(_roleIcon(role), color: color, size: 30),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? email : name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: const TextStyle(color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _Chip(label: role, color: color),
                        if (role == 'Doctor')
                          _Chip(
                            label: doctorId.isEmpty
                                ? strings.noDoctorProfile
                                : strings.linkedDoctorProfile,
                            color: const Color(0xFF7C3AED),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.edit_rounded,
                color: Color(0xFF94A3B8),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openEditor(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EditStaffSheet(strings: strings, doc: doc),
    );
  }

  Color _roleColor(String role) {
    switch (role) {
      case 'Admin':
        return const Color(0xFF92400E);
      case 'Doctor':
        return const Color(0xFF7C3AED);
      default:
        return const Color(0xFF0E7C86);
    }
  }

  IconData _roleIcon(String role) {
    switch (role) {
      case 'Admin':
        return Icons.admin_panel_settings_rounded;
      case 'Doctor':
        return Icons.medical_services_rounded;
      default:
        return Icons.support_agent_rounded;
    }
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;

  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _EditStaffSheet extends StatefulWidget {
  final AppStrings strings;
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;

  const _EditStaffSheet({required this.strings, required this.doc});

  @override
  State<_EditStaffSheet> createState() => _EditStaffSheetState();
}

class _EditStaffSheetState extends State<_EditStaffSheet> {
  late final TextEditingController _nameController;
  late String _role;
  String? _doctorId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final data = widget.doc.data();
    _nameController = TextEditingController(
      text: (data['name'] ?? '').toString(),
    );
    final role = (data['role'] ?? 'Receptionist').toString();
    _role = <String>['Receptionist', 'Doctor', 'Admin'].contains(role)
        ? role
        : 'Receptionist';
    final doctorId = (data['doctorId'] ?? '').toString();
    _doctorId = doctorId.isEmpty ? null : doctorId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final s = widget.strings;
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    if (currentUid == widget.doc.id && _role != 'Admin') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.cannotChangeOwnRole)),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance
          .collection('staff')
          .doc(widget.doc.id)
          .update({
        'name': name,
        'role': _role,
        'doctorId': _role == 'Doctor' ? (_doctorId ?? '') : '',
      });
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.staffUpdated)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.somethingWrong)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(22, 4, 22, 22 + bottom),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s.editStaff,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: s.staffName,
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _role,
                decoration: InputDecoration(
                  labelText: s.role,
                  prefixIcon: const Icon(Icons.badge_outlined),
                ),
                items: const <DropdownMenuItem<String>>[
                  DropdownMenuItem(
                    value: 'Receptionist',
                    child: Text('Receptionist'),
                  ),
                  DropdownMenuItem(value: 'Doctor', child: Text('Doctor')),
                  DropdownMenuItem(value: 'Admin', child: Text('Admin')),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _role = value);
                },
              ),
              if (_role == 'Doctor') ...[
                const SizedBox(height: 14),
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('doctors')
                      .snapshots(),
                  builder: (context, snapshot) {
                    final List<QueryDocumentSnapshot<Map<String, dynamic>>>
                        doctors = List<
                            QueryDocumentSnapshot<
                                Map<String, dynamic>>>.from(
                      snapshot.data?.docs ??
                          <QueryDocumentSnapshot<Map<String, dynamic>>>[],
                    );
                    doctors.sort((a, b) {
                      return (a.data()['name'] ?? '')
                          .toString()
                          .compareTo((b.data()['name'] ?? '').toString());
                    });
                    final validDoctorId = doctors.any(
                      (doc) => doc.id == _doctorId,
                    )
                        ? _doctorId
                        : null;
                    return DropdownButtonFormField<String?>(
                      initialValue: validDoctorId,
                      decoration: InputDecoration(
                        labelText: s.linkedDoctorProfile,
                        prefixIcon:
                            const Icon(Icons.medical_services_outlined),
                      ),
                      items: <DropdownMenuItem<String?>>[
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(s.noDoctorProfile),
                        ),
                        for (final doctor in doctors)
                          DropdownMenuItem<String?>(
                            value: doctor.id,
                            child: Text(
                              '${doctor.data()['name'] ?? ''} • ${doctor.data()['room'] ?? ''}',
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        setState(() => _doctorId = value);
                      },
                    );
                  },
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(s.saveChanges),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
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
