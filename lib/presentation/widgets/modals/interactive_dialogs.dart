import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/portfolio_tokens.dart';
import '../../viewmodels/contact_inquiry_viewmodel.dart';
import '../../viewmodels/pointer_mark_viewmodel.dart';
import '../../viewmodels/portfolio_content_viewmodel.dart';
import '../common/brand_icons.dart';

/// Monochrome editorial modal sheet for quick inquiries.
void showPortfolioContactModal(
  BuildContext context, {
  String title = 'Get In Touch',
  String subtitle =
      'Reach out for Senior Flutter / Mobile Application Engineering roles or consulting.',
}) {
  final pointerVm =
      ProviderScope.containerOf(context, listen: false).read(
    pointerMarkProvider.notifier,
  );
  pointerVm.pushModal();
  showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.72),
    builder: (_) => _QuickInquiryDialog(title: title, subtitle: subtitle),
  ).whenComplete(pointerVm.popModal);
}

/// Editorial modal showcasing Uthaya Kiri's resume highlights, projects, and stack.
void showPortfolioResumeModal(BuildContext context) {
  final pointerVm =
      ProviderScope.containerOf(context, listen: false).read(
    pointerMarkProvider.notifier,
  );
  pointerVm.pushModal();
  showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.78),
    builder: (_) => const _ResumePreviewDialog(),
  ).whenComplete(pointerVm.popModal);
}

class _ResumePreviewDialog extends ConsumerWidget {
  const _ResumePreviewDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(portfolioProfileProvider);
    final timeline = ref.watch(experienceTimelineProvider);
    final actions = ref.read(portfolioActionsProvider.notifier);

    return Dialog(
      backgroundColor: PortfolioColors.ink,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 680),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name.toUpperCase(),
                        style: PortfolioType.archivo(
                          size: 22,
                          weight: 700,
                          width: 115,
                          color: PortfolioColors.textLight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        profile.headline,
                        style: PortfolioType.interTight(
                          size: 13,
                          weight: 500,
                          color: PortfolioColors.statementGrey,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close,
                      color: PortfolioColors.textLight,
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${profile.email}  ·  ${profile.phoneDisplay}',
                style: PortfolioType.interTight(
                  size: 13,
                  weight: 500,
                  color: PortfolioColors.textLight.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => actions.downloadResume(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PortfolioColors.burgundy,
                      foregroundColor: PortfolioColors.textLight,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: Text(
                      'Download Resume (PDF)',
                      style: PortfolioType.interTight(
                        size: 12.5,
                        weight: 600,
                        color: PortfolioColors.textLight,
                      ),
                    ),
                  ),
                  _ModalLinkButton(
                    brandKind: SocialBrandKind.whatsApp,
                    label: 'WhatsApp ↗',
                    onPressed: () => actions.openWhatsAppChat(),
                  ),
                  _ModalLinkButton(
                    brandKind: SocialBrandKind.linkedIn,
                    label: 'LinkedIn ↗',
                    onPressed: () => actions.openExternalUrl(profile.linkedInUrl),
                  ),
                  _ModalLinkButton(
                    brandKind: SocialBrandKind.gitHub,
                    label: 'GitHub ↗',
                    onPressed: () => actions.openExternalUrl(profile.gitHubUrl),
                  ),
                  _ModalLinkButton(
                    brandKind: SocialBrandKind.gmail,
                    label: 'Copy Email',
                    onPressed: () => actions.copyToClipboard(
                      profile.email,
                      label: 'Email',
                    ),
                  ),
                  _ModalLinkButton(
                    brandKind: SocialBrandKind.phone,
                    label: 'Copy Phone',
                    onPressed: () => actions.copyToClipboard(
                      profile.phoneDisplay,
                      label: 'Phone',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Divider(color: Colors.white.withValues(alpha: 0.14), height: 1),
              const SizedBox(height: 18),
              Text(
                'EXPERIENCE',
                style: PortfolioType.archivo(
                  size: 11.5,
                  weight: 640,
                  width: 112,
                  color: PortfolioColors.statementGrey,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 12),
              ...timeline.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${entry.company} · ${entry.role}',
                        style: PortfolioType.interTight(
                          size: 14,
                          weight: 600,
                          color: PortfolioColors.textLight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${entry.period}  |  ${entry.location}',
                        style: PortfolioType.interTight(
                          size: 12,
                          weight: 500,
                          color: PortfolioColors.statementGrey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        entry.summary,
                        style: PortfolioType.interTight(
                          size: 13,
                          weight: 400,
                          color: PortfolioColors.textLight.withValues(alpha: 0.78),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'KEY SKILLS',
                style: PortfolioType.archivo(
                  size: 11.5,
                  weight: 640,
                  width: 112,
                  color: PortfolioColors.statementGrey,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: const [
                  'Flutter & Dart',
                  'Kotlin',
                  'Core Java',
                  'MVVM',
                  'Riverpod',
                  'Platform Channels',
                  'Firebase & FCM',
                  'SQLite & Retrofit',
                  'Bluetooth Beacons',
                  'Workspace MDM',
                ].map((s) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Text(
                      s,
                      style: PortfolioType.interTight(
                        size: 12,
                        weight: 500,
                        color: PortfolioColors.textLight,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              Text(
                'EDUCATION',
                style: PortfolioType.archivo(
                  size: 11.5,
                  weight: 640,
                  width: 112,
                  color: PortfolioColors.statementGrey,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                profile.educationSummary,
                style: PortfolioType.interTight(
                  size: 13,
                  weight: 400,
                  color: PortfolioColors.textLight.withValues(alpha: 0.78),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Close',
                      style: PortfolioType.interTight(
                        size: 13.5,
                        weight: 500,
                        color: PortfolioColors.statementGrey,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      showPortfolioContactModal(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PortfolioColors.textLight,
                      foregroundColor: PortfolioColors.ink,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    child: Text(
                      'Contact Uthaya ↗',
                      style: PortfolioType.interTight(
                        size: 13.5,
                        weight: 600,
                        color: PortfolioColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModalLinkButton extends StatelessWidget {
  const _ModalLinkButton({
    required this.label,
    required this.onPressed,
    this.brandKind,
  });

  final String label;
  final VoidCallback onPressed;
  final SocialBrandKind? brandKind;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: Colors.white.withValues(alpha: 0.22)),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (brandKind != null) ...[
            BrandIcon(
              kind: brandKind!,
              size: 13.5,
              color: PortfolioColors.textLight,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: PortfolioType.interTight(
              size: 12.5,
              weight: 600,
              color: PortfolioColors.textLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickInquiryDialog extends ConsumerStatefulWidget {
  const _QuickInquiryDialog({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  ConsumerState<_QuickInquiryDialog> createState() =>
      _QuickInquiryDialogState();
}

class _QuickInquiryDialogState extends ConsumerState<_QuickInquiryDialog> {
  final _emailController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(portfolioProfileProvider);
    final inquiryState = ref.watch(quickInquiryProvider);
    final vm = ref.read(quickInquiryProvider.notifier);

    return Dialog(
      backgroundColor: PortfolioColors.ink,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: inquiryState.submitted
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MESSAGE NOTED',
                      style: PortfolioType.archivo(
                        size: 20,
                        weight: 640,
                        width: 112,
                        color: PortfolioColors.textLight,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Thanks for reaching out. You can also contact Uthaya directly at ${profile.email} or ${profile.phoneDisplay}.',
                      style: PortfolioType.interTight(
                        size: 14,
                        weight: 400,
                        color: PortfolioColors.textLight.withValues(alpha: 0.78),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.end,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => vm.sendViaWhatsApp(widget.title),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: PortfolioColors.burgundyAccent.withValues(
                                alpha: 0.7,
                              ),
                            ),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                          icon: const BrandIcon(
                            kind: SocialBrandKind.whatsApp,
                            size: 14,
                            color: PortfolioColors.textLight,
                          ),
                          label: Text(
                            'WhatsApp ↗',
                            style: PortfolioType.interTight(
                              size: 12.5,
                              weight: 600,
                              color: PortfolioColors.textLight,
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => vm.sendViaEmail(widget.title),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                          icon: const BrandIcon(
                            kind: SocialBrandKind.gmail,
                            size: 14,
                            color: PortfolioColors.textLight,
                          ),
                          label: Text(
                            'Send via Email ↗',
                            style: PortfolioType.interTight(
                              size: 12.5,
                              weight: 600,
                              color: PortfolioColors.textLight,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            vm.reset();
                            Navigator.of(context).pop();
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: PortfolioColors.textLight,
                            foregroundColor: PortfolioColors.ink,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            'Close',
                            style: PortfolioType.interTight(
                              size: 13,
                              weight: 600,
                              color: PortfolioColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            widget.title.toUpperCase(),
                            style: PortfolioType.archivo(
                              size: 20,
                              weight: 640,
                              width: 112,
                              color: PortfolioColors.textLight,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.close,
                            color: PortfolioColors.textLight,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.subtitle,
                      style: PortfolioType.interTight(
                        size: 14,
                        weight: 400,
                        color: PortfolioColors.textLight.withValues(alpha: 0.74),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${profile.email}  ·  ${profile.phoneDisplay}',
                      style: PortfolioType.interTight(
                        size: 12.5,
                        weight: 500,
                        color: PortfolioColors.statementGrey,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _emailController,
                      onChanged: vm.updateEmail,
                      style: PortfolioType.interTight(
                        size: 14,
                        color: PortfolioColors.textLight,
                      ),
                      decoration: _modalInputDecoration(
                        'Your email or company',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _notesController,
                      onChanged: vm.updateNotes,
                      maxLines: 3,
                      style: PortfolioType.interTight(
                        size: 14,
                        color: PortfolioColors.textLight,
                      ),
                      decoration: _modalInputDecoration(
                        'Role details, mobile stack, or interview window',
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => vm.sendViaEmail(widget.title),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: PortfolioColors.burgundy,
                              foregroundColor: PortfolioColors.textLight,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: const StadiumBorder(),
                              elevation: 0,
                            ),
                            icon: const BrandIcon(
                              kind: SocialBrandKind.gmail,
                              size: 14,
                              color: PortfolioColors.textLight,
                            ),
                            label: Text(
                              'Send via Email ↗',
                              style: PortfolioType.interTight(
                                size: 13.5,
                                weight: 600,
                                color: PortfolioColors.textLight,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: vm.submit,
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.28),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              'Send Note ↗',
                              style: PortfolioType.interTight(
                                size: 13.5,
                                weight: 600,
                                color: PortfolioColors.textLight,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  InputDecoration _modalInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: PortfolioType.interTight(
        size: 14,
        color: PortfolioColors.statementGrey,
      ),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.06),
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
    );
  }
}
