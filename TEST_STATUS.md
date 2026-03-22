# Status dos Testes - Finas App

Este documento detalha o estado atual da cobertura de testes do projeto, incluindo testes de unidade, integração (UI) e End-to-End (E2E).

## 1. Testes de Unidade e Repositórios (Data & Domain)
Estes testes validam as regras de negócio puras e a persistência com Hive.

| Feature | Arquivo | Status | Observações |
| :--- | :--- | :--- | :--- |
| **Core** | `app_theme_test.dart` | ✅ Passando | Valida esquemas de cores. |
| **Incomes** | `income_test.dart` | ✅ Passando | Cálculo de períodos e resets. |
| | `income_repository_test.dart` | ✅ Passando | CRUD no Hive. |
| **Expenses** | `expense_test.dart` | ✅ Passando | Modelo de gastos e recorrência. |
| | `expense_repository_test.dart` | ✅ Passando | Persistência de gastos. |
| **Categories** | `category_test.dart` | ✅ Passando | Modelo de categoria. |
| | `category_repository_test.dart` | ✅ Passando | CRUD de categorias. |
| **Limits** | `limit_test.dart` | ✅ Passando | Regras de limites semanais/mensais. |
| | `limit_repository_test.dart` | ✅ Passando | Persistência de limites. |
| | `limit_utils_test.dart` | ✅ Passando | Helpers de cálculo de limites. |
| **Establishments** | `establishment_test.dart` | ✅ Passando | Modelo de estabelecimento. |
| | `establishment_repository_test.dart` | ✅ Passando | CRUD de estabelecimentos. |
| **Keywords** | `keyword_test.dart` | ✅ Passando | Modelo de palavras-chave. |
| | `keyword_repository_test.dart` | ✅ Passando | CRUD de palavras-chave. |
| **Settings** | `app_settings_test.dart` | ✅ Passando | Modelo de configurações. |
| | `settings_repository_test.dart` | ✅ Passando | Persistência de configurações. |

---

## 2. Testes de Apresentação (UI / Widget Tests)
Testes que validam a interface e interação do usuário.

| Feature | Arquivo | Status | Problemas Identificados |
| :--- | :--- | :--- | :--- |
| **Incomes** | `incomes_page_test.dart` | ❌ Erro | O teste "Add and Delete" entra em loop infinito. Suspeita-se de animação ou `pumpAndSettle` travado. |
| **Expenses** | `expenses_page_test.dart` | ✅ Passando | Listagem de gastos. |
| | `add_expense_page_test.dart` | ✅ Passando | Form de criação de gastos. |
| | `edit_expense_test.dart` | ✅ Passando | Edição de gastos existentes. |
| **Categories** | `categories_page_test.dart` | ✅ Passando | CRUD de categorias via UI. |
| **Limits** | `limits_page_test.dart` | ✅ Passando | Listagem de limites. |
| | `add_limit_page_test.dart` | ✅ Passando | Criação de novos limites. |
| | `edit_limit_page_test.dart` | ✅ Passando | Edição de limites. |
| **Establishments**| `establishments_page_test.dart`| ✅ Passando | Gestão de estabelecimentos. |
| **Settings** | `settings_page_test.dart` | ✅ Passando | Alteração de moedas e temas. |

---

## 3. Testes End-to-End (E2E)
Testes de fluxo completo utilizando **Patrol**.

| Arquivo | Status | Fluxos Cobertos | Observações |
| :--- | :--- | :--- | :--- |
| `app_flow_test.dart` | ⚠️ Incompleto | Onboarding, Criação de Renda, Categoria, Estabelecimento, Keyword e Gasto. | O teste foi adaptado para rodar como Widget Test (sem automação nativa) devido a restrições de ambiente, mas usa a sintaxe do Patrol. |

### Fluxos Pendentes/Em Erro no E2E:
- [ ] **Onboarding**: O teste de slide/swipe às vezes falha dependendo da velocidade do `drag`.
- [ ] **Settings**: O fluxo de troca de tema precisa de seletores mais específicos para os nomes dos temas.
- [ ] **Limites**: O teste de estouro de limite (Overspending) precisa validar o texto da SnackBox de erro.
- [ ] **Delete Flows**: A limpeza de dados ao final do teste E2E (deletar tudo que foi criado) ainda não foi totalmente validada.

---

## Próximos Passos
1. **Corrigir `incomes_page_test.dart`**: Investigar por que o `pumpAndSettle` não finaliza no teste de delete.
2. **Estabilizar E2E**: Refinar os seletores do Patrol para serem menos dependentes de índices e mais baseados em chaves ou semântica.
3. **Mocar Animações**: Desabilitar Rive/Lottie durante os testes de UI para evitar timeouts.
