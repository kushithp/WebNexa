import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:webnexa_mobile/core/providers.dart';
import 'package:webnexa_mobile/core/models/organization.dart';

class WebsiteScreen extends ConsumerWidget {
  const WebsiteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orgId = ref.watch(orgIdProvider);
    final demoMode = ref.watch(demoModeProvider);
    final mockOrgsAsync = ref.read(mockOrganizationsProvider);
    final mockOrgs = mockOrgsAsync.value ?? [];
    final demoOrg = demoMode ? mockOrgs.first : null;
    final effectiveOrgId = demoMode ? demoOrg?.id : orgId;

    if (effectiveOrgId == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F7FB),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF101D36)),
            onPressed: () => context.pop(),
          ),
          title: const Text(
            'Website Settings',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF101D36),
            ),
          ),
        ),
        body: _buildEmptyState('No organization selected', Icons.web_outlined),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF101D36)),
          onPressed: () => context.pop(),
        ),
        title: Row(
          children: [
            const Text(
              'Website Settings',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF101D36),
              ),
            ),
            if (demoMode) ...[
              const SizedBox(width: 10),
              _buildDemoBadge(),
            ],
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton.icon(
              onPressed: () {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(demoMode ? 'Demo mode: Changes not persisted' : 'Website settings saved'),
                    backgroundColor: demoMode ? Colors.orange : const Color(0xFF101D36),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );
              },
              icon: const Icon(Icons.save_rounded, size: 18),
              label: const Text('Save', style: TextStyle(fontWeight: FontWeight.w600)),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF4263EB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (demoMode) _buildDemoBanner(demoOrg),
            _buildBrandingSection(context, ref, demoMode, demoOrg),
            const SizedBox(height: 24),
            _buildColorSchemeSection(context, ref, demoMode),
            const SizedBox(height: 24),
            _buildFontSection(context, ref, demoMode),
            const SizedBox(height: 24),
            _buildContentSettingsSection(context, ref, demoMode),
            const SizedBox(height: 24),
            _buildPreviewSection(context, demoMode, demoOrg),
          ],
        ),
      ),
    );
  }

  Widget _buildDemoBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF4263EB).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF4263EB).withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Color(0xFF4263EB),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'DEMO MODE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF4263EB),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDemoBanner(Organization? demoOrg) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF4263EB).withOpacity(0.1),
            const Color(0xFFA5B4FC).withOpacity(0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFA5B4FC).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF4263EB).withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.info_outline_rounded, color: Color(0xFF4263EB), size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Demo Mode Active',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF101D36),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Previewing ${demoOrg?.businessName ?? 'Pizza Palace'}\'s website settings. Changes are not persisted.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandingSection(BuildContext context, WidgetRef ref, bool demoMode, Organization? demoOrg) {
    final siteName = demoMode ? (demoOrg?.businessName ?? 'Pizza Palace') : '';
    final siteDescription = demoMode ? (demoOrg?.description ?? 'Best pizza in town') : '';
    final logoUrl = demoMode ? (demoOrg?.logoUrl ?? '') : '';

    return _SectionCard(
      title: 'Branding',
      icon: Icons.palette_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTextField(
            label: 'Site Name',
            hint: 'e.g., My Business',
            initialValue: siteName,
            enabled: !demoMode,
            icon: Icons.storefront_rounded,
            validator: (value) => (value == null || value.trim().isEmpty) ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Site Description',
            hint: 'e.g., Premium restaurant since 2020',
            initialValue: siteDescription,
            enabled: !demoMode,
            icon: Icons.description_rounded,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Logo URL',
            hint: 'Enter logo image URL (https://...)',
            initialValue: logoUrl,
            enabled: !demoMode,
            icon: Icons.image_rounded,
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: 20),
          _buildCurrentThemeDisplay(demoOrg),
        ],
      ),
    );
  }

  Widget _buildCurrentThemeDisplay(Organization? demoOrg) {
    // Using default theme color since Organization model doesn't have themeColor field
    final themeColor = 'midnight_navy';
    final themeColorHex = _getThemeColorHex(themeColor);
    final themeColorName = _getThemeColorName(themeColor);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFA5B4FC).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: themeColorHex,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getThemeIcon(themeColor),
              color: themeColorHex.computeLuminance() > 0.5 ? const Color(0xFF101D36) : Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Theme',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  themeColorName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF101D36),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF4263EB).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF4263EB).withOpacity(0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF4263EB),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Active',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4263EB),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorSchemeSection(BuildContext context, WidgetRef ref, bool demoMode) {
    final colors = [
      _ColorInfo(
        name: 'Midnight Navy',
        hex: '#101D36',
        color: const Color(0xFF101D36),
        icon: Icons.nightlight_round,
        description: 'Primary brand color',
        isPrimary: true,
      ),
      _ColorInfo(
        name: 'Electric Blue',
        hex: '#4263EB',
        color: const Color(0xFF4263EB),
        icon: Icons.bolt_rounded,
        description: 'Action & accent color',
        isPrimary: false,
      ),
      _ColorInfo(
        name: 'Soft Indigo',
        hex: '#A5B4FC',
        color: const Color(0xFFA5B4FC),
        icon: Icons.color_lens_rounded,
        description: 'Secondary / hover states',
        isPrimary: false,
      ),
      _ColorInfo(
        name: 'Cloud White',
        hex: '#F5F7FB',
        color: const Color(0xFFF5F7FB),
        icon: Icons.cloud_rounded,
        description: 'Background & surfaces',
        isPrimary: false,
      ),
    ];

    return _SectionCard(
      title: 'Color Scheme',
      icon: Icons.palette_outlined,
      child: Column(
        children: colors.map((colorInfo) => _buildColorTile(colorInfo, demoMode)).toList(),
      ),
    );
  }

  Widget _buildColorTile(_ColorInfo colorInfo, bool demoMode) {
    final isLight = colorInfo.color.computeLuminance() > 0.5;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFA5B4FC).withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colorInfo.color,
              borderRadius: BorderRadius.circular(10),
              border: isLight ? Border.all(color: const Color(0xFFA5B4FC).withOpacity(0.3)) : null,
            ),
            child: colorInfo.isPrimary
                ? Center(
                    child: Icon(
                      Icons.star_rounded,
                      color: isLight ? const Color(0xFF101D36) : Colors.white,
                      size: 20,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      colorInfo.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF101D36),
                      ),
                    ),
                    if (colorInfo.isPrimary) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4263EB).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'PRIMARY',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF4263EB),
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  colorInfo.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  colorInfo.hex,
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          if (!demoMode)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.copy_rounded,
                size: 20,
                color: Colors.grey.shade600,
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.lock_outline_rounded,
                size: 20,
                color: Colors.grey.shade400,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFontSection(BuildContext context, WidgetRef ref, bool demoMode) {
    return _SectionCard(
      title: 'Typography',
      icon: Icons.text_fields_rounded,
      child: Column(
        children: [
          _buildDropdownField(
            label: 'Primary Font',
            hint: 'Select primary font',
            value: 'Inter',
            items: const [
              DropdownMenuItem(value: 'Inter', child: Text('Inter')),
              DropdownMenuItem(value: 'Manrope', child: Text('Manrope')),
            ],
            enabled: !demoMode,
            icon: Icons.font_download_rounded,
          ),
          const SizedBox(height: 16),
          _buildDropdownField(
            label: 'Heading Font',
            hint: 'Select heading font',
            value: 'Inter',
            items: const [
              DropdownMenuItem(value: 'Inter', child: Text('Inter')),
              DropdownMenuItem(value: 'Manrope', child: Text('Manrope')),
              DropdownMenuItem(value: 'Poppins', child: Text('Poppins')),
            ],
            enabled: !demoMode,
            icon: Icons.title_rounded,
          ),
          const SizedBox(height: 16),
          _buildSliderField(
            label: 'Base Font Size',
            value: 16.0,
            min: 12.0,
            max: 20.0,
            divisions: 8,
            enabled: !demoMode,
            icon: Icons.format_size_rounded,
            valueSuffix: 'px',
          ),
          const SizedBox(height: 16),
          _buildFontPreview(),
        ],
      ),
    );
  }

  Widget _buildFontPreview() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFA5B4FC).withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preview',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Website Title',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF101D36),
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Welcome to our website. This is a sample paragraph showing how your content will look with the selected typography settings.',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: Colors.grey.shade700,
              fontFamily: 'Inter',
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF4263EB),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Call to Action Button',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontFamily: 'Inter',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentSettingsSection(BuildContext context, WidgetRef ref, bool demoMode) {
    return _SectionCard(
      title: 'Content Settings',
      icon: Icons.settings_rounded,
      child: Column(
        children: [
          _buildSwitchTile(
            title: 'Enable Blog',
            subtitle: 'Add a blog section to your website',
            value: true,
            enabled: !demoMode,
            icon: Icons.article_rounded,
          ),
          const Divider(height: 24, color: Color(0xFFA5B4FC)),
          _buildSwitchTile(
            title: 'Enable Newsletter',
            subtitle: 'Collect email subscriptions from visitors',
            value: true,
            enabled: !demoMode,
            icon: Icons.email_rounded,
          ),
          const Divider(height: 24, color: Color(0xFFA5B4FC)),
          _buildSwitchTile(
            title: 'Show Social Links',
            subtitle: 'Display social media links in footer',
            value: false,
            enabled: !demoMode,
            icon: Icons.share_rounded,
          ),
          const Divider(height: 24, color: Color(0xFFA5B4FC)),
          _buildSwitchTile(
            title: 'Enable Dark Mode Toggle',
            subtitle: 'Allow visitors to switch between light/dark themes',
            value: true,
            enabled: !demoMode,
            icon: Icons.dark_mode_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required bool enabled,
    required IconData icon,
  }) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: value
                ? const Color(0xFF4263EB).withOpacity(0.1)
                : const Color(0xFFA5B4FC).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: value ? const Color(0xFF4263EB) : Colors.grey.shade500,
            size: 22,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: enabled ? const Color(0xFF101D36) : Colors.grey.shade400,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: enabled ? Colors.grey.shade600 : Colors.grey.shade400,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: enabled ? (val) {} : null,
          activeColor: const Color(0xFF4263EB),
          activeTrackColor: const Color(0xFF4263EB).withOpacity(0.3),
          inactiveThumbColor: Colors.grey.shade400,
          inactiveTrackColor: Colors.grey.shade300,
        ),
      ],
    );
  }

  Widget _buildPreviewSection(BuildContext context, bool demoMode, Organization? demoOrg) {
    final businessName = demoOrg?.businessName ?? 'Pizza Palace';

    return _SectionCard(
      title: 'Live Preview',
      icon: Icons.preview_rounded,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFF5F7FB),
                  Colors.white,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFA5B4FC).withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4263EB), Color(0xFF5A7CF0)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            businessName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF101D36),
                            ),
                          ),
                          Text(
                            'yourdomain.webnexa.app',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4263EB).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF4263EB).withOpacity(0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF4263EB),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            demoMode ? 'Demo' : 'Live',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF4263EB),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Divider(color: const Color(0xFFA5B4FC).withOpacity(0.2), thickness: 1),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _buildPreviewAction(
                        icon: Icons.open_in_new_rounded,
                        label: 'Open Website',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(demoMode
                                  ? 'Demo mode: Opening preview for $businessName'
                                  : 'Opening live website...'),
                              backgroundColor: const Color(0xFF101D36),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildPreviewAction(
                        icon: Icons.qr_code_rounded,
                        label: 'QR Code',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('QR code generation coming soon'),
                              backgroundColor: const Color(0xFF101D36),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildPreviewAction(
                        icon: Icons.share_rounded,
                        label: 'Share',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Share options coming soon'),
                              backgroundColor: const Color(0xFF101D36),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF4263EB).withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF4263EB).withOpacity(0.15)),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF4263EB), size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF4263EB),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    String? initialValue,
    required bool enabled,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      initialValue: initialValue,
      enabled: enabled,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFF4263EB)),
        filled: true,
        fillColor: enabled ? Colors.white : const Color(0xFFF5F7FB),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: const Color(0xFFA5B4FC).withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: const Color(0xFFA5B4FC).withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF4263EB), width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: const Color(0xFFA5B4FC).withOpacity(0.2)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: TextStyle(
          color: enabled ? Colors.grey.shade600 : Colors.grey.shade400,
        ),
        hintStyle: TextStyle(color: Colors.grey.shade400),
      ),
      style: TextStyle(
        color: enabled ? const Color(0xFF101D36) : Colors.grey.shade500,
        fontSize: 15,
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String hint,
    required String value,
    required List<DropdownMenuItem<String>> items,
    required bool enabled,
    required IconData icon,
  }) {
    return IgnorePointer(
      ignoring: !enabled,
      child: DropdownButtonFormField<String>(
        value: value,
        items: items,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFF4263EB)),
          filled: true,
          fillColor: enabled ? Colors.white : const Color(0xFFF5F7FB),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: const Color(0xFFA5B4FC).withOpacity(0.3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: const Color(0xFFA5B4FC).withOpacity(0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF4263EB), width: 2),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: const Color(0xFFA5B4FC).withOpacity(0.2)),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          labelStyle: TextStyle(
            color: enabled ? Colors.grey.shade600 : Colors.grey.shade400,
          ),
        ),
        style: TextStyle(
          color: enabled ? const Color(0xFF101D36) : Colors.grey.shade500,
          fontSize: 15,
        ),
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(12),
        onChanged: enabled ? (String? newValue) {
          // Handle font selection
        } : null,
      ),
    );
  }

  Widget _buildSliderField({
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required bool enabled,
    required IconData icon,
    required String valueSuffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: const Color(0xFF4263EB), size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: enabled ? const Color(0xFF101D36) : Colors.grey.shade400,
                ),
              ),
            ),
            Text(
              '${value.toInt()}$valueSuffix',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4263EB),
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: const Color(0xFF4263EB),
          inactiveColor: const Color(0xFFA5B4FC).withOpacity(0.3),
          thumbColor: const Color(0xFF4263EB),
          onChanged: enabled ? (val) {} : null,
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFA5B4FC).withOpacity(0.2),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Icon(icon, size: 40, color: const Color(0xFFA5B4FC)),
            ),
            const SizedBox(height: 24),
            Text(
              message,
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Color _getThemeColorHex(String themeColor) {
    switch (themeColor) {
      case 'midnight_navy':
        return const Color(0xFF101D36);
      case 'electric_blue':
        return const Color(0xFF4263EB);
      case 'soft_indigo':
        return const Color(0xFFA5B4FC);
      case 'cloud_white':
        return const Color(0xFFF5F7FB);
      default:
        return const Color(0xFF101D36);
    }
  }

  String _getThemeColorName(String themeColor) {
    switch (themeColor) {
      case 'midnight_navy':
        return 'Midnight Navy';
      case 'electric_blue':
        return 'Electric Blue';
      case 'soft_indigo':
        return 'Soft Indigo';
      case 'cloud_white':
        return 'Cloud White';
      default:
        return 'Midnight Navy';
    }
  }

  IconData _getThemeIcon(String themeColor) {
    switch (themeColor) {
      case 'midnight_navy':
        return Icons.nightlight_round;
      case 'electric_blue':
        return Icons.bolt_rounded;
      case 'soft_indigo':
        return Icons.color_lens_rounded;
      case 'cloud_white':
        return Icons.cloud_rounded;
      default:
        return Icons.palette_rounded;
    }
  }
}

class _ColorInfo {
  final String name;
  final String hex;
  final Color color;
  final IconData icon;
  final String description;
  final bool isPrimary;

  const _ColorInfo({
    required this.name,
    required this.hex,
    required this.color,
    required this.icon,
    required this.description,
    required this.isPrimary,
  });
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4263EB).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: const Color(0xFF4263EB), size: 18),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF101D36),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}