# Testes de Tema (Theme)

Este diretório contém os testes para a identidade visual do aplicativo, garantindo consistência entre os modos claro, escuro e temas personalizados.

## 🧪 Cobertura de Testes

### 1. Unidade (`app_theme_test.dart` - Unit)
- **Modos Base:** Valida se `AppTheme.light()` e `AppTheme.dark()` retornam o `brightness` e configurações de Material 3 corretas.
- **Componentes:** Garante que botões, campos de entrada, AppBars e SnackBars possuem os arredondamentos (borderRadius 14/16) e estilos definidos no Design System.
- **Esquemas Personalizados:** Testa a geração de temas a partir de qualquer `ColorScheme` via `AppTheme.fromScheme()`.

### 2. Integração (`app_theme_test.dart` - Widget)
- **Aplicação Global:** Valida se o `FinasApp` consome corretamente o `homeThemeId` do `settingsProvider` e aplica o esquema de cores correspondente no `MaterialApp`.

## 🚀 Como rodar os testes
```bash
flutter test test/core/theme/
```
