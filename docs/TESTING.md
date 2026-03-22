# Guia de Testes - Finas App

Este guia descreve a arquitetura de testes do projeto e como executar/expandir a cobertura.

## 1. Tipos de Testes

### 1.1 Testes de Unidade (`test/features/*/domain` & `data`)
Focam em regras de negócio puras (modelos) e lógica de repositório (Hive).
- **Execução**: `flutter test test/features/incomes/domain`
- **Exemplo**: Validar se o cálculo de período de renda respeita o dia de reset.

### 1.2 Testes de Componente/Widget (`test/features/*/presentation`)
Validam a interface do usuário em isolamento, mocando o estado do Riverpod.
- **Execução**: `flutter test test/features/expenses/presentation`
- **Desafio**: Evitar `pumpAndSettle()` em telas com animações Rive/Lottie infinitas. Use `pump(Duration)` controlado.

### 1.3 Testes End-to-End (`test/e2e`)
Validam fluxos completos do usuário simulando o app real.
- **Ferramenta**: [Patrol](https://patrol.leancode.co/)
- **Execução**: `flutter test test/e2e/app_flow_test.dart`
- **Nota**: Devido ao ambiente headless, o Patrol é usado aqui com `nativeAutomation: false` para funcionar como um Widget Test de fluxo longo.

## 2. Como Rodar os Testes

Para rodar todos os testes do projeto:
```bash
flutter test
```

Para rodar uma feature específica:
```bash
flutter test test/features/incomes
```

## 3. Resolvendo Problemas Comuns

### Timeout / Loop Infinito
Se um teste travar em `00:03 +0: ...`, verifique se:
1.  Há uma animação infinita na tela (ex: Rive).
2.  Você está usando `pumpAndSettle()` em vez de `pump()`.
3.  Um `Future.delayed` no `initState` não foi avançado via `tester.pump()`.

### MissingPluginException (path_provider)
Em testes de widget, o Hive precisa de um caminho de arquivo mocado. Use o seguinte no `setUp`:
```dart
const MethodChannel('plugins.flutter.io/path_provider')
    .setMockMethodCallHandler((MethodCall methodCall) async {
  return '.'; // Retorna diretório atual para o teste
});
```

## 4. Cobertura Atual

Consulte o arquivo [TEST_STATUS.md](../TEST_STATUS.md) na raiz do projeto para ver a tabela detalhada de quais testes estão passando ou pendentes.
