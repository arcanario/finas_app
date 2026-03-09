import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../settings/data/settings_repository.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;
  bool _isNavigating = false;

  final _items = const [
    _OnboardingItem(
      title: 'Controle Total',
      description: 'Centralize seus gastos, rendas e investimentos em um único lugar intuitivo.',
      icon: Icons.pie_chart_outline_rounded,
    ),
    _OnboardingItem(
      title: 'Metas Inteligentes',
      description: 'Defina limites para categorias e receba alertas visuais antes de estourar o orçamento.',
      icon: Icons.savings_outlined,
    ),
    _OnboardingItem(
      title: 'Análise Premium',
      description: 'Dashboards detalhados para você entender exatamente para onde vai o seu dinheiro.',
      icon: Icons.insights_rounded,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finishOnboarding() {
    if (_isNavigating) return;
    setState(() => _isNavigating = true);

    // Feedback tátil
    HapticFeedback.mediumImpact();

    // Correção: Removido o 'await' pois o método retorna void
    ref.read(settingsProvider.notifier).setOnboarded(true);
    
    if (!mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          // Lógica para detectar scroll na última página
          if (_index == _items.length - 1) {
            // Verifica se é um Overscroll (tentativa de ir além do limite)
            if (notification is OverscrollNotification && notification.overscroll > 0) {
              _finishOnboarding();
            }
            // Fallback para certas configurações de scroll
            else if (notification.metrics.pixels > notification.metrics.maxScrollExtent + 20) {
              _finishOnboarding();
            }
          }
          return false;
        },
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _items.length,
                  physics: const BouncingScrollPhysics(), 
                  onPageChanged: (value) => setState(() => _index = value),
                  itemBuilder: (context, index) {
                    return _ModernOnboardingContent(item: _items[index]);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 48.0, top: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _items.length; i++)
                      AnimatedContainer(
                        duration: 300.ms,
                        curve: Curves.easeOutBack,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _index ? 32 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _index
                              ? colorScheme.primary
                              : colorScheme.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(99),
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

class _ModernOnboardingContent extends StatelessWidget {
  const _ModernOnboardingContent({required this.item});

  final _OnboardingItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(flex: 2),
          Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colorScheme.primaryContainer.withOpacity(0.4),
            ),
            child: Icon(
              item.icon,
              size: 80,
              color: theme.colorScheme.primary,
            ),
          )
          .animate()
          .scale(duration: 600.ms, curve: Curves.easeOutBack)
          .fade(duration: 400.ms),

          const Spacer(flex: 1),

          Text(
            item.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          )
          .animate()
          .fadeIn(duration: 600.ms, delay: 200.ms)
          .moveY(begin: 20, end: 0),

          const SizedBox(height: 16),

          Text(
            item.description,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          )
          .animate()
          .fadeIn(duration: 600.ms, delay: 400.ms)
          .moveY(begin: 20, end: 0),

          const Spacer(flex: 3),
        ],
      ),
    );
  }
}

class _OnboardingItem {
  const _OnboardingItem({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;
}