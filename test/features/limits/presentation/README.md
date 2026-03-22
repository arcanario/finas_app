# Testes de Limites (Limits)

Este diretório contém a suite completa de testes para a funcionalidade de limites, garantindo cobertura total das regras de negócio, lógica de datas e fluxos de interface.

## 🧪 Cobertura de Testes

### 1. Domínio (`test/features/limits/domain/`)
- **Modelo de Dados (`limit_test.dart`):** Valida criação, serialização (Map/Hive) e imutabilidade (`copyWith`).
- **Lógica de Cálculo (`limit_utils_test.dart`):** Testa a classe `LimitUtils` (extraída da UI para testabilidade):
    - **Dias para Reset (`daysToReset`):**
        - Semanal (mesmo dia, dias futuros).
        - Mensal (dia futuro, dia no próximo mês, ajuste de meses curtos como Fevereiro).
        - Personalizado (intervalos fixos de dias a partir de uma data inicial).
    - **Labels de Reset (`resetLabel`):** Formatação correta dos textos de auxílio ao usuário.

### 2. Repositório e Gerenciamento de Estado (`test/features/limits/data/limit_repository_test.dart`)
- **Sincronização com Storage:** Garante que o `LimitsNotifier` carrega dados do Hive no boot e persiste alterações imediatamente.
- **Operações de CRUD:** Valida Adicionar, Atualizar, Remover e Filtrar por ID ou Renda.

### 3. Interface do Usuário (`test/features/limits/presentation/`)
- **Página de Listagem (`limits_page_test.dart`):**
    - Estados vazios (orientação para cadastrar renda).
    - Exibição de cartões com valores formatados e tags de dias restantes.
- **Adição de Limites (`add_limit_page_test.dart`):**
    - Validação de campos obrigatórios (valor).
    - Seleção dinâmica de tipos de período (Mensal, Semanal, Personalizado) e exibição de campos específicos.
    - Seleção de categorias e rendas.
- **Edição e Exclusão (`edit_limit_page_test.dart`):**
    - Preenchimento correto de dados existentes.
    - Validação de alterações.
    - Fluxo de exclusão de limite.

## 🚀 Como rodar os testes
Para executar a suite de limites:
```bash
flutter test test/features/limits/
```
