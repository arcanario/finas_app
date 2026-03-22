# Testes de Palavras-chave (Keywords)

Este diretório contém a suite de testes para a funcionalidade de palavras-chave, garantindo a integridade dos dados e a persistência correta das tags utilizadas em estabelecimentos e gastos.

## 🧪 Cobertura de Testes

### 1. Domínio (`test/features/keywords/domain/keyword_test.dart`)
- **Modelo de Dados:** Valida criação, serialização (Map/Hive) e imutabilidade (`copyWith`).
- **Integridade:** Garante que os campos obrigatórios como `id`, `name` e `createdAt` sejam processados corretamente.

### 2. Repositório e Gerenciamento de Estado (`test/features/keywords/data/keyword_repository_test.dart`)
- **Valores Padrão:** Garante que o sistema inicialize com as palavras-chave padrão (`Mercado`, `Farmácia`, `Lanches`) quando o armazenamento está vazio.
- **Sincronização com Storage:**
    - Carregamento inicial do Hive com ordenação por data.
    - Persistência imediata de novas palavras-chave.
- **Operações de CRUD:**
    - **Add:** Criação de novas tags.
    - **Update:** Alteração de nomes de tags existentes.
    - **Remove:** Exclusão de tags do estado e do disco.

## 🚀 Como rodar os testes
Para executar a suite de palavras-chave:
```bash
flutter test test/features/keywords/
```
