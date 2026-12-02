import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/portfolio_tokens.dart';
import '../../viewmodels/command_palette_viewmodel.dart';
import '../../viewmodels/pointer_mark_viewmodel.dart';
import '../common/brand_icons.dart';

/// Opens the Spotlight-style Ctrl/Cmd+K quick command palette dialog.
void showCommandPaletteDialog(
  BuildContext context, {
  required void Function(CommandActionKind kind) onExecuteCommand,
}) {
  final pointerVm =
      ProviderScope.containerOf(context, listen: false).read(
    pointerMarkProvider.notifier,
  );
  pointerVm.pushModal();
  showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.76),
    builder: (_) => _CommandPaletteDialog(onExecuteCommand: onExecuteCommand),
  ).whenComplete(pointerVm.popModal);
}

class _CommandPaletteDialog extends ConsumerStatefulWidget {
  const _CommandPaletteDialog({required this.onExecuteCommand});

  final void Function(CommandActionKind kind) onExecuteCommand;

  @override
  ConsumerState<_CommandPaletteDialog> createState() =>
      _CommandPaletteDialogState();
}

class _CommandPaletteDialogState extends ConsumerState<_CommandPaletteDialog> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _trigger(CommandActionKind kind) {
    Navigator.of(context).pop();
    widget.onExecuteCommand(kind);
  }

  Widget? _buildItemIcon(CommandActionKind kind) {
    final kindIcon = switch (kind) {
      CommandActionKind.copyEmail => SocialBrandKind.gmail,
      CommandActionKind.copyPhone => SocialBrandKind.phone,
      CommandActionKind.openWhatsApp => SocialBrandKind.whatsApp,
      CommandActionKind.projectTrackly => SocialBrandKind.gitHub,
      _ => null,
    };
    if (kindIcon != null) {
      return BrandIcon(
        kind: kindIcon,
        size: 16,
        color: PortfolioColors.burgundyAccent,
      );
    }
    if (kind == CommandActionKind.downloadResume) {
      return const Icon(
        Icons.download_rounded,
        size: 16,
        color: PortfolioColors.burgundyAccent,
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final paletteState = ref.watch(commandPaletteProvider);
    final items = ref.watch(filteredPaletteCommandsProvider);
    final vm = ref.read(commandPaletteProvider.notifier);
    final isCompact = MediaQuery.sizeOf(context).width < 560;
    final clampedIndex =
        items.isEmpty ? 0 : paletteState.selectedIndex.clamp(0, items.length - 1);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            vm.moveSelection(1, items.length),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            vm.moveSelection(-1, items.length),
        const SingleActivator(LogicalKeyboardKey.enter): () {
          if (items.isNotEmpty) {
            _trigger(items[clampedIndex].kind);
          }
        },
      },
      child: Dialog(
        backgroundColor: const Color(0xFF090909),
        insetPadding: EdgeInsets.symmetric(
          horizontal: isCompact ? 14 : 28,
          vertical: 28,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: PortfolioColors.burgundyAccent.withValues(alpha: 0.65),
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620, maxHeight: 520),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Search Input Row
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: PortfolioColors.burgundyAccent,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        onChanged: vm.updateQuery,
                        style: PortfolioType.interTight(
                          size: 15,
                          weight: 500,
                          color: PortfolioColors.textLight,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText:
                              'Search case studies, actions, or sections...',
                          hintStyle: PortfolioType.interTight(
                            size: 14.5,
                            color: PortfolioColors.statementGrey,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Text(
                        'ESC',
                        style: PortfolioType.archivo(
                          size: 10,
                          weight: 640,
                          width: 108,
                          color: PortfolioColors.statementGrey,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(color: Colors.white.withValues(alpha: 0.12), height: 1),

              // Results List
              Flexible(
                child: items.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(28),
                        child: Text(
                          'No matching commands for "${paletteState.query}".',
                          style: PortfolioType.interTight(
                            size: 14,
                            color: PortfolioColors.statementGrey,
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 4),
                        itemBuilder: (context, i) {
                          final item = items[i];
                          final selected = i == clampedIndex;
                          return MouseRegion(
                            cursor: SystemMouseCursors.click,
                            onEnter: (_) => vm.setSelectedIndex(i),
                            child: GestureDetector(
                              onTap: () => _trigger(item.kind),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 120),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? PortfolioColors.burgundy.withValues(
                                          alpha: 0.35,
                                        )
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: selected
                                        ? PortfolioColors.burgundyAccent
                                            .withValues(alpha: 0.75)
                                        : Colors.transparent,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    if (_buildItemIcon(item.kind) != null) ...[
                                      _buildItemIcon(item.kind)!,
                                      const SizedBox(width: 12),
                                    ],
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.title,
                                            style: PortfolioType.interTight(
                                              size: 13.5,
                                              weight: 600,
                                              color: PortfolioColors.textLight,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item.subtitle,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: PortfolioType.interTight(
                                              size: 12,
                                              color:
                                                  PortfolioColors.statementGrey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? PortfolioColors.burgundy
                                            : Colors.white.withValues(
                                                alpha: 0.06,
                                              ),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        item.category,
                                        style: PortfolioType.archivo(
                                          size: 9.5,
                                          weight: 650,
                                          width: 110,
                                          color: selected
                                              ? PortfolioColors.textLight
                                              : PortfolioColors.burgundyAccent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),

              Divider(color: Colors.white.withValues(alpha: 0.12), height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '↑ ↓ to navigate · Enter to run',
                      style: PortfolioType.interTight(
                        size: 11.5,
                        color: PortfolioColors.statementGrey,
                      ),
                    ),
                    Text(
                      '⌘K / Ctrl+K',
                      style: PortfolioType.archivo(
                        size: 10.5,
                        weight: 640,
                        width: 110,
                        color: PortfolioColors.burgundyAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
