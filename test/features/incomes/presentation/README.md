# Testes Automatizados - Funcionalidade de Rendas

Este diretório contém os testes de interface (**Widget Tests**) para a gestão de rendas do Finas App. Os testes validam a criação de fontes de receita, regras de reset mensal e edição de valores.

## 🧪 Pontos Testados Detalhadamente

### 1. Gestão de Rendas (`incomes_page_test.dart`)
*   **Listagem de Receitas**: Verifica se as rendas cadastradas aparecem com o nome correto e valor formatado (R$).
*   **Criação com Regras de Data**:
    *   Testa o preenchimento de nome e valor.
    *   Valida a seleção de regras automáticas como "5º dia útil".
    *   Verifica a navegação para a Home após o salvamento bem-sucedido (simulado via `GoRouter`).
*   **Edição via Modal**: Confirma que ao editar uma renda, os campos de nome e valor mensal são pré-preenchidos corretamente para alteração.

## 🛠️ Tecnologias e Bibliotecas Utilizadas

*   **Flutter Test**: Core de testes de widgets.
*   **Flutter Riverpod**: Mocking de `IncomesNotifier` para simular o banco de dados.
*   **GoRouter**: Configurado com rotas de teste para validar a navegação entre telas após ações do usuário.
*   **Intl**: Localização `pt_BR` para moeda e calendários.

## 🚀 Como Executar os Testes

Para rodar os testes desta funcionalidade:

```bash
make test-incomes
```

Ou via comando padrão do Flutter:

```bash
flutter test test/features/incomes/presentation/
```
