import 'package:flutter/material.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Termos de uso')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Última atualização: 17/02/2026',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          _Section(
            title: '1. Aceite dos termos',
            body:
                'Ao utilizar o Finas App, você concorda com estes Termos de '
                'uso. Se não concordar, não utilize o aplicativo.',
          ),
          const SizedBox(height: 16),
          _Section(
            title: '2. Finalidade do aplicativo',
            body:
                'O Finas App é uma ferramenta de organização financeira '
                'pessoal. Ele ajuda a registrar rendas, gastos, limites e '
                'categorias para facilitar o controle do dia a dia.',
          ),
          const SizedBox(height: 16),
          _Section(
            title: '3. Armazenamento e privacidade',
            body:
                'O aplicativo não possui banco de dados externo. Todos os '
                'dados ficam apenas no seu dispositivo. Não coletamos, '
                'armazenamos ou compartilhamos informações pessoais do '
                'usuário.',
          ),
          const SizedBox(height: 16),
          _Section(
            title: '4. Responsabilidades do usuário',
            body:
                'Você é responsável pelas informações inseridas no aplicativo '
                'e pelo backup dos seus dados. A equipe do app não se '
                'responsabiliza por perdas de dados causadas por exclusão, '
                'desinstalação ou falhas no dispositivo.',
          ),
          const SizedBox(height: 16),
          _Section(
            title: '5. Uso adequado',
            body:
                'É proibido utilizar o aplicativo para fins ilegais ou que '
                'violem direitos de terceiros. O uso deve respeitar as leis '
                'vigentes.',
          ),
          const SizedBox(height: 16),
          _Section(
            title: '6. Alterações nos termos',
            body:
                'Os termos podem ser atualizados a qualquer momento. Quando '
                'isso acontecer, a nova versão será exibida nesta tela.',
          ),
          const SizedBox(height: 16),
          _Section(
            title: '7. Contato',
            body:
                'Se tiver dúvidas sobre estes Termos de uso, entre em contato '
                'com o suporte do aplicativo.',
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(body, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
