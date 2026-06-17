import 'package:flutter/material.dart';

import 'account/account_store.dart';
import 'account/edit_profile_screen.dart';
import 'account/payment_methods_screen.dart';
import 'account/privacy_security_screen.dart';
import 'account/saved_addresses_screen.dart';
import 'auth_screen.dart';
import 'artisan_requests_screen.dart';
import 'onboarding_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: accountStore,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('حسابي'),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _AccountHeader(
                isAuthenticated: accountStore.isAuthenticated,
                name: accountStore.name,
                email: accountStore.email,
                roleLabel: accountStore.roleLabel,
                roleDescription: accountStore.roleDescription,
                specialty: accountStore.specialty,
                onLogin: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AuthScreen(initialMode: AuthMode.login),
                  ),
                ),
                onSignup: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AuthScreen(initialMode: AuthMode.signup),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (accountStore.isAuthenticated) ...[
                _RoleSwitcher(
                  selectedRole: accountStore.role,
                  onChanged: accountStore.switchRole,
                ),
                const SizedBox(height: 16),
                if (accountStore.role == AccountRole.artisan)
                  _AccountTile(
                    icon: Icons.assignment_outlined,
                    title: 'طلبات العملاء',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ArtisanRequestsScreen(),
                      ),
                    ),
                  ),
                _AccountTile(
                  icon: Icons.person_outline,
                  title: 'تعديل الملف الشخصي',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                  ),
                ),
                _AccountTile(
                  icon: Icons.location_on_outlined,
                  title: 'العناوين المحفوظة',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SavedAddressesScreen()),
                  ),
                ),
                _AccountTile(
                  icon: Icons.credit_card_outlined,
                  title: 'طرق الدفع',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PaymentMethodsScreen()),
                  ),
                ),
                _AccountTile(
                  icon: Icons.lock_outline,
                  title: 'الخصوصية والأمان',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PrivacySecurityScreen()),
                  ),
                ),
              ] else ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'بعد تسجيل الدخول ستظهر ملفاتك والعناوين وطرق الدفع.',
                        style: TextStyle(color: Colors.grey.shade700, height: 1.5),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AuthScreen(
                                    initialMode: AuthMode.login,
                                  ),
                                ),
                              ),
                              child: const Text('تسجيل الدخول'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AuthScreen(
                                    initialMode: AuthMode.signup,
                                  ),
                                ),
                              ),
                              child: const Text('إنشاء حساب'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              _AccountTile(
                icon: Icons.support_agent_outlined,
                title: 'الدعم والمساعدة',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('راسلنا على support@sana3a.app'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: accountStore.isAuthenticated
                    ? () {
                        accountStore.signOut();
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                          (route) => false,
                        );
                      }
                    : () => Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                          (route) => false,
                        ),
                icon: const Icon(Icons.logout),
                label: Text(accountStore.isAuthenticated ? 'تسجيل الخروج' : 'العودة للبداية'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AccountHeader extends StatelessWidget {
  final bool isAuthenticated;
  final String name;
  final String email;
  final String roleLabel;
  final String roleDescription;
  final String specialty;
  final VoidCallback onLogin;
  final VoidCallback onSignup;

  const _AccountHeader({
    required this.isAuthenticated,
    required this.name,
    required this.email,
    required this.roleLabel,
    required this.roleDescription,
    required this.specialty,
    required this.onLogin,
    required this.onSignup,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: isAuthenticated
          ? Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  child: Icon(Icons.person, size: 30),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(email),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(label: Text(roleLabel)),
                          if (specialty.trim().isNotEmpty && roleLabel == 'حساب صنايعي')
                            Chip(label: Text('التخصص: $specialty')),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        roleDescription,
                        style: TextStyle(color: Colors.grey.shade700, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.lock_outline, color: Colors.blue.shade700),
                ),
                const SizedBox(height: 12),
                const Text(
                  'سجّل دخولك لعرض حسابك',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 6),
                Text(
                  'يمكنك إنشاء حساب مستخدم أو حساب صنايعي ثم متابعة الحجوزات والعناوين وطرق الدفع.',
                  style: TextStyle(color: Colors.grey.shade700, height: 1.5),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: onLogin,
                        child: const Text('تسجيل الدخول'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onSignup,
                        child: const Text('إنشاء حساب'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _RoleSwitcher extends StatelessWidget {
  final AccountRole selectedRole;
  final ValueChanged<AccountRole> onChanged;

  const _RoleSwitcher({
    required this.selectedRole,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'نوع الحساب الحالي',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ChoiceChip(
                label: const Text('مستخدم'),
                selected: selectedRole == AccountRole.user,
                onSelected: (_) => onChanged(AccountRole.user),
              ),
              ChoiceChip(
                label: const Text('صنايعي'),
                selected: selectedRole == AccountRole.artisan,
                onSelected: (_) => onChanged(AccountRole.artisan),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _AccountTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_left),
      ),
    );
  }
}
