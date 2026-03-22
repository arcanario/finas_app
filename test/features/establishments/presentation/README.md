# Testes de Estabelecimentos (Establishments)

Este diretório contém a suite completa de testes para a funcionalidade de estabelecimentos, garantindo cobertura total das regras de negócio, persistência e fluxos de interface.

## 🧪 Cobertura de Testes

### 1. Domínio (`test/features/establishments/domain/`)
- **Modelo de Dados (`establishment_test.dart`):** Valida criação, serialização (Map/Hive), imutabilidade (`copyWith`) e a gestão da lista de `keywordIds`.

### 2. Repositório e Gerenciamento de Estado (`test/features/establishments/data/`)
- **Sincronização com Storage (`establishment_repository_test.dart`):**
    - Garante que o `EstablishmentsNotifier` carrega dados do Hive e os mantém ordenados por data de criação.
    - Valida operações de CRUD (Adicionar, Atualizar, Remover) com persistência imediata.
    - Testa a filtragem por categoria (`byCategory`).

### 3. Interface do Usuário (`test/features/establishments/presentation/`)
- **Página Principal (`establishments_page_test.dart`):**
    - **Visualização:** Exibição da lista filtrada por categoria, com nomes e palavras-chave.
    - **Estados de Erro/Vazio:** Orientação para selecionar/criar categoria quando nenhuma está disponível.
    - **Interação - Adição:** Fluxo de criação de novo estabelecimento, seleção de palavras-chave (Chips) e limpeza automática de formulário.
    - **Interação - Palavras-chave:** Abertura de diálogo para criação de novas palavras-chave diretamente da tela de estabelecimentos.

## 🚀 Como rodar os testes
Para executar a suite de estabelecimentos:
```bash
flutter test test/features/establishments/
```
