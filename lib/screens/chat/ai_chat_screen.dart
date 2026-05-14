import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/app_primary_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/chat_bubble.dart';
import '../../widgets/floating_insight_card.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/psycham_back_button.dart';
import '../professionals/mock_professionals.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Support space'),
        leading: const PsychamBackButton(fallbackLocation: '/home'),
        actions: [
          IconButton(
            tooltip: 'Talk to a professional',
            onPressed: () => context.go('/professionals'),
            icon: const Icon(AppIcons.support),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: FloatingInsightCard(
              color: AppColors.ink,
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [AppColors.softYellow, AppColors.mistGreen]),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child:
                        const Icon(AppIcons.chat, color: AppColors.deepGreen),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Text(
                      'Hey, I am here with you. How has today felt?',
                      style: TextStyle(
                          color: AppColors.softCream,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          height: 1.25),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              children: [
                ...chat.messages.map((message) => ChatBubble(message: message)),
                if (chat.isTyping)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Chip(
                      label: Text('Sitting with that...'),
                      avatar: SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                  ),
                if (chat.hasReachedLimit)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: FloatingInsightCard(
                      color: AppColors.panel,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Would it help to speak with someone who can support you more deeply?',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                height: 1.25),
                          ),
                          const SizedBox(height: 14),
                          AppPrimaryButton(
                            label: 'Talk to someone who understands',
                            icon: AppIcons.support,
                            onPressed: () => context.go('/professionals'),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (chat.recommendedProfessional != null) ...[
                  const SizedBox(height: 12),
                  _RecommendationPanel(
                      profession: chat.recommendedProfessional!),
                ],
              ],
            ),
          ),
          if (chat.crisisDetected)
            _CrisisStrip(onProfessional: () => context.go('/professionals')),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      decoration: const InputDecoration(
                          hintText: 'Share what feels true...'),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filled(
                    tooltip: 'Send',
                    style: IconButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: AppColors.softCream),
                    onPressed: _send,
                    icon: const Icon(AppIcons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _send() {
    context.read<ChatProvider>().send(_controller.text);
    _controller.clear();
  }
}

class _RecommendationPanel extends StatelessWidget {
  const _RecommendationPanel({required this.profession});

  final String profession;

  @override
  Widget build(BuildContext context) {
    final matches = mockProfessionals
        .where((professional) {
          final target = profession.toLowerCase();
          return professional.specialty.toLowerCase().contains(target) ||
              professional.specialties
                  .any((specialty) => specialty.toLowerCase().contains(target));
        })
        .take(3)
        .toList();
    final recommendations =
        matches.isEmpty ? mockProfessionals.take(3).toList() : matches;

    return FloatingInsightCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('A gentle next step: $profession',
              style:
                  const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text(
            'These professionals may fit what you shared. You can book only when it feels right.',
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkMutedText
                  : AppColors.textMuted,
              height: 1.4,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          ...recommendations.map(
            (professional) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(professional.name,
                        style: const TextStyle(fontWeight: FontWeight.w900)),
                    Text(
                        '${professional.specialty} • ${professional.language} • ${professional.priceFcfa} FCFA'),
                    const SizedBox(height: 10),
                    AppPrimaryButton(
                      label: 'Book Session',
                      icon: AppIcons.booking,
                      onPressed: () =>
                          context.go('/professionals/${professional.id}/book'),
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
}

class _CrisisStrip extends StatelessWidget {
  const _CrisisStrip({required this.onProfessional});

  final VoidCallback onProfessional;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.crisisRed.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(24),
          border:
              Border.all(color: AppColors.crisisRed.withValues(alpha: 0.22)),
        ),
        child: Row(
          children: [
            const Icon(AppIcons.safety, color: AppColors.crisisRed),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Your safety matters right now.',
                style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkCreamText
                        : AppColors.ink),
              ),
            ),
            TextButton(onPressed: onProfessional, child: const Text('Support')),
          ],
        ),
      ),
    );
  }
}
