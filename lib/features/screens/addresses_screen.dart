import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_shell.dart';

import '../../models/saved_address.dart';
import '../../services/addresses_service.dart';

/// "My Addresses": saved delivery addresses with add / edit / delete
/// and a default used to prefill checkout.
class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  void _openForm(BuildContext context, [SavedAddress? address]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddressFormScreen(address: address)),
    );
  }

  void _confirmDelete(BuildContext context, SavedAddress address) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete address?'),
          content: Text(
            '"${address.label}" (${address.summary}) will be removed '
            'from your saved addresses.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                await AddressesService.delete(address.id);
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('"${address.label}" deleted')),
                );
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: energyOrange),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'My Addresses',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ValueListenableBuilder<List<SavedAddress>>(
            valueListenable: AddressesService.addresses,
            builder: (context, addresses, _) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  if (addresses.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 48,
                            color: energyOrange,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'No saved addresses yet',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: deepNavy,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Save your home or work address and checkout '
                            'will fill it in for you.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    )
                  else
                    for (final address in addresses)
                      _AddressCard(
                        address: address,
                        onEdit: () => _openForm(context, address),
                        onDelete: () => _confirmDelete(context, address),
                        onSetDefault: () async {
                          await AddressesService.setDefault(address.id);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '"${address.label}" is now your '
                                'default address',
                              ),
                            ),
                          );
                        },
                      ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () => _openForm(context),
                      icon: const Icon(Icons.add_location_alt_outlined),
                      label: const Text(
                        'Add New Address',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: energyOrange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final SavedAddress address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSetDefault;

  const _AddressCard({
    required this.address,
    required this.onEdit,
    required this.onDelete,
    required this.onSetDefault,
  });

  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: address.isDefault ? ecoGreen : Colors.grey.shade200,
          width: address.isDefault ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: energyOrange),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  address.label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: deepNavy,
                  ),
                ),
              ),
              if (address.isDefault)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: ecoGreen.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Default',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: ecoGreen,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            address.name,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: deepNavy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${address.summary}\n${address.phone}',
            style: const TextStyle(color: Colors.black54, height: 1.4),
          ),
          const Divider(height: 22),
          Wrap(
            spacing: 4,
            children: [
              if (!address.isDefault)
                TextButton.icon(
                  onPressed: onSetDefault,
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: const Text('Set as Default'),
                  style: TextButton.styleFrom(foregroundColor: ecoGreen),
                ),
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit'),
                style: TextButton.styleFrom(foregroundColor: deepNavy),
              ),
              TextButton.icon(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Delete'),
                style: TextButton.styleFrom(foregroundColor: energyOrange),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Add or edit one saved address.
class AddressFormScreen extends StatefulWidget {
  final SavedAddress? address;

  const AddressFormScreen({super.key, this.address});

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelController;
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late bool _isDefault;
  bool _saving = false;

  bool get _isEditing => widget.address != null;

  @override
  void initState() {
    super.initState();
    final address = widget.address;
    _labelController = TextEditingController(text: address?.label ?? 'Home');
    _nameController = TextEditingController(text: address?.name ?? '');
    _phoneController = TextEditingController(text: address?.phone ?? '');
    _addressController = TextEditingController(text: address?.address ?? '');
    _cityController = TextEditingController(text: address?.city ?? '');
    _isDefault = address?.isDefault ?? AddressesService.addresses.value.isEmpty;
  }

  @override
  void dispose() {
    _labelController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    if (_isEditing) {
      await AddressesService.update(
        widget.address!.copyWith(
          label: _labelController.text.trim(),
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          address: _addressController.text.trim(),
          city: _cityController.text.trim(),
          isDefault: _isDefault,
        ),
      );
    } else {
      await AddressesService.add(
        label: _labelController.text,
        name: _nameController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        city: _cityController.text,
        isDefault: _isDefault,
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_isEditing ? 'Address updated' : 'Address saved')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: _isEditing ? 'Edit Address' : 'Add Address',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                TextFormField(
                  controller: _labelController,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    label: 'Label',
                    hint: 'Home, Work...',
                    icon: Icons.bookmark_border,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Give this address a label, e.g. Home';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    label: 'Full Name',
                    hint: 'Enter your full name',
                    icon: Icons.person_outline,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 3) {
                      return 'Please enter your full name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                  ],
                  decoration: _inputDecoration(
                    label: 'Phone Number',
                    hint: '01xxxxxxxxx',
                    icon: Icons.phone_outlined,
                  ),
                  validator: (value) {
                    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
                    final normalized =
                        digits.startsWith('20') && digits.length == 12
                            ? '0${digits.substring(2)}'
                            : digits;
                    if (!RegExp(r'^01[0125]\d{8}$').hasMatch(normalized)) {
                      return 'Enter an Egyptian mobile number (01xxxxxxxxx)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _addressController,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    label: 'Address',
                    hint: 'Street, building, apartment',
                    icon: Icons.home_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 5) {
                      return 'Please enter your address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _cityController,
                  textInputAction: TextInputAction.done,
                  decoration: _inputDecoration(
                    label: 'City',
                    hint: 'Enter your city',
                    icon: Icons.location_city_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your city';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Set as default address',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: deepNavy,
                    ),
                  ),
                  subtitle: const Text(
                    'Used to fill in checkout automatically',
                  ),
                  activeColor: ecoGreen,
                  value: _isDefault,
                  onChanged: (value) => setState(() => _isDefault = value),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: energyOrange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _isEditing ? 'Save Changes' : 'Save Address',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: deepNavy),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: energyOrange, width: 1.5),
      ),
    );
  }
}
