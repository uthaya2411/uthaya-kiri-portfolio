import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/portfolio_tokens.dart';
import '../../viewmodels/contact_inquiry_viewmodel.dart';
import '../../viewmodels/portfolio_content_viewmodel.dart';
import '../common/brand_icons.dart';
import '../modals/interactive_dialogs.dart';

/// Bottom inquiries, WhatsApp composer & footer links driven by Riverpod MVVM.
class ContactSection extends ConsumerStatefulWidget {
  const ContactSection({
    super.key,
    required this.u,
    required this.isMobile,
    required this.onBackToTop,
  });

  final double u;
  final bool isMobile;
  final VoidCallback onBackToTop;

  @override
  ConsumerState<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends ConsumerState<ContactSection> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _briefController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _briefController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.u;
    final profile = ref.watch(portfolioProfileProvider);
    final actions = ref.read(portfolioActionsProvider.notifier);

    return ColoredBox(
      color: PortfolioColors.pureBlack,
      child: Column(
        children: [
          Container(
            height: 1,
            color: PortfolioColors.burgundy.withValues(alpha: 0.55),
          ),
          Center(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                widget.isMobile ? 16 * u : 0,
                (widget.isMobile ? 64 : 110) * u,
                widget.isMobile ? 16 * u : 0,
                PortfolioScale.isCompactNav(MediaQuery.sizeOf(context).width)
                    ? (widget.isMobile ? 112 * u : 148 * u)
                    : 80 * u,
              ),
              child: SizedBox(
                width: widget.isMobile ? double.infinity : 1276 * u,
                child: Column(
                  children: [
                    if (widget.isMobile)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLeftColumn(u),
                          SizedBox(height: 32 * u),
                          _buildInquiryForm(u),
                        ],
                      )
                    else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: _buildLeftColumn(u)),
                          SizedBox(width: 64 * u),
                          Expanded(flex: 6, child: _buildInquiryForm(u)),
                        ],
                      ),
                    SizedBox(height: (widget.isMobile ? 56 : 96) * u),
                    Container(
                      height: 1,
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                    SizedBox(height: 24 * u),
                    Wrap(
                      spacing: 16 * u,
                      runSpacing: 12 * u,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${profile.name.toUpperCase()} · ${profile.location.toUpperCase()}',
                          style: PortfolioType.archivo(
                            size: (widget.isMobile ? 10.5 : 12.5) * u,
                            weight: 600,
                            width: 110,
                            color: PortfolioColors.statementGrey,
                          ),
                        ),
                        Wrap(
                          spacing: 18 * u,
                          runSpacing: 8 * u,
                          children: [
                            _FooterLink(
                              u: u,
                              brandKind: SocialBrandKind.whatsApp,
                              label: 'WHATSAPP ↗',
                              onTap: () => actions.openWhatsAppChat(),
                            ),
                            _FooterLink(
                              u: u,
                              brandKind: SocialBrandKind.linkedIn,
                              label: 'LINKEDIN ↗',
                              onTap: () =>
                                  actions.openExternalUrl(profile.linkedInUrl),
                            ),
                            _FooterLink(
                              u: u,
                              brandKind: SocialBrandKind.gitHub,
                              label: 'GITHUB ↗',
                              onTap: () =>
                                  actions.openExternalUrl(profile.gitHubUrl),
                            ),
                            _FooterLink(
                              u: u,
                              leadingIcon: Icons.download_rounded,
                              label: 'RESUME PDF',
                              onTap: () => actions.downloadResume(),
                            ),
                            _FooterLink(
                              u: u,
                              label: '↑ TOP',
                              bright: true,
                              onTap: widget.onBackToTop,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftColumn(double u) {
    final profile = ref.watch(portfolioProfileProvider);
    final actions = ref.read(portfolioActionsProvider.notifier);
    final vm = ref.read(contactInquiryProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '(04) INQUIRIES',
          style: PortfolioType.archivo(
            size: (widget.isMobile ? 11.5 : 13) * u,
            weight: 600,
            width: 112,
            color: PortfolioColors.burgundyAccent,
            letterSpacing: 0.05 * 13 * u,
          ),
        ),
        SizedBox(height: 14 * u),
        Text(
          'Let’s Architect Your\nNext Mobile Flagship',
          style: PortfolioType.interTight(
            size: (widget.isMobile ? 34 : 52) * u,
            weight: 500,
            color: PortfolioColors.textLight,
            height: 1.0,
            letterSpacing: -0.03 * 52 * u,
          ),
        ),
        SizedBox(height: 20 * u),
        Text(
          'Available for senior Flutter & Android engineering roles, mission-critical migrations, and high-reliability mobile builds.',
          style: PortfolioType.interTight(
            size: 15 * u,
            weight: 400,
            color: PortfolioColors.textLight.withValues(alpha: 0.74),
            height: 1.48,
          ),
        ),
        SizedBox(height: 28 * u),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(22 * u),
          decoration: BoxDecoration(
            color: const Color(0xFF0E0E0E),
            borderRadius: BorderRadius.circular(14 * u),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DIRECT CHANNELS & PROFILES',
                style: PortfolioType.archivo(
                  size: 11 * u,
                  weight: 640,
                  width: 112,
                  color: PortfolioColors.statementGrey,
                ),
              ),
              SizedBox(height: 12 * u),
              Wrap(
                spacing: 8 * u,
                runSpacing: 6 * u,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  BrandIcon(
                    kind: SocialBrandKind.gmail,
                    size: 16 * u,
                    color: PortfolioColors.burgundyAccent,
                  ),
                  Text(
                    profile.email,
                    style: PortfolioType.interTight(
                      size: 15 * u,
                      weight: 600,
                      color: PortfolioColors.textLight,
                    ),
                  ),
                  _ChannelButton(
                    u: u,
                    brandKind: SocialBrandKind.gmail,
                    label: 'Copy Email',
                    onTap: () => actions.copyToClipboard(
                      profile.email,
                      label: 'Email',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8 * u),
              Wrap(
                spacing: 8 * u,
                runSpacing: 6 * u,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  BrandIcon(
                    kind: SocialBrandKind.phone,
                    size: 15 * u,
                    color: PortfolioColors.burgundyAccent,
                  ),
                  Text(
                    '${profile.phoneDisplay}  ·  ${profile.location}',
                    style: PortfolioType.interTight(
                      size: 13.5 * u,
                      weight: 500,
                      color: PortfolioColors.statementGrey,
                    ),
                  ),
                  _ChannelButton(
                    u: u,
                    brandKind: SocialBrandKind.phone,
                    label: 'Copy Phone',
                    onTap: () => actions.copyToClipboard(
                      profile.phoneDisplay,
                      label: 'Phone',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18 * u),
              Wrap(
                spacing: 8 * u,
                runSpacing: 8 * u,
                children: [
                  _ChannelButton(
                    u: u,
                    brandKind: SocialBrandKind.whatsApp,
                    label: 'Chat on WhatsApp ↗',
                    primary: true,
                    onTap: () => vm.sendOnWhatsApp(),
                  ),
                  _ChannelButton(
                    u: u,
                    leadingIcon: Icons.download_rounded,
                    label: 'Download Resume (PDF)',
                    onTap: () => actions.downloadResume(),
                  ),
                  _ChannelButton(
                    u: u,
                    brandKind: SocialBrandKind.linkedIn,
                    label: 'LinkedIn ↗',
                    onTap: () => actions.openExternalUrl(profile.linkedInUrl),
                  ),
                  _ChannelButton(
                    u: u,
                    brandKind: SocialBrandKind.gitHub,
                    label: 'GitHub ↗',
                    onTap: () => actions.openExternalUrl(profile.gitHubUrl),
                  ),
                ],
              ),
              SizedBox(height: 14 * u),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => showPortfolioResumeModal(context),
                  child: Text(
                    'Preview Interactive Resume ↗',
                    style: PortfolioType.interTight(
                      size: 13 * u,
                      weight: 600,
                      color: PortfolioColors.burgundyAccent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInquiryForm(double u) {
    final profile = ref.watch(portfolioProfileProvider);
    final inquiryState = ref.watch(contactInquiryProvider);
    final vm = ref.read(contactInquiryProvider.notifier);

    if (inquiryState.submitted) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(32 * u),
        decoration: BoxDecoration(
          color: const Color(0xFF0E0E0E),
          borderRadius: BorderRadius.circular(14 * u),
          border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'INQUIRY READY',
              style: PortfolioType.archivo(
                size: 22 * u,
                weight: 660,
                width: 112,
                color: PortfolioColors.textLight,
              ),
            ),
            SizedBox(height: 12 * u),
            Text(
              'Scope: ${inquiryState.selectedScopeLabel} (${inquiryState.selectedTimelineLabel}).\nSend directly to Uthaya on WhatsApp or email ${profile.email}.',
              style: PortfolioType.interTight(
                size: 14.5 * u,
                weight: 400,
                color: PortfolioColors.textLight.withValues(alpha: 0.8),
                height: 1.5,
              ),
            ),
            SizedBox(height: 22 * u),
            Wrap(
              spacing: 10 * u,
              runSpacing: 10 * u,
              children: [
                ElevatedButton.icon(
                  onPressed: () => vm.sendOnWhatsApp(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PortfolioColors.burgundy,
                    foregroundColor: PortfolioColors.textLight,
                    shape: const StadiumBorder(),
                    padding: EdgeInsets.symmetric(
                      horizontal: 18 * u,
                      vertical: 12 * u,
                    ),
                  ),
                  icon: BrandIcon(
                    kind: SocialBrandKind.whatsApp,
                    size: 15 * u,
                    color: PortfolioColors.textLight,
                  ),
                  label: Text(
                    'Open in WhatsApp ↗',
                    style: PortfolioType.interTight(
                      size: 13 * u,
                      weight: 600,
                      color: PortfolioColors.textLight,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => vm.sendViaEmail(),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: PortfolioColors.burgundyAccent.withValues(
                        alpha: 0.75,
                      ),
                    ),
                    shape: const StadiumBorder(),
                    padding: EdgeInsets.symmetric(
                      horizontal: 18 * u,
                      vertical: 12 * u,
                    ),
                  ),
                  icon: BrandIcon(
                    kind: SocialBrandKind.gmail,
                    size: 15 * u,
                    color: PortfolioColors.textLight,
                  ),
                  label: Text(
                    'Send via Email ↗',
                    style: PortfolioType.interTight(
                      size: 13 * u,
                      weight: 600,
                      color: PortfolioColors.textLight,
                    ),
                  ),
                ),
                OutlinedButton(
                  onPressed: vm.edit,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                    shape: const StadiumBorder(),
                    padding: EdgeInsets.symmetric(
                      horizontal: 18 * u,
                      vertical: 12 * u,
                    ),
                  ),
                  child: Text(
                    'Edit Inquiry',
                    style: PortfolioType.interTight(
                      size: 13 * u,
                      weight: 600,
                      color: PortfolioColors.textLight,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all((widget.isMobile ? 20 : 32) * u),
      decoration: BoxDecoration(
        color: const Color(0xFF0E0E0E),
        borderRadius: BorderRadius.circular(14 * u),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ENGAGEMENT SCOPE',
            style: PortfolioType.archivo(
              size: 11.5 * u,
              weight: 640,
              width: 112,
              color: PortfolioColors.statementGrey,
            ),
          ),
          SizedBox(height: 10 * u),
          Wrap(
            spacing: 8 * u,
            runSpacing: 8 * u,
            children: List.generate(ContactInquiryState.scopes.length, (i) {
              return _SelectableOptionChip(
                u: u,
                label: ContactInquiryState.scopes[i],
                selected: i == inquiryState.selectedScopeIndex,
                onTap: () => vm.selectScope(i),
              );
            }),
          ),
          SizedBox(height: 20 * u),
          Text(
            'TARGET TIMELINE',
            style: PortfolioType.archivo(
              size: 11.5 * u,
              weight: 640,
              width: 112,
              color: PortfolioColors.statementGrey,
            ),
          ),
          SizedBox(height: 10 * u),
          Wrap(
            spacing: 8 * u,
            runSpacing: 8 * u,
            children: List.generate(ContactInquiryState.timelines.length, (i) {
              return _SelectableOptionChip(
                u: u,
                label: ContactInquiryState.timelines[i],
                selected: i == inquiryState.selectedTimelineIndex,
                onTap: () => vm.selectTimeline(i),
              );
            }),
          ),
          SizedBox(height: 22 * u),
          if (widget.isMobile) ...[
            _buildInput(_nameController, 'Your name & company', vm.updateName),
            SizedBox(height: 12 * u),
            _buildInput(_emailController, 'Work email', vm.updateEmail),
          ] else
            Row(
              children: [
                Expanded(
                  child: _buildInput(
                    _nameController,
                    'Your name & company',
                    vm.updateName,
                  ),
                ),
                SizedBox(width: 12 * u),
                Expanded(
                  child: _buildInput(
                    _emailController,
                    'Work email',
                    vm.updateEmail,
                  ),
                ),
              ],
            ),
          SizedBox(height: 12 * u),
          _buildInput(
            _briefController,
            'Share app goals, current mobile stack, or interview details',
            vm.updateBrief,
            maxLines: 3,
          ),
          SizedBox(height: 20 * u),
          if (widget.isMobile) ...[
            SizedBox(
              width: double.infinity,
              child: _buildWhatsAppSubmitButton(u, vm),
            ),
            SizedBox(height: 10 * u),
            SizedBox(
              width: double.infinity,
              child: _buildLogBriefButton(
                u,
                'Send via Email ↗',
                () => vm.sendViaEmail(),
                brandKind: SocialBrandKind.gmail,
              ),
            ),
            SizedBox(height: 10 * u),
            SizedBox(
              width: double.infinity,
              child: _buildLogBriefButton(
                u,
                'Submit Project / Role Inquiry ↗',
                vm.submit,
              ),
            ),
          ] else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: _buildWhatsAppSubmitButton(u, vm)),
                    SizedBox(width: 12 * u),
                    Expanded(
                      child: _buildLogBriefButton(
                        u,
                        'Send via Email ↗',
                        () => vm.sendViaEmail(),
                        brandKind: SocialBrandKind.gmail,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10 * u),
                _buildLogBriefButton(
                  u,
                  'Log Inquiry Brief ↗',
                  vm.submit,
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildWhatsAppSubmitButton(double u, ContactInquiryViewModel vm) {
    return ElevatedButton.icon(
      onPressed: () => vm.sendOnWhatsApp(),
      style: ElevatedButton.styleFrom(
        backgroundColor: PortfolioColors.burgundy,
        foregroundColor: PortfolioColors.textLight,
        padding: EdgeInsets.symmetric(vertical: 15 * u),
        shape: const StadiumBorder(),
        elevation: 0,
      ),
      icon: BrandIcon(
        kind: SocialBrandKind.whatsApp,
        size: 15 * u,
        color: PortfolioColors.textLight,
      ),
      label: Text(
        'Send on WhatsApp ↗',
        style: PortfolioType.interTight(
          size: 14 * u,
          weight: 600,
          color: PortfolioColors.textLight,
        ),
      ),
    );
  }

  Widget _buildLogBriefButton(
    double u,
    String label,
    VoidCallback onPressed, {
    SocialBrandKind? brandKind,
  }) {
    final child = brandKind != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BrandIcon(
                kind: brandKind,
                size: 15 * u,
                color: PortfolioColors.textLight,
              ),
              SizedBox(width: 8 * u),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PortfolioType.interTight(
                    size: widget.isMobile ? 13.5 * u : 14 * u,
                    weight: 600,
                    color: PortfolioColors.textLight,
                  ),
                ),
              ),
            ],
          )
        : Text(
            label,
            style: PortfolioType.interTight(
              size: widget.isMobile ? 13.5 * u : 14 * u,
              weight: 600,
              color: PortfolioColors.textLight,
            ),
          );
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        padding: EdgeInsets.symmetric(vertical: 15 * u),
        shape: const StadiumBorder(),
      ),
      child: child,
    );
  }

  Widget _buildInput(
    TextEditingController controller,
    String hint,
    ValueChanged<String> onChanged, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      maxLines: maxLines,
      style: PortfolioType.interTight(
        size: 14,
        color: PortfolioColors.textLight,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: PortfolioType.interTight(
          size: 13.5,
          color: PortfolioColors.statementGrey,
        ),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: PortfolioColors.burgundyAccent),
        ),
      ),
    );
  }
}

class _SelectableOptionChip extends StatelessWidget {
  const _SelectableOptionChip({
    required this.u,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final double u;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14 * u, vertical: 8 * u),
          decoration: BoxDecoration(
            color: selected
                ? PortfolioColors.burgundy
                : Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? PortfolioColors.burgundyAccent
                  : Colors.white.withValues(alpha: 0.16),
            ),
          ),
          child: Text(
            label,
            style: PortfolioType.interTight(
              size: 12.5 * u,
              weight: 600,
              color: PortfolioColors.textLight,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChannelButton extends StatelessWidget {
  const _ChannelButton({
    required this.u,
    required this.label,
    required this.onTap,
    this.leadingIcon,
    this.brandKind,
    this.primary = false,
  });

  final double u;
  final String label;
  final VoidCallback onTap;
  final IconData? leadingIcon;
  final SocialBrandKind? brandKind;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 13 * u, vertical: 8 * u),
          decoration: BoxDecoration(
            color: primary
                ? PortfolioColors.burgundy
                : Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: primary
                  ? PortfolioColors.burgundyAccent
                  : Colors.white.withValues(alpha: 0.18),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (brandKind != null) ...[
                BrandIcon(
                  kind: brandKind!,
                  size: 13.5 * u,
                  color: PortfolioColors.textLight,
                ),
                SizedBox(width: 6 * u),
              ] else if (leadingIcon != null) ...[
                Icon(
                  leadingIcon,
                  size: 14 * u,
                  color: PortfolioColors.textLight,
                ),
                SizedBox(width: 6 * u),
              ],
              Text(
                label,
                style: PortfolioType.interTight(
                  size: 12 * u,
                  weight: 600,
                  color: PortfolioColors.textLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({
    required this.u,
    required this.label,
    required this.onTap,
    this.leadingIcon,
    this.brandKind,
    this.bright = false,
  });

  final double u;
  final String label;
  final VoidCallback onTap;
  final IconData? leadingIcon;
  final SocialBrandKind? brandKind;
  final bool bright;

  @override
  Widget build(BuildContext context) {
    final color = bright ? PortfolioColors.textLight : PortfolioColors.statementGrey;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (brandKind != null) ...[
              BrandIcon(kind: brandKind!, size: 12.5 * u, color: color),
              SizedBox(width: 5 * u),
            ] else if (leadingIcon != null) ...[
              Icon(leadingIcon, size: 12.5 * u, color: color),
              SizedBox(width: 4 * u),
            ],
            Text(
              label,
              style: PortfolioType.archivo(
                size: 11.5 * u,
                weight: 600,
                width: 110,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
