import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../app_theme.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  Map<String, dynamic>? _data;
  bool _isLoading = true;

  final _shopNameCtr = TextEditingController();
  final _ownerNameCtr = TextEditingController();
  final _phoneCtr = TextEditingController();
  final _locationCtr = TextEditingController();
  final _tableCountCtr = TextEditingController();
  bool _editing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _shopNameCtr.dispose();
    _ownerNameCtr.dispose();
    _phoneCtr.dispose();
    _locationCtr.dispose();
    _tableCountCtr.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final data = await _authService.getRestaurantData();
    if (mounted) {
      setState(() {
        _data = data;
        _isLoading = false;
        _shopNameCtr.text = data?['shopName'] ?? '';
        _ownerNameCtr.text = data?['ownerName'] ?? '';
        _phoneCtr.text = data?['phone'] ?? '';
        _locationCtr.text = data?['location'] ?? '';
        _tableCountCtr.text = (data?['tableCount'] ?? 0).toString();
      });
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await _authService.updateRestaurantData({
      'shopName': _shopNameCtr.text.trim(),
      'ownerName': _ownerNameCtr.text.trim(),
      'phone': _phoneCtr.text.trim(),
      'location': _locationCtr.text.trim(),
      'tableCount': int.tryParse(_tableCountCtr.text.trim()) ?? 0,
    });
    setState(() {
      _saving = false;
      _editing = false;
    });
    await _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: kGrey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _authService.logout();
      if (mounted) Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: kBlack));
    }

    final email = FirebaseAuth.instance.currentUser?.email ?? '';
    final shopName = _data?['shopName'] ?? '';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Text(
            shopName,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(email, style: const TextStyle(color: kGrey, fontSize: 13)),
          const SizedBox(height: 28),

          // Info or Edit
          if (!_editing) ...[
            _InfoCard(data: _data ?? {}),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _editing = true),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('EDIT PROFILE'),
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFEEEEEE)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  TextFormField(
                    controller: _shopNameCtr,
                    decoration: const InputDecoration(
                      labelText: 'Restaurant Name',
                      prefixIcon: Icon(Icons.store_outlined, color: kGrey),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _ownerNameCtr,
                    decoration: const InputDecoration(
                      labelText: 'Owner Name',
                      prefixIcon: Icon(Icons.person_outline, color: kGrey),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _phoneCtr,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone_outlined, color: kGrey),
                      hintText: '+94 77 123 4567',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _locationCtr,
                    decoration: const InputDecoration(
                      labelText: 'Location',
                      prefixIcon: Icon(
                        Icons.location_on_outlined,
                        color: kGrey,
                      ),
                      hintText: 'e.g. Colombo 03',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _tableCountCtr,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Number of Tables',
                      prefixIcon: Icon(
                        Icons.table_restaurant_outlined,
                        color: kGrey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _editing = false),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _saving ? null : _save,
                          child: _saving
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    color: kWhite,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('SAVE'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // App info
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9F9),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFEEEEEE)),
            ),
            child: const Column(
              children: [
                _InfoRow(label: 'Application', value: 'Serwi'),
                Divider(height: 16),
                _InfoRow(label: 'Team', value: 'Team 63'),
                Divider(height: 16),
                _InfoRow(label: 'Module', value: 'PUSL2023'),
                Divider(height: 16),
                _InfoRow(label: 'Version', value: '1.0.0'),
              ],
            ),
          ),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              label: const Text('LOGOUT'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _InfoCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFEEEEEE)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          _InfoRow(label: 'Restaurant', value: data['shopName'] ?? '-'),
          const Divider(height: 16),
          _InfoRow(label: 'Owner', value: data['ownerName'] ?? '-'),
          const Divider(height: 16),
          _InfoRow(label: 'Email', value: email),
          const Divider(height: 16),
          _InfoRow(
            label: 'Phone',
            value: (data['phone']?.isNotEmpty == true) ? data['phone'] : '-',
          ),
          const Divider(height: 16),
          _InfoRow(
            label: 'Location',
            value: (data['location']?.isNotEmpty == true)
                ? data['location']
                : '-',
          ),
          const Divider(height: 16),
          _InfoRow(
            label: 'Tables',
            value: (data['tableCount'] ?? 0).toString(),
          ),
          const Divider(height: 16),
          const _InfoRow(label: 'Plan', value: 'Free'),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: kGrey, fontSize: 13)),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
      ],
    );
  }
}
