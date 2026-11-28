import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:tokigo/core/auth/auth_provider.dart';
import 'package:tokigo/core/domain/models/home/home_item.dart';
import 'package:tokigo/core/domain/models/home/home_section.dart';
import 'package:tokigo/core/domain/models/home/home_types.dart';
import 'package:tokigo/core/theme/tokigo_colors.dart';
import 'package:tokigo/core/theme/app_elevation.dart';
import 'package:tokigo/core/theme/app_radius.dart';
import 'package:tokigo/core/theme/app_spacing.dart';
import 'package:tokigo/core/theme/app_typography.dart';
import 'package:tokigo/core/widgets/ai_entrance_animation.dart';
import 'package:tokigo/core/widgets/ai_robot_avatar.dart';
import 'package:tokigo/core/widgets/page_header.dart';
import 'package:tokigo/core/widgets/pressable.dart';
import 'package:tokigo/features/ai/application/ai_chat_page_providers.dart';
import 'package:tokigo/features/ai/application/ai_state.dart';
import 'package:tokigo/features/ai/domain/ai_chat_message.dart';
import 'package:tokigo/features/ai/domain/ai_query_context.dart';
import 'package:tokigo/features/ai/presentation/widgets/chat_search_widgets.dart';
import 'package:tokigo/features/home/presentation/widgets/home_section.dart';
import 'package:tokigo/features/home/providers/home_providers.dart'
    show geoCountryProvider, profileRepositoryProvider;
import 'package:tokigo/features/search/domain/country_airport_suggestions.dart';
import 'package:tokigo/features/search/application/providers/offer_selection_provider.dart';
import 'package:tokigo/features/universal_search/application/voice_search_providers.dart';
import 'package:tokigo/features/universal_search/application/voice_search_state.dart';
import 'package:tokigo/l10n/app_localizations.dart';

/// The unified chat-first surface (TokiGo AI).
///
/// A single conversation thread that merges search and AI: the user types a
/// query, and the assistant replies with a narrative **and** real product
/// cards rendered through the existing `HomeSectionWidget` system. A complete
/// structured intent produces cards deterministically (no AI round-trip);
/// everything else rides the AI layer. Voice input feeds the same field.
///
/// Opened from the Home search box; closed via the header back button, the
/// system Back button/gesture, or Escape (web/desktop).
class AiChatPage extends ConsumerStatefulWidget {
  const AiChatPage({super.key, this.initialPrompt});

  /// The query captured by the Home search box before the chat opened.
  final String? initialPrompt;

  @override
  ConsumerState<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends ConsumerState<AiChatPage> {
  final TextEditingController _textCtrl = TextEditingController();
  final FocusNode _inputFocus = FocusNode();
  final ScrollController _chatScroll = ScrollController();
  Future<Map<String, dynamic>?>? _explicitPreferencesFuture;

  @override
  void initState() {
    super.initState();
    _textCtrl.text = widget.initialPrompt ?? '';
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    // Voice transcription lands in the SAME field (single source of truth).
    ref.read(voiceSearchControllerProvider.notifier).onTranscription =
        _onVoiceTranscription;
    // Resolve country in the background; never block opening the chat or
    // request a new location permission.
    ref.read(geoCountryProvider.future);
    _startExplicitPreferencesLoad();
    // A query handed over from the Home search box is submitted to the AI
    // immediately (not merely pre-filled): the reply lands in the thread.
    final initial = widget.initialPrompt?.trim() ?? '';
    if (initial.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final explicitPreferences = await _loadExplicitPreferences();
        if (!mounted) return;
        ref
            .read(aiChatControllerProvider.notifier)
            .submit(initial, context: _aiContext(explicitPreferences));
        _textCtrl.clear();
        _scheduleScrollToEnd();
      });
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    _textCtrl.dispose();
    _inputFocus.dispose();
    _chatScroll.dispose();
    super.dispose();
  }

  /// Escape closes the chat (web/desktop parity with mobile Back).
  bool _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape &&
        mounted) {
      Navigator.of(context).maybePop();
      return true;
    }
    return false;
  }

  Future<void> _submit() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;
    HapticFeedback.mediumImpact();
    _inputFocus.unfocus();
    final explicitPreferences = await _loadExplicitPreferences();
    if (!mounted) return;
    // Same submission pathway as AiPromptInput — no duplicated logic.
    ref
        .read(aiChatControllerProvider.notifier)
        .submit(text, context: _aiContext(explicitPreferences));
    _textCtrl.clear();
    _scheduleScrollToEnd();
  }

  void _startExplicitPreferencesLoad() {
    if (ref.read(authUserProvider) == null) return;
    _explicitPreferencesFuture ??= ref
        .read(profileRepositoryProvider)
        .fetchProfile()
        .then((profile) {
          if (profile?.personalizationEnabled != true) return null;
          return profile?.explicitPreferences?.toMap();
        });
  }

  Future<Map<String, dynamic>?> _loadExplicitPreferences() {
    _startExplicitPreferencesLoad();
    return _explicitPreferencesFuture ?? Future.value(null);
  }

  AiQueryContext _aiContext(Map<String, dynamic>? explicitPreferences) {
    final country = ref.read(geoCountryProvider).asData?.value?.countryCode;
    final countryCode = country?.trim().toUpperCase();
    final suggestedOrigin = suggestedAirportCodeForCountry(countryCode);
    return AiQueryContext(
      route: 'ai-chat',
      metadata: <String, dynamic>{
        if (countryCode != null && countryCode.isNotEmpty)
          'countryCode': countryCode,
        'suggestedOrigin': ?suggestedOrigin,
        if (explicitPreferences != null && explicitPreferences.isNotEmpty)
          'explicitPreferences': explicitPreferences,
      },
    );
  }

  void _scheduleScrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_chatScroll.hasClients) return;
      _chatScroll.jumpTo(_chatScroll.position.maxScrollExtent);
    });
  }

  // ── Voice search wiring ────────────────────────────────────────────────
  void _onVoiceTranscription(String text, bool isFinal) {
    if (!mounted) return;
    _textCtrl.text = text;
    _textCtrl.selection = TextSelection.collapsed(offset: text.length);
    if (isFinal) _inputFocus.requestFocus();
  }

  Future<void> _onMicTap() async {
    final voice = ref.read(voiceSearchControllerProvider.notifier);
    final isLive =
        ref.read(voiceSearchControllerProvider).status ==
        VoiceSearchStatus.listening;
    if (isLive) {
      await voice.stopSession();
      if (mounted) _inputFocus.requestFocus();
      return;
    }
    HapticFeedback.lightImpact();
    _inputFocus.unfocus();
    await voice.startSession();
  }

  /// A follow-up chip re-runs the last user query with a parser-recognized
  /// modifier attached.
  void _applyFollowUp(String modifier) {
    final messages = ref.read(aiChatControllerProvider).messages;
    final lastUser = messages.lastWhere(
      (m) => m.isUser,
      orElse: () => const AiChatMessage.user(''),
    );
    if (lastUser.text.isEmpty) return;
    _textCtrl.text = '${lastUser.text} $modifier';
    _textCtrl.selection = TextSelection.collapsed(
      offset: _textCtrl.text.length,
    );
    _submit();
  }

  /// Product-card tap — the shared booking hand-off. The adapted `HomeItem`
  /// carries the provider identifiers the booking flow expects.
  void _openOffer(HomeItem item) {
    HapticFeedback.lightImpact();
    final offerType = switch (item.type) {
      HomeCardType.flight => 'flight',
      HomeCardType.car => 'car',
      HomeCardType.package => 'package',
      _ => 'hotel',
    };
    // Phase A: a booking hand-off needs the provider's own price AND currency.
    // Without them there is nothing honest to hand over — the old code minted
    // `0` / `USD` and sent the traveller into checkout with a fake total.
    final double? offerPrice = item.price;
    final String? offerCurrency = item.currency;
    if (offerPrice == null ||
        offerCurrency == null ||
        offerCurrency.trim().isEmpty) {
      return;
    }

    ref.read(selectedOfferProvider.notifier).state = SelectedOffer(
      offerId: item.id,
      providerId: item.metadata['providerId']?.toString() ?? '',
      providerName: item.metadata['providerName']?.toString() ?? '',
      price: offerPrice,
      currency: offerCurrency,
      searchId: '',
      offerType: offerType,
      metadata: item.metadata,
      // The card's own identity, so the confirmation can name what was booked.
      title: item.title,
      subtitle: item.subtitle,
      imageUrl: item.imageUrl,
    );
    context.push('/booking/review');
  }

  @override
  Widget build(BuildContext context) {
    final aiState = ref.watch(aiChatControllerProvider);
    ref.listen(aiChatControllerProvider, (_, _) => _scheduleScrollToEnd());
    final voiceState = ref.watch(voiceSearchControllerProvider);

    return Scaffold(
      backgroundColor: context.tokigoColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            if (voiceState.failure != null)
              VoiceFailureBanner(
                message: voiceState.failure!.message,
                onDismiss: () => ref
                    .read(voiceSearchControllerProvider.notifier)
                    .dismissFailure(),
              ),
            Expanded(
              child:
                  aiState.messages.isEmpty && aiState.status != AiStatus.loading
                  ? _buildWelcome(context)
                  : _buildThread(aiState),
            ),
            Divider(height: 1, color: context.tokigoColors.hairline),
            _buildInputBar(context, voiceState),
          ],
        ),
      ),
    );
  }

  /// Content entrance flourish — a subtle scale+fade that plays once on
  /// mount. The route transition itself stays native.
  Widget _buildEntrance({required Widget child}) {
    return AiEntranceAnimation(child: child);
  }

  /// A single back control — the page intentionally has no title banner and
  /// no top actions. Returning is via this button, the system back
  /// button/gesture (Android).
  ///
  /// Rendering it through [AppPageHeader] keeps the control on the same
  /// gutter and geometry as every other pushed page, with the page's
  /// identifying line in the subtitle slot.
  Widget _buildHeader(BuildContext context) {
    // The page's identifying line — the only text in the header, matching
    // every other pushed page's subtitle slot.
    return AppPageHeader(
      subtitle: AppLocalizations.of(context)!.aiChatSubtitle,
    );
  }

  Widget _buildWelcome(BuildContext context) {
    return _buildEntrance(
      child: SingleChildScrollView(
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xxl,
              112,
              AppSpacing.xxl,
              AppSpacing.xxl,
            ),
            child: Column(
              children: [
                // The welcome state is deliberately text-only — no brand mark.
                Text(
                  'Hi! Ask me about flights, hotels, and more…',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: context.tokigoColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the chat-first thread: user + assistant bubbles, the result cards
  /// attached to assistant turns, the typing indicator and the follow-up chips.
  Widget _buildThread(AiState aiState) {
    final showTyping = aiState.status == AiStatus.loading;
    final children = <Widget>[];

    for (final message in aiState.messages) {
      final hasText = message.text.trim().isNotEmpty;
      if (hasText) {
        children.add(
          ChatBubble(
            message: message,
            showRetry: message.isUser
                ? false
                : aiState.status == AiStatus.error &&
                      identical(message, aiState.messages.last),
            onRetry: () {
              HapticFeedback.lightImpact();
              ref.read(aiChatControllerProvider.notifier).retry();
            },
          ),
        );
      }
      if (!message.isUser && message.sections.isNotEmpty) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              bottom: AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: message.sections
                  .map(
                    (section) =>
                        _ResultSection(section: section, onItemTap: _openOffer),
                  )
                  .toList(),
            ),
          ),
        );
      }
    }

    if (showTyping) {
      children.add(
        Align(
          // The assistant's typing indicator sits at the turn's START edge,
          // so it mirrors with the reading direction like the turns do.
          alignment: Directionality.of(context) == TextDirection.rtl
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xs,
            ),
            // The assistant's identity is present while it is working, not only
            // once the reply lands.
            child: const _AssistantTurn(animate: true, child: TypingDots()),
          ),
        ),
      );
    }

    // Follow-up chips after a deterministic result turn.
    final last = aiState.messages.isEmpty ? null : aiState.messages.last;
    if (last != null && !last.isUser && last.sections.isNotEmpty) {
      children.add(_FollowUpRow(onTap: _applyFollowUp));
    }

    final list = ListView(
      controller: _chatScroll,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      children: children,
    );
    // Entrance flourish only on a fresh conversation.
    return aiState.messages.length <= 1 ? _buildEntrance(child: list) : list;
  }

  Widget _buildInputBar(BuildContext context, VoiceSearchState voiceState) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xs),
        decoration: BoxDecoration(
          color: scheme.surface.withValues(alpha: 0.86),
          borderRadius: AppRadius.lgBorder,
          border: Border.all(color: scheme.outlineVariant),
          boxShadow: AppElevation.darkOnly(
            context,
            background: scheme.surface,
            level: AppElevation.lg,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _textCtrl,
                focusNode: _inputFocus,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.newline,
                style: TextStyle(
                  fontSize: AppTypography.fontSizeBody,
                  color: context.tokigoColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)!.aiSearchSheetHint,
                  hintStyle: TextStyle(
                    color: context.tokigoColors.textTertiary,
                    fontSize: AppTypography.fontSizeBody,
                  ),
                  // Same opt-out as the Home pill: the global
                  // inputDecorationTheme must not paint a fill or state
                  // borders here.
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  filled: false,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            VoiceMicButton(state: voiceState, onTap: _onMicTap),
            const SizedBox(width: AppSpacing.xs),
            // The send control derives its enabled state from the field's own
            // value — no extra page state, submission behaviour unchanged.
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _textCtrl,
              builder: (context, value, _) => _SendButton(
                enabled: value.text.trim().isNotEmpty,
                onTap: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The send affordance — a filled circular primary control with a real
/// disabled state, matching the prompt input's recipe.
class _SendButton extends StatelessWidget {
  const _SendButton({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tc = context.tokigoColors;
    return Semantics(
      button: true,
      enabled: enabled,
      label: AppLocalizations.of(context)!.aiSend,
      child: Pressable.wrap(
        enabled: enabled,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: enabled ? onTap : null,
            child: Container(
              width: AppSpacing.minimumTapTarget,
              height: AppSpacing.minimumTapTarget,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: enabled ? tc.primary : tc.surfaceTertiary,
              ),
              child: Icon(
                Icons.search_rounded,
                size: 24,
                color: enabled ? tc.onPrimary : tc.textTertiary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One deterministic result section — the existing card system, indented to
/// read as part of the assistant turn.
class _ResultSection extends StatelessWidget {
  const _ResultSection({required this.section, required this.onItemTap});

  final HomeSection section;
  final ValueChanged<HomeItem> onItemTap;

  @override
  Widget build(BuildContext context) {
    return HomeSectionWidget(
      section: section,
      onItemTap: onItemTap,
      onFlightTap: onItemTap,
    );
  }
}

/// The follow-up chips (parser-recognized modifiers).
class _FollowUpRow extends StatelessWidget {
  const _FollowUpRow({required this.onTap});

  final ValueChanged<String> onTap;

  static const _chips = <(String, String)>[
    ('أرخص', 'أرخص'),
    ('أفخم', 'أفخم'),
    ('شخصين', 'شخصين'),
  ];

  @override
  Widget build(BuildContext context) {
    final tc = context.tokigoColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: _chips
            .map(
              (chip) => ActionChip(
                label: Text(chip.$1),
                backgroundColor: tc.surfaceSecondary,
                side: BorderSide(color: tc.outline),
                labelStyle: Theme.of(
                  context,
                ).textTheme.labelLarge!.copyWith(color: tc.textPrimary),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onPressed: () => onTap(chip.$2),
              ),
            )
            .toList(),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────────────────────
// Assistant turn chrome — the robot beside an AI message.
// ───────────────────────────────────────────────────────────────────────────

/// Places the assistant's robot at the leading edge of an AI turn.
///
/// ONE recipe for both a completed reply and the thinking indicator, so the
/// assistant's identity never differs between the two states. The row is
/// direction-aware: in RTL the robot lands on the right, matching the message
/// bubble's own alignment. A user turn never goes through this widget.
class _AssistantTurn extends StatelessWidget {
  const _AssistantTurn({
    required this.child,
    this.robotSize = 32,
    this.animate = false,
  });

  final Widget child;

  /// Kept small: the robot is a sibling of the message, not a header.
  final double robotSize;

  /// Whether the brand mark runs its breathing pulse — the thinking/loading
  /// state. A completed reply passes the default (false) and stays static.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final Widget robot = AiRobotAvatar(size: robotSize, animate: animate);
    // LTR: robot, gap, message. RTL: message, gap, robot — the robot is always
    // at the turn's LEADING edge, so it mirrors with the reading direction.
    final List<Widget> children = rtl
        ? <Widget>[
            Flexible(child: child),
            const SizedBox(width: kAiRobotGap),
            robot,
          ]
        : <Widget>[
            robot,
            const SizedBox(width: kAiRobotGap),
            Flexible(child: child),
          ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      textDirection: TextDirection.ltr,
      children: children,
    );
  }
}

// ───────────────────────────────────────────────────────────────────────────
// Chat bubble
// ───────────────────────────────────────────────────────────────────────────

class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.showRetry,
    required this.onRetry,
  });

  final AiChatMessage message;
  final bool showRetry;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tc = context.tokigoColors;
    final isUser = message.isUser;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: Text(
                message.text,
                style: TextStyle(
                  fontSize: AppTypography.fontSizeBody,
                  height: 1.35,
                  color: isUser ? tc.onBrand : tc.textPrimary,
                ),
              ),
            ),
            // Cached-reply badge.
            if (!isUser && message.fromCache) ...[
              const SizedBox(width: AppSpacing.xs),
              // A quiet marker, not a hue: the palette owns no accent.
              Icon(
                Icons.bolt,
                size: 13,
                color: context.tokigoColors.textSecondary,
              ),
            ],
          ],
        ),
        if (showRetry)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Pressable.wrap(
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: tc.textPrimary,
                  minimumSize: const Size(
                    AppSpacing.minimumTapTarget,
                    AppSpacing.minimumTapTarget,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  textStyle: Theme.of(context).textTheme.labelLarge,
                ),
                onPressed: onRetry,
                child: Text(AppLocalizations.of(context)!.adminRetry),
              ),
            ),
          ),
      ],
    );

    // The assistant's robot belongs to the TURN, not inside the bubble: it sits
    // at the leading edge of the row, level with the message's first line, and
    // a user turn never carries it.
    final Widget bubble = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.72,
      ),
      decoration: BoxDecoration(
        color: isUser ? tc.brand : tc.surfaceSecondary,
        border: isUser ? null : Border.all(color: tc.outline),
        borderRadius: BorderRadiusDirectional.only(
          topStart: Radius.circular(isUser ? AppRadius.lg : AppRadius.xs),
          topEnd: Radius.circular(isUser ? AppRadius.xs : AppRadius.lg),
          bottomStart: const Radius.circular(AppRadius.lg),
          bottomEnd: const Radius.circular(AppRadius.lg),
        ),
      ),
      child: content,
    );

    final Widget turn = isUser
        ? bubble
        : _AssistantTurn(robotSize: 32, child: bubble);

    // The user's turn sits on the reading direction's END (right in English,
    // left in Arabic); the assistant's on the START. A physical right/left
    // here would put the traveller's own words on the wrong side in Arabic.
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return Align(
      alignment: isUser
          ? (rtl ? Alignment.centerLeft : Alignment.centerRight)
          : (rtl ? Alignment.centerRight : Alignment.centerLeft),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        builder: (context, v, child) => Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, 8 * (1 - v)),
            child: child,
          ),
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(
            vertical: AppSpacing.xs,
            horizontal: AppSpacing.lg,
          ),
          child: turn,
        ),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────────────────────
// Typing indicator — three staggered bouncing dots.
// ───────────────────────────────────────────────────────────────────────────

class TypingDots extends StatefulWidget {
  const TypingDots({super.key});

  @override
  State<TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final phase = (_controller.value - i * 0.22) % 1.0;
            final wave = Curves.easeInOut.transform(
              phase <= 0.5 ? phase * 2 : (1 - phase) * 2,
            );
            return Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              transform: Matrix4.translationValues(0, -4.0 * wave, 0),
              decoration: BoxDecoration(
                color: context.tokigoColors.textTertiary.withValues(
                  alpha: 0.35 + 0.55 * wave,
                ),
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      },
    );
  }
}
