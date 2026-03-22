# Testes de Gastos (Expenses)

Este diretório contém a suite completa de testes para a funcionalidade de gastos, garantindo 100% de cobertura das regras de negócio e fluxos de interface.

## 🧪 Cobertura de Testes

### 1. Domínio (`test/features/expenses/domain/expense_test.dart`)
- **Criação do Modelo:** Valida a correta atribuição de valores e tratamento de campos nulos/padrões.
- **Igualdade (Equatable):** Garante que dois objetos com os mesmos dados sejam considerados iguais.
- **Serialização (Map):** Valida a conversão de/para Map (utilizado no Hive), garantindo integridade dos dados persistidos.
- **Imutabilidade (copyWith):** Testa se a alteração de campos gera um novo objeto mantendo os dados originais.

### 2. Repositório e Lógica de Negócio (`test/features/expenses/data/expense_repository_test.dart`)
- **Expansão de Gastos Recorrentes (`expandRecurringExpenses`):**
    - Inclusão/Exclusão de gastos não recorrentes baseados no intervalo de datas.
    - Recorrência baseada na **data do gasto**.
    - Recorrência baseada na **data de fechamento da renda** (reset day).
    - Ajuste automático para meses curtos (ex: clamping para 28/29 de fevereiro).
    - Início da recorrência apenas a partir do mês de criação do gasto.
- **Gerenciamento de Estado (`ExpensesNotifier`):**
    - Carregamento inicial a partir do armazenamento local (Hive).
    - Operações de CRUD (Adicionar, Atualizar, Remover) com persistência imediata.
    - Filtragem de gastos por renda específica (`byIncome`).

### 3. Interface do Usuário (`test/features/expenses/presentation/`)
- **Página Principal (`expenses_page_test.dart`):**
    - Estados vazios (sem renda vs. com renda mas sem gastos).
    - Exibição correta da lista com valores formatados e ícones de categoria.
- **Adição de Gastos (`add_expense_page_test.dart`):**
    - Validação de formulário (campo de valor obrigatório).
    - Seleção de categoria via Dropdown.
    - Alternância (toggle) de gastos recorrentes e exibição de opções extras.
- **Edição e Exclusão (`edit_expense_test.dart`):**
    - Preenchimento automático dos dados no modal de edição.
    - Atualização de valores e fechamento do modal.
    - Fluxo completo de exclusão com diálogo de confirmação.

## 🚀 Como rodar os testes
Para executar apenas os testes de gastos:
```bash
flutter test test/features/expenses/
```
