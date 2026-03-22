# Testes Automatizados - Funcionalidade de Categorias

Este diretório contém os testes de interface (**Widget Tests**) para a gestão de categorias do Finas App. Os testes garantem a integridade da criação, listagem, edição e as regras de segurança para exclusão de categorias.

## 🧪 Pontos Testados Detalhadamente

### 1. Gestão de Categorias (`categories_page_test.dart`)
*   **Listagem de Categorias**: Verifica se as categorias existentes são renderizadas com seus respectivos nomes e cores identificadoras.
*   **Criação de Categoria**: Testa o formulário de "Nova categoria", garantindo que o campo de nome funcione e seja limpo após o salvamento.
*   **Edição via Modal**: Valida a abertura do modal de edição ao clicar em uma categoria, verificando se o nome atual é pré-preenchido corretamente.
*   **Segurança na Exclusão**: Testa o acionamento do botão de deletar. A lógica de exclusão possui uma trava de segurança que impede a deleção se a categoria estiver vinculada a gastos, limites ou estabelecimentos (validado via integração com o Hive em memória).

## 🛠️ Tecnologias e Bibliotecas Utilizadas

*   **Flutter Test**: Framework para testes de widgets.
*   **Flutter Riverpod**: Mocking de repositórios através de `MockCategoriesNotifier`.
*   **Hive**: Inicializado em diretório temporário para suportar as verificações de integridade referencial durante a exclusão.
*   **Intl**: Suporte para localização `pt_BR`.

## 🚀 Como Executar os Testes

Para rodar os testes desta funcionalidade:

```bash
make test-categories
```

Ou via comando padrão do Flutter:

```bash
flutter test test/features/categories/presentation/
```
