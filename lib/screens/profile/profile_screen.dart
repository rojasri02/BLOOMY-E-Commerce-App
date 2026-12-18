
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../my_orders/my_orders_screen.dart';
import '../wishlist/wishlist_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String profileName = 'Shopper';
  String profileEmail = '';
  String profilePhone = '';

  bool notificationsEnabled = true;
  List<String> savedAddresses = [];

  @override
  void initState() {
    super.initState();
    loadProfileData();
  }

  Future<void> loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      profileName = prefs.getString('profile_name') ?? 'Shopper';
      profileEmail = prefs.getString('profile_email') ?? '';
      profilePhone = prefs.getString('profile_phone') ?? '';
      notificationsEnabled =
          prefs.getBool('notifications_enabled') ?? true;
      savedAddresses = prefs.getStringList('bloomy_addresses') ?? [];
    });
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void openPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  Future<void> openEditProfile() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          name: profileName,
          email: profileEmail,
          phone: profilePhone,
        ),
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      profileName = result['name']!;
      profileEmail = result['email']!;
      profilePhone = result['phone']!;
    });

    showMessage('Profile updated successfully 💗');
  }

  Future<void> updateNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', value);

    if (!mounted) return;

    setState(() => notificationsEnabled = value);

    showMessage(
      value
          ? 'Notifications preference enabled'
          : 'Notifications preference disabled',
    );
  }

  Future<void> updateDarkMode(bool value) async {
    await context.read<ThemeProvider>().toggleTheme(value);

    if (!mounted) return;

    showMessage(
      value ? 'Dark Mode Enabled 🌙' : 'Light Mode Enabled ☀️',
    );
  }

  void openMyOrders() {
    openPage(const MyOrdersScreen());
  }

  void openWishlist() {
    openPage(const WishlistScreen());
  }

  void openAddresses() {
    openPage(
      SavedAddressesScreen(
        initialAddresses: savedAddresses,
        onAddressesChanged: (addresses) {
          if (!mounted) return;
          setState(() {
            savedAddresses = List<String>.from(addresses);
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => openPage(const AboutScreen()),
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? const [
                    Color(0xFF493746),
                    Color(0xFF343044),
                  ]
                      : const [
                    AppTheme.lightPink,
                    Color(0xFFE9DDF8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                children: [
                  Container(
                    height: 90,
                    width: 90,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.colorScheme.surface,
                        width: 4,
                      ),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      size: 55,
                      color: AppTheme.primaryPink,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Hello, $profileName! 💗',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppTheme.warmBrown,
                    ),
                  ),
                  if (profileEmail.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      profileEmail,
                      style: TextStyle(
                        color: isDark ? Colors.white70 : AppTheme.softText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  if (profilePhone.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      profilePhone,
                      style: TextStyle(
                        color: isDark ? Colors.white70 : AppTheme.softText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 15),
                  OutlinedButton(
                    onPressed: openEditProfile,
                    style: OutlinedButton.styleFrom(
                      foregroundColor:
                      isDark ? Colors.white : AppTheme.warmBrown,
                      side: const BorderSide(
                        color: AppTheme.primaryPink,
                      ),
                    ),
                    child: const Text('Edit Profile'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            sectionTitle('My Shopping'),
            profileTile(
              Icons.shopping_bag_outlined,
              'My Orders',
              'View and track your purchases',
              openMyOrders,
            ),
            profileTile(
              Icons.favorite_border_rounded,
              'My Wishlist',
              'Your saved favorite products',
              openWishlist,
            ),
            profileTile(
              Icons.location_on_outlined,
              'Saved Addresses',
              'Manage your delivery addresses',
              openAddresses,
            ),
            const SizedBox(height: 25),
            sectionTitle('Preferences'),
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    value: notificationsEnabled,
                    activeColor: AppTheme.primaryPink,
                    secondary: const Icon(
                      Icons.notifications_outlined,
                      color: AppTheme.primaryPink,
                    ),
                    title: const Text('Notifications'),
                    subtitle: const Text('Save notification preference'),
                    onChanged: updateNotifications,
                  ),
                  Divider(
                    height: 1,
                    indent: 18,
                    endIndent: 18,
                    color: theme.dividerColor,
                  ),
                  SwitchListTile(
                    value: isDark,
                    activeColor: AppTheme.primaryPink,
                    secondary: const Icon(
                      Icons.dark_mode_outlined,
                      color: AppTheme.lavender,
                    ),
                    title: const Text('Dark Mode'),
                    subtitle: const Text('Change app appearance'),
                    onChanged: updateDarkMode,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            sectionTitle('Support & Information'),
            profileTile(
              Icons.help_outline_rounded,
              'Help & Support',
              'Contact and shopping assistance',
                  () => openPage(const HelpSupportScreen()),
            ),
            profileTile(
              Icons.privacy_tip_outlined,
              'Privacy Policy',
              'How BLOOMY handles your information',
                  () => openPage(const PrivacyPolicyScreen()),
            ),
            profileTile(
              Icons.info_outline_rounded,
              'About BLOOMY',
              'Version 1.0.0',
                  () => openPage(const AboutScreen()),
            ),
            const SizedBox(height: 25),
            Center(
              child: Text(
                'Made with 💗 by BLOOMY',
                style: TextStyle(
                  color: theme.colorScheme.onSurface
                      .withValues(alpha: 0.6),
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }

  Widget profileTile(
      IconData icon,
      String title,
      String subtitle,
      VoidCallback onTap,
      ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(17),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 5,
        ),
        leading: Container(
          height: 43,
          width: 43,
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF493746)
                : AppTheme.lightPink,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: AppTheme.primaryPink),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: theme.colorScheme.onSurface
                .withValues(alpha: 0.65),
          ),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: theme.colorScheme.onSurface
              .withValues(alpha: 0.6),
        ),
        onTap: onTap,
      ),
    );
  }
}

// EDIT PROFILE SCREEN

class EditProfileScreen extends StatefulWidget {
  final String name;
  final String email;
  final String phone;

  const EditProfileScreen({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController phoneController;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.name);
    emailController = TextEditingController(text: widget.email);
    phoneController = TextEditingController(text: widget.phone);
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('profile_name', nameController.text.trim());
      await prefs.setString('profile_email', emailController.text.trim());
      await prefs.setString('profile_phone', phoneController.text.trim());

      if (!mounted) return;

      Navigator.pop(context, {
        'name': nameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
      });
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to save profile.')),
      );
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  InputDecoration decoration(String label, IconData icon) {
    final theme = Theme.of(context);

    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppTheme.primaryPink),
      filled: true,
      fillColor: theme.colorScheme.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: AppTheme.lightPink),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: AppTheme.primaryPink,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              const CircleAvatar(
                radius: 48,
                backgroundColor: AppTheme.lightPink,
                child: Icon(
                  Icons.person_rounded,
                  size: 55,
                  color: AppTheme.primaryPink,
                ),
              ),
              const SizedBox(height: 25),
              TextFormField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: decoration(
                  'Full Name',
                  Icons.person_outline,
                ),
                validator: (value) =>
                value == null || value.trim().isEmpty
                    ? 'Please enter your name'
                    : null,
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: decoration(
                  'Email Address',
                  Icons.email_outlined,
                ),
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (email.isNotEmpty &&
                      !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(email)) {
                    return 'Enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: decoration(
                  'Phone Number',
                  Icons.phone_outlined,
                ),
                validator: (value) {
                  final phone = value?.trim() ?? '';
                  if (phone.isNotEmpty &&
                      !RegExp(r'^[0-9]{10}$').hasMatch(phone)) {
                    return 'Enter a valid 10-digit phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : saveProfile,
                  icon: isSaving
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.save_outlined),
                  label: Text(isSaving ? 'Saving...' : 'Save Changes'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryPink,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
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

// SAVED ADDRESSES SCREEN

class SavedAddressesScreen extends StatefulWidget {
  final List<String> initialAddresses;
  final ValueChanged<List<String>> onAddressesChanged;

  const SavedAddressesScreen({
    super.key,
    required this.initialAddresses,
    required this.onAddressesChanged,
  });

  @override
  State<SavedAddressesScreen> createState() =>
      _SavedAddressesScreenState();
}

class _SavedAddressesScreenState extends State<SavedAddressesScreen> {
  late List<String> addresses;

  @override
  void initState() {
    super.initState();
    addresses = List<String>.from(widget.initialAddresses);
  }

  Future<void> saveAddresses() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList('bloomy_addresses', addresses);

    if (!mounted) return;

    widget.onAddressesChanged(List<String>.from(addresses));
  }

  Future<void> addAddress({int? editIndex}) async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => AddressFormScreen(
          initialAddress:
          editIndex == null ? '' : addresses[editIndex],
        ),
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      if (editIndex == null) {
        addresses.add(result);
      } else {
        addresses[editIndex] = result;
      }
    });

    await saveAddresses();
  }

  Future<void> deleteAddress(int index) async {
    setState(() {
      addresses.removeAt(index);
    });

    await saveAddresses();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Saved Addresses'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => addAddress(),
        backgroundColor: AppTheme.primaryPink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Add Address'),
      ),
      body: addresses.isEmpty
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_off_outlined,
              size: 65,
              color: AppTheme.primaryPink,
            ),
            const SizedBox(height: 12),
            const Text(
              'No saved addresses yet',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 5),
            Text(
              'Tap Add Address to save your location.',
              style: TextStyle(
                color: theme.colorScheme.onSurface
                    .withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(18),
        itemCount: addresses.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(
                Icons.location_on_outlined,
                color: AppTheme.primaryPink,
              ),
              title: Text(addresses[index]),
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    addAddress(editIndex: index);
                  } else if (value == 'delete') {
                    deleteAddress(index);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ADDRESS FORM SCREEN

class AddressFormScreen extends StatefulWidget {
  final String initialAddress;

  const AddressFormScreen({
    super.key,
    required this.initialAddress,
  });

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  late final TextEditingController addressController;

  @override
  void initState() {
    super.initState();
    addressController = TextEditingController(
      text: widget.initialAddress,
    );
  }

  @override
  void dispose() {
    addressController.dispose();
    super.dispose();
  }

  void saveAddress() {
    final address = addressController.text.trim();

    if (address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your address'),
        ),
      );
      return;
    }

    Navigator.pop(context, address);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          widget.initialAddress.isEmpty
              ? 'Add Address'
              : 'Edit Address',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Delivery Address',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter your complete address for delivery.',
              style: TextStyle(
                color: theme.colorScheme.onSurface
                    .withValues(alpha: 0.65),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: addressController,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText:
                'House No, Street, Area, City, State, Pincode',
                filled: true,
                fillColor: theme.colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: AppTheme.primaryPink,
                    width: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: saveAddress,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Address'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryPink,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// HELP & SUPPORT SCREEN

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(
            Icons.support_agent_rounded,
            size: 75,
            color: AppTheme.primaryPink,
          ),
          const SizedBox(height: 15),
          const Text(
            'How can we help you? 💗',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            'For assistance with orders, delivery, returns or account details, '
                'please use the information below.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 25),
          const Card(
            child: ListTile(
              leading: Icon(
                Icons.shopping_bag_outlined,
                color: AppTheme.primaryPink,
              ),
              title: Text('Order Support'),
              subtitle: Text(
                'Open My Orders to view your purchase details and tracking status.',
              ),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(
                Icons.person_outline,
                color: AppTheme.primaryPink,
              ),
              title: Text('Account Support'),
              subtitle: Text(
                'Use Edit Profile to update your personal information.',
              ),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(
                Icons.location_on_outlined,
                color: AppTheme.primaryPink,
              ),
              title: Text('Delivery Support'),
              subtitle: Text(
                'Manage your saved delivery addresses in your profile.',
              ),
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'BLOOMY Help Centre',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          const Text(
            'This demo app does not currently have a live customer support team.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// PRIVACY POLICY SCREEN

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  Widget policySection(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            description,
            style: const TextStyle(height: 1.5),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Icon(
                Icons.privacy_tip_rounded,
                size: 65,
                color: AppTheme.primaryPink,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'BLOOMY Privacy Policy',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'This is the privacy information for the BLOOMY demo shopping app.',
            ),
            const SizedBox(height: 25),
            policySection(
              '1. Information Stored',
              'Profile details and saved addresses are stored locally on your device using SharedPreferences.',
            ),
            policySection(
              '2. Shopping Information',
              'Cart items, wishlist items and order details may be stored locally on your device.',
            ),
            policySection(
              '3. Product Data',
              'Product information may be retrieved from the DummyJSON demonstration API.',
            ),
            policySection(
              '4. Payments',
              'This demo app does not process real online payments or store bank card details.',
            ),
            policySection(
              '5. Data Sharing',
              'This demo does not provide a user account backend or cloud profile synchronisation.',
            ),
            policySection(
              '6. Data Control',
              'Uninstalling the app or clearing its data may remove locally stored information.',
            ),
            const SizedBox(height: 10),
            const Text(
              'BLOOMY Shopping App • Version 1.0.0',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// ABOUT BLOOMY SCREEN

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('About BLOOMY')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              Container(
                height: 110,
                width: 110,
                decoration: BoxDecoration(
                  color: AppTheme.lightPink,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(
                  Icons.shopping_bag_rounded,
                  size: 65,
                  color: AppTheme.primaryPink,
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'BLOOMY',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Shop cute. Shop smart. Shop happy. 💗',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 25),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'About Our App',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'BLOOMY is a cute and aesthetic shopping application '
                            'built with Flutter. Explore products, search categories, '
                            'save favourites, manage your cart and view your orders.',
                        textAlign: TextAlign.center,
                        style: TextStyle(height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Version 1.0.0',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
              const Text('Made with 💗 using Flutter'),
            ],
          ),
        ),
      ),
    );
  }
}
