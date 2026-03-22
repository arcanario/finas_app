# Regras do Projeto Finas App

Este documento descreve, de forma ampla e detalhada, as regras e convenções do
projeto **Finas App**. O objetivo é padronizar o desenvolvimento, manter a
consistência do código e facilitar a manutenção.

## 1) Organização do projeto

Estrutura geral (resumo):

- `lib/`: código fonte do app Flutter.
- `lib/features/`: funcionalidades (feature-first).
- `lib/core/`: utilitários e serviços de base.
- `lib/shared/`: componentes e widgets reutilizáveis.
- `lib/models/`: modelos de domínio comuns.
- `android/`, `ios/`, `web/`, `macos/`, `linux/`, `windows/`: plataformas.
- `test/`: testes automatizados.
- `pubspec.yaml`: dependências e assets.

Regra principal: **organizar por feature**. Tudo que for específico de uma
funcionalidade deve ficar em `lib/features/<feature>/`, incluindo:

- `data/`: repositórios, fontes e persistência local.
- `domain/`: modelos e entidades.
- `presentation/`: páginas e widgets de UI.

## 2) Padrões de UI e UX

### 2.1 Calendário

- A funcionalidade de calendário foi removida do app.
- O acesso rápido “Limites” exibe as informações de limites **na tela Home**.
- A tela de **Limites** permanece como antes, sem a visão do calendário.

### 2.2 Estilo e cores

- Preferir tons claros de fundo.
- Texto deve manter contraste forte (ex.: preto ou quase preto).
- Elementos de destaque usam a cor do limite escolhida pelo usuário.
- Não deixar textos com cor semelhante ao fundo.

### 2.3 Ícones

- Ícones usam a biblioteca `phosphor_flutter`.
- Preferir ícones consistentes e modernos da mesma família.

### 2.4 Animações

- Usar Rive e Lottie para estados vazios e reforço visual.
- Animações não devem ter fundo: **somente o ícone/forma**.
- Se a animação tiver fundo embutido, substitua por outra sem fundo.

### 2.5 Modais

- Todos os modais devem ser **bottom sheets** (sobem de baixo).
- Estilo moderno: drag handle, bordas arredondadas e bom espaçamento.
- Devem fechar ao tocar fora e permitir arrastar para fechar.

### 2.6 Ícone do app

- O ícone do app é **fixo** e usa `assets/brand/logo.png`.
- Não usar ícone dinâmico por saldo/renda.

### 2.7 Splash screen

- Usar a **splash nativa do Android** com a logo fixa.
- Mostrar uma **splash Flutter** por 5s para exibir a imagem dinâmica:
  - `richOldman.png` se saldo >= 50% do total de rendas.
  - `oldMan.png` caso contrário.

## 3) Regras de negócio

### 3.1 Renda

- Uma renda é obrigatória para usar o app.
- A renda possui: nome, valor e dia de reset.
- O dia de reset define o ciclo mensal principal da renda.
- **Período de Renda**: Um período inicia às 00:00:00 do dia de reset definido (ou dia útil correspondente) e termina às 23:59:59 do dia anterior ao próximo reset. Isso evita sobreposição de gastos entre períodos.
- Ao editar uma renda, o saldo deve ser ajustado pela diferença do valor
  (ex.: 1000 → 1500 soma +500; 1000 → 800 subtrai 200).
- Alterações de valor e reset valem apenas para o mês atual e os próximos.
  Meses anteriores permanecem com o valor anterior (somente o nome muda).

### 3.2 Gastos

- Todo gasto pertence a uma renda.
- Gastos podem ter categoria e estabelecimento.
- Gastos podem ter **palavras chave** (tags).
- Gastos alimentam os totais do mês selecionado na Home.
- **Edição**: Deve ser feita via `showEditExpenseModal` (Bottom Sheet centralizado), permitindo alteração de todos os campos (Renda, Categoria, Estabelecimento, Valor, Data, Recorrência, etc).
- **Interação em Listas**: Itens de gasto em listas (Home, Gastos, Filtros) não devem usar `onTap` no `ListTile` para edição. Em vez disso, devem exibir botões explícitos no `trailing`:
    - **Ícone de Edição**: Abre o modal de edição.
    - **Ícone de Lixeira**: Abre um diálogo de confirmação para exclusão direta.
- **Confirmação de Exclusão**: Toda exclusão de gasto (seja pela lista ou por dentro do modal de edição) deve obrigatoriamente solicitar confirmação do usuário via diálogo de alerta.

### 3.5 Palavras chave

- Palavras chave podem ser usadas em **gastos** e **estabelecimentos**.
- Devem ser gerenciáveis em **Configurações** e na tela de **adicionar gasto**.

### 3.3 Limites

- Limites podem ser **gerais** (sem categoria) ou por **categoria**.
- Limites possuem: valor, cor, período e se são recorrentes.
- Tipos de período:
  - **Mensal**: reseta no dia escolhido (ou no dia da renda).
  - **Semanal**: reseta no dia da semana escolhido.
  - **Personalizado**: reseta a cada `N` dias.
- Recorrência:
  - Se o limite for recorrente, ele se repete indefinidamente.
  - Se não for recorrente, ele vale do início até o fim do período.
- O valor “ainda pode gastar” por limite é calculado como:
  - `limite - gasto do período`, nunca abaixo de zero.
- O total “ainda pode gastar” é a soma dos restantes de todos os limites ativos.

### 3.4 Seleção de renda

- A renda selecionada controla o dashboard, limites e gastos exibidos.
- Ao trocar a renda, todas as informações da Home devem atualizar.

## 4) Regras de limites financeiros

### 4.1 Tipos de limites

- **Mensal**: reseta no dia escolhido (ou no dia da renda).
- **Semanal**: reseta no dia da semana escolhido.
- **Personalizado**: reseta a cada `N` dias.

### 4.2 Recorrência

- Se o limite for recorrente, ele se repete indefinidamente.
- Se não for recorrente, ele vale do início até o fim do período definido.

### 4.3 Cores

- A cor do limite é escolhida pelo usuário.
- A UI deve aplicar a mesma cor, com saturação visível.

## 5) Persistência e dados

- Dados locais são persistidos com **Hive**.
- Repositórios ficam em `lib/features/<feature>/data/`.
- Modelos principais ficam em `lib/features/<feature>/domain/`.

### 5.1 Importação de dados

- A opção **Importar dados** fica em **Configurações**.
- O modal de importação é um bottom sheet informativo.
- Antes de iniciar a importação, exibir **alerta de confirmação** informando que
  os dados atuais serão sobrepostos.
- O app aceita apenas **XLSX** completo com abas de renda, gastos, limites,
  categorias, estabelecimentos, palavras-chave e configurações.
- Ao importar, **todos os dados existentes no app são apagados e substituídos**
  pelos dados da planilha.
- Quando a renda não é informada, o app usa a **renda selecionada** nas
  configurações como padrão.
- A planilha modelo fica em `assets/templates/modelo_finas.xlsx`.
- O botão **Planilha modelo** compartilha/baixar o arquivo modelo para o usuário.
- Ao iniciar a importação, exibir uma **barra de progresso** bloqueando o uso do app
  até finalizar a atualização dos dados.
- A planilha modelo **XLSX** possui a aba **Instrucoes** com formatos e exemplos.
- Datas devem estar no formato **dd/MM/aaaa** (ex.: 18/02/2026).
- A coluna `regra_reset` (rendas) aceita: **Personalizado**, **1º dia útil** e
  **5º dia útil**.
- Em **Limites**, use:
  - `dia_semana_reset` quando `tipo` for **Semanal** (1=Segunda ... 7=Domingo).
  - `intervalo_dias` quando `tipo` for **Personalizado** (número > 0).
  - `recorrente`: **true** | **false** | **1** | **0** | **sim** | **nao**. Se true, o limite se repete indefinidamente.
- Campos numéricos devem impedir a digitação de valores negativos.
- Modais devem usar botões grandes (padrão pill) e espaçamento generoso.
- A tela de **Termos de uso** deve existir em `/terms`, explicando que o app
  não usa banco externo e não coleta dados pessoais.

### 5.2 Exportação de dados

- A opção **Exportar dados** fica em **Configurações**.
- O modal de exportação oferece **XLSX** completo com abas (rendas, gastos,
  categorias, estabelecimentos, limites e configurações).
- Os arquivos exportados são compartilhados via `share_plus`.
- Datas exportadas usam o formato **dd/MM/aaaa**.
- Em `regra_reset`, a exportação usa **Personalizado**, **1º dia útil** e
  **5º dia útil**.

## 6) Formatação e padrões de código

### 6.1 Estilo

- Preferir código claro e legível.
- Evitar lógica duplicada.
- Usar funções auxiliares quando houver cálculos repetitivos.

### 6.2 Lints

- O projeto utiliza `flutter_lints`.
- Sempre corrigir alertas de lint depois de alterar arquivos.

## 7) Regras de navegação

- Rotas são gerenciadas via `go_router`.
- A navegação deve ser simples e previsível.
- Após salvar edição de limite, deve retornar para a tela de limites.
- O dashboard mantém os gráficos e a seção de **limites** via acesso rápido.
- A seção de limites na Home deve mostrar:
  - Quanto ainda pode gastar por limite.
  - Animações sutis para tornar a visualização mais dinâmica.
- O informativo de gastos na Home deve se chamar **Gastos totais**.
- A Home possui uma tela de edição com arraste para reordenar os 4 blocos:
  - **Renda**, **Informativos**, **Acesso rápido**, **Dados**.
- Dentro de **Informativos** e **Acesso rápido**, o usuário pode reordenar os itens.
- O usuário pode **pinar** um acesso rápido como padrão ao abrir a Home.
- O pin define o padrão apenas ao abrir o app; após clicar em um acesso rápido,
  ele passa a ser o novo padrão durante a navegação.
- A tela de edição possui botões **Salvar alterações** e **Voltar** no final.
- A troca de mês fica fixa no topo da Home, fora do bloco de Renda.
- O acesso rápido que abre a seção de informações deve se chamar **Dados**.
- No bloco **Dados**, o título "Dados" não aparece; apenas o subtítulo.
- O subtítulo do bloco **Dados** deve ter tamanho equivalente ao título "Acesso rápido".
- O bloco **Dados** deve ter subtítulo dinâmico:
  - **Gráficos** quando mostra os gráficos.
  - **Uso de limites** quando mostra limites.
  - **Últimos gastos** quando mostra gastos.
- Na aba **Gráficos** da Home:
  - Deve haver um botão de edição no canto direito do subtítulo.
  - O usuário escolhe quais gráficos aparecem e a ordem.
  - A tela de edição deve ter botões **Salvar alterações** e **Voltar**.
  - Gráficos disponíveis:
    - Gastos por categoria
    - Gastos por dia
    - Acumulado no mês
    - Gastos por dia da semana
    - Top categorias
    - Top estabelecimentos
- A seleção de **temas** fica em Configurações:
  - 5 temas (3 escuros, 2 claros) incluindo o padrão **Dark Azul**.
  - A seleção afeta **toda a interface**, incluindo gráficos.

## 8) Padrões de componentes

- Widgets compartilhados devem ficar em `lib/shared/widgets`.
- Exemplo: `AppSelect`, `App3dIcon`.

## 9) Boas práticas de UX

- Mensagens claras de erro e sucesso.
- States vazios devem orientar o usuário (com animações e texto).
- Evitar termos técnicos para o usuário final.

## 10) Observações finais

- Sempre testar com limites semanais, mensais e personalizados.
- Manter consistência visual em todas as telas.

---

Documento mantido para padronização e referência do **Finas App**.
