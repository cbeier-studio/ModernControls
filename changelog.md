# Changelog

Todas as mudanças notáveis do ModernControls serão registradas neste arquivo.

O formato segue [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o projeto adota versionamento semântico para futuras versões publicadas.

## [Unreleased]

### Added

- `TModernEditButton.ButtonDisabledImageIndex` seleciona a imagem do botão desabilitado no Inspetor de Objetos ou em execução.
- `TModernToast.OnShow` sinaliza cada exibição, inclusive a substituição da mensagem.

- `TModernListView` em **ModernControls Lists**, com moldura temática, cantos configuráveis, modos da lista LCL, ícone em três escalas e exemplo com colunas no demo.

- `TModernToast` em **ModernControls Misc**, com ícone em três escalas, mensagens semânticas em seis posições, imagens, duas ações opcionais, animação e fechamento automático configuráveis. Na aba Feedback do demo, feche um alerta para usar **Undo** ou **Restore all**.
- `TModernMainMenu` no ModernControls com itens de `TMainMenu`, tema no Win32, barra nativa no macOS, ícone de paleta e exemplo no demo.

- A paleta **ModernControls Data-aware** ganhou `TModernDBDateTimeEdit`,
  `TModernDBListBox`, `TModernDBRating`, `TModernDBCalendar`, `TModernDBSwitch`,
  `TModernDBChipsEdit`, `TModernDBChipsPanel`, `TModernDBSliderEdit` e
  `TModernDBRadioGroup`, com ícones de 24, 36 e 48 px e exemplos no demo.

- Descendentes de TModernNumberBox podem preservar o texto vazio com
  `PreserveEmptyText` para editar números anuláveis.

- SearchBox publica `ButtonDropDownMenu` e `ClearHint`. StatusBar publica `ImagesWidth`.
- ListBox ganhou `GetSelectedText`, TDINotebook ganhou métodos de fechamento e navegação e Tabs ganhou `FirstTab` e `LastTab`.

- `DescriptionFont` permite configurar a tipografia da descrição do CommandButton.

- `TModernTabSheet.Color` configura a superfície da página. O padrão
  `clDefault` acompanha a cor efetiva de `TModernPageControl.PageColor`.

- `TModernCommandButton.DescriptionWordWrap` permite quebra de linha
  na descrição. O padrão preserva a linha única com reticências.

- `TModernCommandButton` oferece descrição, chevron à direita, imagens
  e seleção opcional. Está em **ModernControls Buttons** com ícone
  em três tamanhos e tem um exemplo na aba **Buttons** do demo.

- `TModernCheckGroup` oferece escolha múltipla com `Items`,
  `Checked[Index]`, seleção inicial em `CheckedIndices` e
  `OnItemClick`. Está na paleta **ModernControls Choices** com ícone
  em três tamanhos e tem um exemplo na aba **Containers** do demo.

- `TModernRadioGroup` oferece seleção exclusiva com `Items`, `ItemIndex`,
  `OnSelectionChanged`, colunas, espaçamentos e aparência configuráveis.
  Está na paleta **ModernControls Choices** com ícone em três tamanhos e
  tem um exemplo na aba **Containers** do demo.

- CheckList ganhou `Padding`, SearchBox ganhou `ShowIcon` e PageControl ganhou `ShowPageBorder`.

- `TModernPageControl` e `TModernTabSheet` hospedam controles em páginas
  com faixa de abas configurável, cores do tema, imagens, seleção com veto,
  integração com o Designer do Lazarus e ícone de paleta em três tamanhos.
  O demo mostra duas páginas na aba **Containers**.

- `TModernNumberBox.ValueAsInteger` retorna o valor truncado e limitado ao intervalo de `Integer`.

- `TModernMemo.ScrollToEnd` move o caret e rola até o fim do texto,
  inclusive em memos somente leitura.

- `TModernMemo.CaretPos` fornece a coluna e a linha do caret, a partir de zero.
- `TModernNavDrawer` exibe chevrons para indicar destinos ocultos acima
  e abaixo quando `OverflowMode = nomScroll`.

- O EditButton publica `ButtonHint` para a dica do botão embutido.

- As abas publicam `OnTabClick`, `OnChanging`, `OnTabMove` e
  `OnTabDblClick`. `MoveTab` permite reordenar por código.

- O ColorButton publica `ShowSwatchBorder` e `SwatchBorderColor`.

- O ColorGrid publica `ShowSwatchBorder` e `SwatchBorderColor`.
- O Panel publica `EdgeBorders` para contornos com cantos retos.
- O BitButton publica `Kind`, com legenda e resultado da LCL e glifos
  antialias escalados por DPI.
- A Timeline oferece seleção por item, cores de destaque, menu de contexto
  e evento de clique.

- `TModernCard.PreviewImageFit` oferece ajuste proporcional, tamanho natural
  centralizado e esticamento da imagem da prévia.
- `HeaderColor` e `HeaderFont` configuram o cabeçalho do GroupBox e do
  ExpandPanel separadamente do corpo.

- Ícone do `TModernSplitter` em 24, 36 e 48 px na paleta **ModernControls Containers**.

- `TModernSplitter` divide painéis com o redimensionamento do `TSplitter`
  da LCL, puxador configurável, cores locais e integração com
  `TModernThemeManager`. O demo mostra a divisão na aba **Containers**.

- `TModernCard.PreviewSpacing` ajusta as margens da prévia de texto em
  ambas as posições, com padrão de 16 px lógicos por lado.

- `TModernCard` oferece `ShowButtons`, tons separados para OK e Cancel e
  `PreviewPosition` para colocar a prévia de largura integral no topo
  ou abaixo do subtítulo.
- `TModernTreeView.ItemDensity` oferece linhas normais ou compactas.

- `TModernTreeView.ReadOnly` e `SelectNodeByText` para controlar checkboxes e selecionar por texto.

- `TModernTreeView.OnFormatNodeText` permite formatar o texto exibido e
  a fonte de cada nó em execução.

- `TModernRating.DrawRating` permite compartilhar a pintura dos símbolos
  com controles hospedeiros, como a TModernGrid.

- Novo componente `TModernTreeView` (`ModernTreeView.pas`), registrado na
  paleta **ModernControls Lists** com ícone em 24, 36 e 48 px, oferecendo
  árvore hierárquica personalizável semelhante ao `TTreeView` da LCL com
  `ThemeManager`, `RoundedCorners`, `CornerRadius`, `Border`, barras
  `TModernScrollBar` (`ScrollBars`), `Images`/`StateImages` com suporte a
  HiDPI, quatro estilos de `ExpandSignType` (`mtesAngleBracket`, `mtesArrow`,
  `mtesArrowFill`, `mtesPlusMinus`), linhas de árvore, separadores,
  checkboxes integrados (`mtvoShowCheckBoxes`, `AllowGrayed`), `HotTrack`,
  `HideSelection`, `AutoExpand`, `MultiSelect`/`MultiSelectStyle`,
  `Options`, ordenação (`SortType`, `AlphaSort`, `CustomSort`, `OnCompare`),
  marca de inserção, personalização por nó (`Bold`, `TextColor`,
  `BackgroundColor`, `Enabled`, `Visible`, `Height`, `Hint`), RTL,
  streaming de nós em `.lfm` e demonstração interativa em `Demo/`.

### Changed

- No Windows, `TModernMainMenu` aplica o tema também à área livre da barra.
  Desde o primeiro clique, menus e submenus usam as janelas de
  `TModernPopupMenu`, com cantos preparados antes da exibição e sombra
  fornecida pelo compositor. No macOS e no Linux, mantém o desenho nativo.

- Novos NumberBox usam `ButtonWidth = 23`. O mínimo padrão é zero e `mntInteger` ignora as casas decimais.

- Novos editores ModernEdit e descendentes começam com `AutoSize = True`. O botão integrado do EditButton e descendentes começa com largura 23.

- O evento `TModernColorGrid.OnTokenClick` passou a se chamar `OnSwatchClick`.

- `TModernMemo.CaretPos` aceita atribuição para mover e revelar o caret.

- O tamanho inicial do ColorButton acomoda a amostra e o chevron em 32 × 16 px lógicos.

- O GroupBox usa o cabeçalho e a divisória do ExpandPanel aberto, sem chevron.

- `TModernGroupBox` desenha a legenda acima da borda superior.
  `TModernExpandPanel` desenha uma divisória sob o cabeçalho expandido.
- `TModernPanel` e seus descendentes usam `mpdpLeft` como padrão da faixa
  decorativa. Formulários antigos que dependiam do topo implícito podem
  declarar `DecorationPosition = mpdpTop`.
- O card usa o tamanho de título do tema e o tom primário para OK. Legendas,
  fontes e eventos usam os nomes OK e Cancel, com leitura dos nomes antigos.
- O StatBox usa o tamanho de KPI do tema para o valor e uma descrição
  dois pontos menor que a fonte base.

- `TModernScrollBox` publica `Border` (`TPen`) no lugar de `BorderStyle`.
- `TModernTabs` expõe apenas a coleção `Tabs` para editar abas.
- `TModernColorButton.SwatchColor` passa a se chamar `SelectedColor`.
  Propriedades herdadas de imagem, agrupamento, ação primária e menu da
  lista de exclusão foram ocultadas no Inspetor de Objetos desse componente.

- `TModernEdit` e `TModernMemo` permitem usar o fundo local em runtime com tema ativo.

- `TModernColorGrid` começa com as mesmas 15 cores de `TModernColorButton`
  em cinco colunas.

- As propriedades `TokenAutoSize`, `TokenColor`, `TokenShape` e
  `TokenSize` das amostras em `TModernColorGrid` e `TModernColorButton`
  passam a usar o prefixo `Swatch`. Os demos foram migrados.
- Um painel da barra de status usa `Spring` para ocupar o espaço restante.

- `TModernScrollBar.DraggingThumb` expõe o estado do arraste para os
  consumidores de `OnScroll`.

- `TModernScrollBar.ThumbTracking` permite atualizar a posição só ao
  soltar o puxador. O modo contínuo segue como padrão.

### Fixed

- `TModernMemo.OnKeyPress` recebe ASCII imprimível e as teclas Enter e Tab tratadas pelo memo, com suporte a veto e substituição.
- `TModernSearchBox.OnKeyPress` recebe `#13` antes da pesquisa por Enter. Atribuir `#0` cancela a busca explícita e a inclusão no histórico.

- `TModernEdit` e descendentes passam a encaminhar ASCII imprimível a `OnKeyPress`, respeitando `KeyPreview`, substituição e cancelamento com `#0` sem duplicar a inserção.

- Em `TModernStatusBar`, o progresso linear com `ContentWidth = 0` acompanha a largura útil do painel. A prévia estática no designer evita deixar controles de progresso após trocar o tipo ou excluir o painel.

- Corrigido o ciclo de redimensionamento do editor interno de
  `TModernChipsEdit` com altura automática em Cocoa.

- A largura de editores com legenda à esquerda acompanha a escala da tela.

- `TModernEdit` volta a habilitar e executar a colagem de texto copiado ou
  recortado por outro editor no mesmo processo no Windows.

- A CheckList oculta a barra de rolagem no Designer quando os itens cabem.
- O PopupMenu usa uma coluna comum para imagem e marcador. A marca de seleção ou de rádio tem prioridade.

- Ao clicar numa aba do PageControl no Designer, a soltura do botão
  volta ao IDE. A faixa e o TabSheet compartilham o menu de páginas
  com inserção, exclusão, reordenação e submenu de seleção.
- Os cantos arredondados do ModernPanel no Designer Cocoa usam a
  cor efetiva do TabSheet.

- `TModernRadioGroup` e `TModernCheckGroup` ajustam o tamanho a partir
  do conteúdo com `AutoSize`, evitando o loop de layout. Em grupos baixos,
  o espaçamento vertical cede espaço às opções e os rádios continuam
  desenhando o indicador e a legenda em linhas compactas.

- O Designer reconhece a página ativa do PageControl ao inserir componentes e permite abri-la clicando na aba.

- O ícone à esquerda de ModernEdit e descendentes usa as dimensões
  da resolução HiDPI selecionada pela lista. Os botões do SearchBox
  desenham a resolução selecionada diretamente quando ela cabe.

- No Cocoa, os cantos arredondados do painel preservam o fundo do pai
  quando `Corners` inclui também cantos retos.
- O RadioButton com `AutoSize = True` usa a altura necessária para a
  legenda e o círculo, com margens verticais menores.

- O NumberBox independente exibe zero por padrão e o restaura ao limpar
  o texto. `DecimalPlaces > 0` ativa a formatação decimal mesmo com
  `ValueType` padrão. Alterar as casas ou o separador atualiza o valor exibido.

- Alterar `Images` do EditButton em execução atualiza a lista do botão embutido.
- Os botões visíveis do ButtonPanel compartilham a altura do mais alto.

- O SearchBox recupera o foco após `OnChange` no formulário ativo.
- O Hyperlink com `AutoSize` ajusta a altura ao texto e à imagem, sem
  a altura mínima de 32 px lógicos.

- Os tipos do BitButton desenham símbolos monocromáticos próprios com
  antialiasing na cor efetiva da legenda.
- Os dois seletores de cor da ParchmentToolbar exibem contorno na amostra.

- O GroupBox reserva a área da borda e mantém filhos livres dentro do conteúdo.

- O painel interno `Content` do ExpandPanel sai da lista do Editor de Âncoras.

- No Designer, filhos do `TModernExpandPanel` são inseridos no ponto
  clicado e podem ancorar ao próprio painel. As âncoras usam a área expansível
  em execução. Formulários antigos preservam a posição dos filhos.

- O GroupBox reposiciona filhos livres que invadiriam a faixa da legenda.
- O Card oculta a prévia de imagem vazia também no Designer.

- O `TModernHyperlink` com `ParentColor = True` acompanha a pintura de
  contêineres personalizados, evitando um retângulo de fundo atrás da legenda.

- O texto de nós do `TModernTreeView` é medido com a fonte final da pintura, evitando o corte do negrito no espaço disponível.

- As barras internas de `TModernTreeView` ficam ocultas no Form Editor.
- Operações com nós de outra árvore preservam a integridade das duas coleções.

- A remoção de abas por `TModernTabs.Items` desvincula cada item antes
  de liberar seu badge e atualiza a seleção depois da remoção.

- Reduzida a folga vertical de `TModernCheckBox` com `AutoSize=True`.

- Manter a trilha de `TModernScrollBar` pressionada repete a rolagem
  em passos de `LargeChange`.

- O demo ModernEdit usa as paletas Xolmis já registradas, evitando a
  duplicação de nomes ao carregar o formulário.

- `TModernSwitch.Transparent=True` acompanha a pintura de contêineres
  personalizados no Windows, inclusive com tema ativo.

- O drawer acomoda a altura das imagens e reduz proporcionalmente ícones que excedem o espaço disponível.

- `TModernPanel.Tone` usa as cores do tema ativo e repinta os controles
  filhos ao trocar de tom. `mstMiddleSurface` usa `SurfaceColor`.

- Os rótulos de `TModernEdit` acompanham a cor sólida de `TBCPanel.Background`.
- `TModernHyperlink` e `TModernSwitch` mantêm o fundo do contêiner com
  `ParentColor=True`, inclusive com tema ativo.

- `Header.Avatar` e `Footer.Avatar` em `TModernNavDrawer` agora sincronizam o
  estado de design com a gaveta e usam `TClassPropertyEditor` no registro de
  design-time, exibindo `(TModernNavAvatar)` e expandindo suas subpropriedades
  no Inspetor de Objetos do Lazarus sem perder o streaming inline no `.lfm`.

- Os índices de imagem de `TModernEdit` e `TModernSearchBox` listam as
  imagens atribuídas a `Images` no Inspetor de Objetos.

- No Windows, a moldura interna do menu acompanha o recorte `RoundSmall` da janela.

- O menu usa cantos `RoundSmall` no Windows.

- O menu de excedentes do NavDrawer abre ao lado do drawer, com preferência
  pela direita.
- Menus desenhados pelo `TModernPopupMenu` usam sombra mais compacta no Cocoa.

- O slider oculta os botões de passo enquanto `RangeMode` está ativo.

- Os símbolos − e + do slider usam traços simétricos suavizados na
  escala do canvas.
- O slider de `mspkSlider` ocupa a área útil inteira do painel.

- Seletores de cor sem legenda na toolbar Parchment usam o tamanho
  calculado pela toolbar, corrigindo o ciclo de redimensionamento.

- No Cocoa, o `TModernMemo` repinta a faixa que a barra horizontal ocupava
  quando a barra é ocultada.

- O `TModernToggleButton` distingue `cbGrayed` com um preenchimento pressionado mais suave.

- Glifos do `TModernBadge` usam antialiasing na escala do canvas, com
  pares direcionais espelhados e geometria simplificada nos menores tamanhos.

- A trilha e os puxadores do `TModernSliderEdit` passam a usar as cores
  desabilitadas quando o editor é desabilitado.

- `TModernBadge` aplica os tons do tema em todas as variantes e tamanhos.
  Badges embutidos acompanham a paleta do botão ou das abas. A variante
  suave usa a superfície do hospedeiro e a sólida aplica as cores
  temáticas de texto com fallback por contraste.

- O slider embutido acompanha o fundo do editor. A grade do dropdown
  de cores pinta até as bordas da janela, e as janelas de dropdown do
  Cocoa recortam os cantos. Rolar fora do popup fecha a janela e
  preserva o valor anterior.

- `TModernEdit` e seus descendentes recompõem o fundo dos rótulos em Cocoa.
  Os rótulos, inclusive os data-aware, acompanham a paleta do editor e são
  invalidados na troca de tema. A mensagem usa a cor de erro da paleta
  quando `InvalidColor` está no padrão.

- O botão **Add color…** mantém sua posição quando `TModernColorGrid` é
  alinhado ao cliente de um popup com ajuste automático de tamanho.

- No Windows, a área dos rótulos de `TModernEdit` usa a superfície do
  contêiner quando `EditLabel` ou `MessageLabel` está visível.

- No Cocoa, clicar fora do `TModernPopupMenu` fecha toda a cascata, inclusive
  ao clicar de volta na janela que abriu o menu.

- Corrigidos o dimensionamento e a pintura de chips de filtro selecionados.
  A largura inválida podia interromper a abertura de **Others** no demo e no Designer.

- No macOS, o menu usa uma janela transitória de cantos arredondados que
  preserva o foco e fica fora do menu Janela e do ciclo de janelas.

- Os glifos dos botões de `TModernParchmentToolbar` usam antialiasing
  com cobertura alfa na escala efetiva do canvas.

- Corrigidos o tamanho e o recorte dos glifos da toolbar Parchment.
- O editor Parchment recorta texto e seleção dentro da moldura e mantém
  a barra vertical afastada da borda em documentos longos.

- `TModernParchmentEdit` implementa Backspace/Delete sem deixar o cursor
  entre os substitutos de um caractere UTF-16, invalida layout e cache ao
  trocar fonte de código/imagens e mantém o documento intacto ao receber
  JSON inválido.
- O paste de Delta não descarta mais silenciosamente exceções de edição;
  conteúdo customizado inválido pode recorrer ao texto simples da clipboard.
- A barra vertical do editor Parchment fica oculta quando o documento cabe,
  e a toolbar desabilita comandos quando nenhum editor está vinculado.
- Os ícones da toolbar Parchment usam a cor efetiva do símbolo conforme o
  tema do painel, incluindo o estado desabilitado.

- Corrigida a cor de seleção no estado desabilitado (`Enabled = False` ou contêiner pai desabilitado) em `TModernButtonGroup`, `TModernColorGrid`, `TModernTabs` (`mtsBorder`, `mtsLift` e `mtsBox`) e `TModernNavDrawer`, usando tons neutros esmaecidos da paleta ativa (`EffectiveDividerColor`/`BorderColor`) ou cores neutras de sistema sem destaque ativo quando sem tema.
- Corrigida a aparência do `TModernMemo` desabilitado (`IsEnabled = False`): usa `CanvasColor` e `MutedTextColor` no tema ativo (acompanhando `TModernEdit`), fundo desabilitado distinto sem tema (inclusive no macOS onde `clWindow` e `clBtnFace` coincidem), seleção neutra e supressão da borda de foco e do cursor.
- Suavizado com anti-aliasing (supersampling 4×4 na escala efetiva do canvas via `DrawModernClock`) o ícone padrão de relógio do botão de `TModernTimeEdit`.
- Os chips não selecionados dentro de `TModernChipsEdit` passam a usar uma cor de preenchimento sutilmente distinta do fundo do campo (`EffectiveButtonColor` no tema ativo ou tom neutro derivado quando sem tema), preservando a sobrescrita explícita por `UnselectedFillColor`.
- `TModernCalendarHeatmap`, `TModernHeatmapBar`, `TModernSegmentedGauge` e `TModernRating` passam a preservar o fundo transparente do contêiner pai por padrão (sem preencher um retângulo opaco de cor de sistema sobre formulários e no Designer do Lazarus, especialmente visível no macOS/Cocoa), mantendo composição alfa suave em cantos arredondados, blocos e símbolos e acompanhando a superfície efetiva de `TModernPanel`, `TModernScrollBox` e `TModernStatusBar` quando `ParentColor = True` ou uma cor explícita quando `ParentColor = False`.
- Corrigido o `TModernSwitch` no macOS/Cocoa: a `TModernLabel` interna de legenda agora usa `csNoDesignVisible`/`csNoDesignSelectable` e texto vazio quando `ShowCaption = False` (eliminando a exibição da legenda no canto superior esquerdo no Designer), e o controle inclui `csAutoSizeKeepChildLeft`/`csAutoSizeKeepChildTop` com atualização protegida em `UpdateCaption`, corrigindo o erro `TControl.ChangeBounds loop detected` ao usar `ShowCaption = True` com `AutoSize = True`.
- `DrawModernCross` passa a preencher pixels fora do traço com `colTransparent`, eliminando o retângulo opaco de fundo atrás do símbolo `×` no Cocoa em modo escuro.
- Corrigida a largura preferida de `TModernAlert` quando ancorado nos dois lados horizontais ou alinhado (`WidthIsAnchored`): `CalculatePreferredSize` passa a retornar `Constraints.MinWidth` (0 por padrão) em vez de fixar a `Width` atual, e `DoAutoSize` preserva a largura ancorada ajustando apenas a altura. Isso elimina a rolagem horizontal residual em `TModernScrollBox` (como `scrollFeedback` no `ControlsDemo`) quando o viewport encolhe ao exibir a barra vertical ou ao redimensionar o contêiner.
- Corrigida a exibição das dicas por segmento do `TModernSegmentedGauge` no macOS (Cocoa): `MouseMove` passa a acionar `Application.ActivateHint` explicitamente (e `Application.CancelHint` ao sair de um segmento para a área livre sem `Hint` próprio), evitando que o cancelamento de dicas pendentes do widgetset Cocoa impeça o disparo de `CM_HINTSHOW`.
- Corrigido o clique do `TModernRating` no Win32: a liberação da captura do mouse antes de `MouseUp` deixou de cancelar o estado de clique, garantindo que o valor selecionado seja confirmado e preservado ao mover o cursor para fora do controle (e que o clique de limpeza reflita `0` imediatamente).
- As molduras arredondadas de `TModernEdit` e dos descendentes compõem os cantos sobre a cor efetiva do contêiner.
- A pintura dos itens de `TModernListBox` preserva os quatro cantos da moldura. A roda avança a lista primeiro e segue para o `TModernScrollBox` ancestral ao atingir o limite. Os exemplos do demo usam linhas uniformes.
- As barras dos popups de `TModernComboBox` e `TModernColorBox` acompanham o `ThemeManager` do campo.
- A rolagem vertical de `TModernChipsPanel` termina com a última linha junto à borda inferior da área visível.

- IDs, Data, seleção e aparência dos chips acompanham inserção, exclusão, troca e movimentação de itens, incluindo valores duplicados.
- O editor evita criar o menu padrão durante notificações de destruição de componentes usadas para proteger callbacks.

- `Header.ImageIndex` e `Footer.ImageIndex` de `TModernNavDrawer` listam
  as imagens de `Images` no Object Inspector.

- O Designer do Lazarus passa a tratar os controles dentro de
  `TModernScrollBox` como filhos diretos, permitindo ancorá-los ao próprio
  scrollbox. Formulários com referências a `Content` continuam legíveis
  e o recorte interno durante a execução preserva a moldura.

- Os adornos `PrefixCaption` e `SuffixCaption` de `TModernEdit` e seus
  descendentes usam `MutedTextColor` do tema ativo e recorrem a
  `CaptionFont.Color` sem tema ativo.

- A legenda de `TModernProgressBar` usa `TextColor` do tema ativo e
  volta a usar `Font.Color` quando a paleta é desvinculada.

- `TModernScrollBox` deixa de manter rolagem horizontal residual após reduzir
  o viewport com filhos esticados por alinhamento ou âncoras laterais
  explícitas em `Content`.

- `TModernScrollBox` considera os espaçamentos finais de `ChildSizing` no
  alcance automático dos dois eixos e ignora filhos ocultos no cálculo.
  Alcances manuais continuam independentes desses espaçamentos.

- `TModernScrollBox` recorta os filhos em um viewport interno, mantendo a
  borda e os cantos visíveis durante a rolagem.

- `TModernScrollBox` preserva o deslocamento dos filhos ancorados ou
  alinhados ao realinhar o layout durante a rolagem. Conversões de coordenadas,
  hit-test e `ScrollInView` usam as posições visíveis dos controles.

- `TModernScrollBox` volta a rolar pelo clique, arraste e roda nos eixos
  disponíveis no Cocoa, mesmo com as barras nativas ocultas. A rolagem
  temática também pinta toda a extensão lógica do documento e invalida os
  controles revelados para impedir faixas com a cor anterior da paleta.

- A pintura de merges retangulares passa a localizar a âncora mesmo quando ela
  está fora da linha ou coluna visível. Texto, hover e editor usam as
  coordenadas do retângulo mesclado, com clipping preservado nas zonas.

- Corrigido o loop de `TControl.AdjustSize` no `TModernChipsEdit` com
  `AutoSize`, padding e borda. A altura preferida depende da fonte e dos
  chips, enquanto a faixa interna acompanha a altura calculada.

- A barra do `TModernChipsPanel` em `mclHorizontal` fica junto à borda inferior, com espaço entre os chips e a barra.

- `TModernScrollBox` sincroniza o pincel de fundo nativo com o tema e
  invalida as janelas filhas no Win32 ao revelar conteúdo.
- Barras de progresso, editores, list box e calendário compõem os cantos
  com alfa sobre o fundo temático do contêiner.
- `TModernSlider` e `TModernStepper` usam a superfície efetiva do pai com
  `ParentColor`. O percentual do `TModernProgressRing` usa fundo transparente.
- Textos e ações de `TModernCard` e `TModernStatBox` acompanham a paleta
  mesmo com fontes personalizadas. O `AutoSize` considera os espaços entre
  seções, o padding, a largura de borda e a margem da sombra.

- Cantos de `TModernPanel`, `TModernSplitButton` e `TModernButtonGroup`
  usam o fundo do contêiner na composição alfa, inclusive sobre um
  `TModernScrollBox` temático.
- `TModernScrollBox` repinta o fundo com a cor da paleta ativa ao revelar
  conteúdo pela rolagem.

- Cantos arredondados do `TModernSplitButton` compostos com alfa.
- Fundo de `TModernCheckBox` e `TModernRadioButton` acompanha a superfície
  do painel temático pai quando `ParentColor` está ativo.

- O chevron do `TModernSplitButton` usa a mesma cor efetiva da legenda, inclusive sem menu.

- `TModernChipsEdit.AutoSize` preserva a largura e ajusta somente a altura, reservando altura para chips também quando o campo está vazio.

- Chips Filter de `TModernChipsPanel` alternam `Selected` ao clicar ou ativar pelo teclado.

- As duas partes do `TModernSplitButton` mantêm o mesmo preenchimento em todos os estados.

- A barra vertical do `TModernMemo` respeita a visibilidade no designer do Lazarus e recebe a posição à direita antes de aparecer.

- Suavizadas as bordas do círculo e do cabo da lupa padrão do `TModernSearchBox`.

- Os cinco índices de imagem de `TModernSplitButton` e o `ImageIndex` de
  `TModernHyperlink` mostram as imagens atribuídas a `Images` no Inspetor de Objetos.

- Legendas vazias do botão integrado de `TModernEditButton` e do `Badge` de `TModernButton` são preservadas ao reabrir o formulário.

- Corrigida a compilação do `TModernEdit` no Win32/Win64 ao usar explicitamente o bitmap da LCL para `Glyph`.

- Os cantos arredondados de um painel aninhado usam a cor efetiva do painel pai, inclusive com `Shadow = False`.
- Os cantos de `TModernChip` dentro de um painel usam a cor efetiva do pai também com `Elevated = False`.
- A sombra de um painel aninhado e a de um `TModernChip` elevado dentro de um painel são compostas sobre a cor efetiva do painel pai.

- `ImageIndex` do `TModernStatBox` lista as imagens de `Images` no Object Inspector. O tamanho automático do ícone acompanha a fonte da imagem.

- O fundo do `TModernStepper` respeita `Color` e `ParentColor`, inclusive com tema ativo e sem etapas.

- `TModernChip` compõe os cantos com canal alfa como `TModernButton`. O modo `Elevated` usa uma sombra gaussiana translúcida com espaço reservado no tamanho preferido.

- O `TModernPopupMenu` pinta em um controle filho que cobre a área interna da
  janela após a aplicação da moldura nativa, para corrigir as faixas sem
  pintura à direita e embaixo no Windows.

- O menu de contexto usa a unidade LCL que fornece a formatação dos atalhos.

- Memo, ButtonGroup e ListBox usam canal alfa nos cantos arredondados, preservando o fundo do pai.

- Corrigida a simetria do × no botão de limpeza do SearchBox.

- Panel, Card e StatBox compõem os cantos com alfa como o ModernButton. O Cocoa limpa a camada do painel e o Win32 mantém o fundo do pai ativo após alterações em `Color`.

- Restaurado o formato BGRA no Windows para corrigir corrupção em avatares, cantos e símbolos suavizados.

- Melhorado o desenho em HiDPI de ProgressRing, Chips, Stepper, Timeline, Breadcrumb e NavDrawer. Os chevrons do Breadcrumb têm braços simétricos.
- Panel, Card e StatBox deixam aparecer o fundo do pai no exterior dos cantos arredondados.
- Corrigidos o corte do ProgressRing nas margens e o serrilhado de marcadores e arcos de ProgressRing, Stepper e Timeline, com antialiasing independente do widgetset.
- Corrigida a composição da imagem do Avatar sobre o fundo no Cocoa.

- Corrigida a declaração de `InsertObject` dos controles de chips para a RTL do FPC 3.2.2. Uma inserção por índice com a lista cheia gera `EListError` nessa versão e preserva os itens e objetos existentes.

- Botões embutidos dos editores usam fundo e símbolo da paleta ativa. O chevron do combo da grade continua legível com o tema Dark da aplicação e o tema claro do sistema.

- O `TModernButton` centraliza o conjunto de glifo, legenda e badge, com o badge na extremidade oposta ao glifo.

- `TModernCheckBox` e `TModernRadioButton` respeitam `ParentColor` e `Color` mesmo com tema ativo, evitando um retângulo de outra cor sobre o painel.

- O `TModernHyperlink` acompanha o fundo real das abas nativas quando herda a cor do pai, eliminando o retângulo de cor diferente atrás da legenda.

- O seletor do `TModernTimeEdit` posiciona **Apply** e **Cancel** dentro da área útil. A lista e o rodapé compartilham a mesma superfície de desenho para evitar o recorte dos botões observado no Windows.

- Corrigida a compilação do setter de `TModernTimeEdit.Time` no Windows.

- O contorno de foco do `TModernSwitch` e o preenchimento da trilha compartilham a mesma suavização, eliminando a fresta entre eles. Use `ShowFocusBorder` para configurar a visibilidade do contorno.

- Bordas e símbolos de `TModernCheckBox` e `TModernRadioButton` foram suavizados no Windows para melhorar o desenho a 96 DPI.

- Corrigida a escala HiDPI das bordas da lista e do calendário, dos raios e margens da seleção do calendário e dos símbolos padrão dos editores de data e hora. Os dropdowns de cor e texto consideram a borda escalada ao calcular quantas linhas cabem.

- O badge de cada aba pode ser expandido no Object Inspector. No demo, **New document** ocupa uma linha própria e os exemplos de `TModernHyperlink` têm dimensões visíveis. O hyperlink preserva o tamanho inicial ao carregar formulários que omitem dimensões.

- O `TModernSwitch` mantém o tamanho padrão de 56 × 32 px a 96 DPI ao carregar formulários que omitem as dimensões. A aba do demo exibe rótulos e atualiza o estado ligado/desligado ao alternar os exemplos.

- Os campos ModernEdit com botão integrado podem calcular as métricas iniciais antes de receber um formulário pai.

- Editores com botão integrado podem ser criados e carregados antes de receber um formulário pai.

- `TModernCheckBox` e `TModernRadioButton` acompanham o fundo do pai por padrão. A moldura de foco começa oculta e pode ser ligada com `ShowFocusBorder`.
- Molduras arredondadas, seleção do calendário, chevrons e indicadores triangulares acompanham a escala do canvas em telas HiDPI. Aparência confirmada pelo usuário no macOS e no Windows.
- Os cantos do `TModernButton` usam bitmaps na escala do canvas em telas HiDPI, preservando o raio lógico.
- Suavização do contorno, do cabeçalho e da seleção arredondada do `TModernCalendar`. O demo abre com a seleção arredondada ativada.
- Suavização dos cantos da `TModernListBox`, do indicador de linha da grade e das setas triangulares do `TModernNumberBox`.
- `TModernEdit` suaviza os cantos do fundo e da borda sólida quando `RoundedCorners` está ativo, inclusive com borda oculta.
- O `TModernCalendar` desenha chevrons maiores e suavizados para a navegação lateral nas vistas de dias, meses e anos.
- Os chevrons de aumento e diminuição do `TModernNumberBox` usam a mesma pintura suavizada do combo.
- O raio padrão de `TModernButton` passou de 2 para 4 px a 96 DPI. O demo permite ajustar o raio, e formulários com valores explícitos preservam esses valores.
- O chevron padrão de `TModernComboBox` tem lados simétricos e traço suavizado.
- Os cantos arredondados de `TModernButton` têm bordas suavizadas com composição sobre o fundo do controle.
- Cantos externos simétricos na borda sólida do TModernCalendar, inclusive com largura maior que 1 px.
- O cabeçalho do TModernCalendar acompanha o contorno sem margem extra e o raio dos cantos externos é limitado a 4 px.
- Ocultação dos editores protegida contra reentrada de layout, que podia deixar host/editor visíveis após encerrar a edição no Windows. Transferir foco para uma barra da própria grade preserva a edição; a saída de foco é avaliada após a transferência. Correção confirmada pelo usuário no Windows; funcionamento aparente também no macOS.
- A medição do checkbox temático usa `GetDetailSizeForPPI` com o PPI atual da tela, removendo a chamada à API LCL deprecated.
- Escape cancela a edição tanto em `KeyDown` quanto em `KeyUp`, garantindo o fechamento do editor inclusive quando o widgetset consome a tecla no combo-box.
- Enter confirma o valor editado, oculta os controles de edição e devolve o foco à grade.
- Ao sair de uma célula sem alterações, o editor fecha e preserva o valor original. Mudanças de seleção por mouse, `Selection` ou `SelectCell` ocultam os controles de edição após um commit aceito.
- Colunas booleanas agora usam desenho temático LCL e alternam diretamente por clique ou Space, sem criar um editor sobreposto.
- Editores de texto usam `TCustomMaskEdit` com `AutoSize` desativado; os bounds só são atualizados quando mudam, reduzindo chamadas repetidas a `SetBounds`. O checkbox booleano não depende de editor sobreposto.
- Removida a configuração `Options := [teoEnableTextLayout]` do editor de texto: essa API não está disponível no alvo Lazarus 4.8 e não era necessária para ajustar os bounds.
- Editores de texto/lista deixam livre 1 px na borda inferior da célula para manter visível a linha de grade e respeitam o padding horizontal. Alinhamento vertical do texto permanece limitado pela API nativa LCL 4.8.

- Os botões integrados de `TModernEditButton`, `TModernComboBox`, `TModernDateEdit` e `TModernNumberBox` usam por padrão um raio derivado da moldura do editor, mantendo a margem mais uniforme nos cantos.

- O dropdown do `TModernDateEdit` solicita a mesma sombra nativa do `TModernComboBox` no Windows e no Cocoa.

- O chevron do TModernNumberBox inclui as duas pontas de forma simétrica e passa a ser o símbolo padrão.

- Centralizados os símbolos dos botões do TModernNumberBox. `ButtonSymbol` permite alternar entre setas/sinais e chevrons e `ButtonSymbolColor` ajusta o contraste. A aba do demo inclui os dois ajustes.

- No Windows, o popup aplica a largura e a altura calculadas diretamente à janela, evitando o espaço extra lateral e inferior acrescentado pela moldura.

- O chevron é desenhado no centro do botão, e a largura mínima da moldura do Windows deixa de alargar o dropdown quando o conteúdo cabe no combo.

- O dropdown mantém a largura do `TModernComboBox` quando os itens cabem e cresce conforme o conteúdo, até o limite da área útil do monitor.

- No Windows, o dropdown ocupa a área da janela sem margem superior da moldura, usa um único contorno e bloqueia o redimensionamento manual.

- O demo do `TModernListBox` oculta linhas parciais. Os cantos arredondados deixam de recuar os itens e passam a recortar sua pintura.

- O popup do `TModernComboBox` solicita cantos menores no Windows e compensa o recuo da moldura para alinhar a lista ao campo.

- A pintura dos itens do `TModernComboBox` usa explicitamente o tipo de estado da LCL, evitando conflito de compilação com a unit Windows.

- No Windows, a janela do popup do `TModernComboBox` reserva uma borda nos quatro lados e usa o estilo de moldura que o compositor pode sombrear.

- O popup do `TModernComboBox` mede a largura do texto e a altura real das linhas. No Cocoa, solicita sombra nativa e só habilita a barra vertical quando os itens excedem a área disponível.

- ↑ e ↓ abrem a lista do `TModernComboBox` também no modo editável e movem o destaque inicial na direção pressionada.

- Corrigido o conflito entre tipos de retângulo da LCL e da unit Windows que impedia compilar o `TModernComboBox`.

- No Windows, o segundo clique na seta usa o estado físico do botão do mouse para reconhecer o fechamento antes que o clique chegue à LCL.

- O ajuste automático de altura do `TModernEditButton` e do `TModernComboBox` preserva a posição do botão integrado e evita o ciclo de layout ao abrir o demo.

- `TModernComboBox` publica `BorderSpacing` para que o Lazarus carregue o espaçamento gravado no formulário do demo.

- Os combos do demo ajustam a altura à fonte, ao padding e à borda para evitar o corte de letras com descendentes.

- O botão de seta do `TModernComboBox` solicita a abertura após o processamento do clique e protege o popup contra desativação durante a transferência inicial de foco.

- Clear, Undo e Redo preservam valor e seleção quando o editor está desabilitado.

- Removido o registro global do TModernEdit na inicialização da unidade. Command+setas navega pelos extremos da linha no macOS e Ctrl+Alt preserva a entrada por AltGr.

- Proteção de Enter e Escape durante composição IME no editor Win32, inclusive na soltura após o fim da composição.

- Correções de compilação Win32, entrada de emojis suplementares e AutoSize somente vertical confirmadas pelo usuário no Windows em 2026-11-10; validação completa de IME/acessibilidade e matriz por arquitetura permanece separada.

- Chamadas geométricas do TModernEdit qualificadas como Types.Rect para não colidir com o tipo RECT importado pela ponte Windows, que impedia compilar a unidade no Win32/Win64.

- Corrigida a referência ao callback da ponte Win32 do TModernEdit: getter SUBCLASSPROC evita a ambiguidade de @NomeDaFuncao dentro do próprio callback, que causava erro de compilação por Pointer incompatível em RemoveWindowSubclass.

- Após confirmação de que o seletor de emojis do Windows ainda não inseria caracteres suplementares, adicionada ponte HWND somente Win32 para pares WM_CHAR e entrada WM_UNICHAR antes do filtro da LCL. A tentativa anterior apenas por LM_CHAR não foi suficiente; novo teste com SendMessageW/ HWND real preparado, com compilação e execução Windows ainda pendentes.

- AutoSize do TModernEdit ajusta somente a altura, como TEdit da LCL; preserva largura definida por código/layout ao digitar, limpar, alterar padding horizontal e aplicar lotes.

- TModernEdit com AutoSize=True deixa de reiniciar invalidação de tamanho preferido durante Resize/caret/seleção, evitando o erro de loop; mudanças de métricas continuam ajustando o tamanho, inclusive em lote.
- TModernEdit reconstrói pares UTF-16 recebidos por LM_CHAR no fallback da LCL Win32, permitindo entrada de caracteres suplementares pelo caminho que antes não os inseria. Pares incompletos não entram no texto; eventos, limite e histórico recebem um escalar UTF-8. Confirmação com seletor real de emojis do Windows ainda pendente.

- MaxLength não insere fragmentos de grafemas; se nenhum grafema de entrada couber, preserva a seleção e o valor em vez de apagá-los. Text existente e a unidade em pontos de código não mudam.

- Editores inplace de texto/número, lista e data acompanham scroll nos dois eixos usando coordenadas da célula inteira e host comum de recorte. Ao sair do viewport ficam ocultos com o candidato preservado; voltar restaura o editor, e veto ao commit revela novamente a célula.
- TModernEdit não cria seu menu padrão durante notificações de destruição do controle/proprietário, evitando falha ao liberar o editor da grade.

- Editor moderno inplace da TModernGrid e seu host de recorte usam a área interna do CellRect, reservando as linhas de grade conforme espessura e visibilidade, evitando cobrir o divisor à direita e os demais lados. Células sem área útil não tentam focar o editor oculto.

- Demo da grade volta a compilar após remover a declaração órfã HeaderMenuClick, que não tinha implementação nem referência no formulário.

- CaretColor=clDefault do TModernEdit resolve a cor efetiva da fonte, inclusive Font.Color=clDefault, em vez de deixar o brush usar a cor padrão de fundo e tornar o caret invisível.

- AutoSelect do TModernEdit mantém seleção completa no primeiro clique ao receber foco; arraste deliberado passa a selecionar a partir do ponto inicial.

- CharCase do TModernEdit agora preserva uma fonte com a capitalização original em runtime: retornar a ecNormal recupera o case original, incluindo trechos digitados/substituídos enquanto maiúsculas/minúsculas estavam ativos. Undo/Redo da edição também restaura essa fonte; Text serializado continua sendo o valor convertido.

- Restaurado seletor de CharCase no formulário do demo após sobrescrita, preservando as configurações do projeto do usuário; demo também demonstra PasswordChar.

- Cantos externos arredondados do TModernEdit usam a cor efetiva do Parent, resolvendo clDefault em vez de passá-lo diretamente ao Canvas, para evitar pontas brancas em fundos de formulário.

- Fundo do TModernEdit respeita RoundedCorners mesmo quando Border.Style=psClear; pintura do preenchimento separada do contorno para manter os cantos arredondados com bordas ocultas ou tracejadas.

- Demo standalone referencia ModernEdit.pas explicitamente no .lpr; documentação explica como diagnosticar unidades compiladas antigas quando propriedades novas não são reconhecidas.

- O contorno da célula ativa usa `Appearance.Focus.Style`; o padrão do pen é `psSolid`, alinhado ao valor padrão omitido pelo streaming do Lazarus.
- O retângulo de foco foi deslocado para alinhar suas bordas às linhas de grade da célula.
- Commit rejeitado pela validação mantém o editor ativo e preserva o valor original da célula.

### Changed

- Os seis temas padrão usam uma superfície superior quase branca,
  derivada de `SurfaceColor`. Os três temas claros usam
  `WindowColor = clWhite`.

- `TModernListBox`, `TModernCheckList` e descendentes usam `WindowColor` no fundo com tema ativo.

- As áreas editáveis de `TModernEdit`, `TModernMemo` e descendentes
  acompanham `WindowColor` com tema ativo.

- `TModernButtonPanel.ButtonOrder` usa quatro ordens predefinidas. Previous
  e Next sempre precedem os botões de ação. Formulários antigos com uma
  lista de nomes precisam migrar para um identificador do enum.
- `SurfaceColor` representa a superfície intermediária. Os seis temas
  padrão resolvem as cores de elevação e as superfícies primária e secundária.
- Os recuos de `ChildSizing` do `TModernButtonPanel` entram no cálculo
  do tamanho preferido.

- `HeaderSpacing` e `FooterSpacing` do `TModernNavDrawer` passam a ter
  padrão de 4 px lógicos. Use zero para recuperar o espaçamento anterior.

- Os menus internos de Tabs, NavDrawer e Breadcrumb usam
  `TModernPopupMenu` com a paleta do controle.
- `TModernPopupMenu.UseTranslucentMaterial` começa em `False`.

- `TModernComboBox` ativa `AutoComplete` por padrão. Estilos de lista
  ocultam o cursor de texto e abrem o popup ao clicar no campo.

- A paleta inicial de `TModernColorButton` tem 15 cores em cinco colunas, do índigo ao preto, sem a amostra âmbar.

- A toolbar Parchment agrupa os comandos na nova ordem, usa dois
  `TModernColorButton` para cores e um combo de Normal a Header 6.

- Os seis presets do `TModernThemeManager` incluem cor terciária e cores
  de texto explícitas para os nove tons `On...`. O demo ModernControls
  inclui amostras de estilo e tom em `TModernLabel` e alternância de
  variante nos badges com glifos.

- `AccentToneColor` passou a se chamar `PrimaryColor` e `OnAccentColor` passou a se chamar `AccentTextColor`. Os consumidores e formulários do projeto usam os novos nomes.

- `TModernDateTimeEdit` agora tem um campo e um botão, com calendário e
  roda de hora lado a lado na mesma janela. **Apply** confirma as duas
  partes juntas. A configuração de hora passa para o próprio editor.
  Formulários com propriedades `DateEdit.*` ou `TimeEdit.*` precisam de
  migração.

- As barras horizontal e vertical de `TModernMemo` usam `TModernScrollBar`
  e acompanham o `ThemeManager`.
- `TModernBadge` com `mbsSmall` usa fonte 1 pt menor que `mbsMedium`.

- O `TModernPopupMenu` suaviza chevron, tique e marca de rádio na escala
  do canvas, reduz a sobreposição entre níveis e coloca uma divisória abaixo
  de toda faixa de comandos exibida.
- `TModernPopupMenu.UseTranslucentMaterial` permite usar o material
  translúcido de menu do Cocoa, habilitado por padrão.

- `TModernPopupMenu` mantém a faixa de comandos e aplica o mesmo visual aos
  submenus em cascata, com ícones alinhados e marcas próprias para check e rádio.

- No editor de chips, Delete e Backspace removem o chip com foco e as
  setas horizontais percorrem os chips e o editor.
- `TModernBadge` com `mbsExtraSmall` usa fonte 2 pt menor.

- O `CornerRadius` padrão de `TModernParchmentToolbar` passou de 12 para 6
  px lógicos. Valores explícitos são preservados ao carregar formulários.

- A toolbar Parchment usa legendas para estilos e títulos, desloca
  os comandos diretamente por roda ou gesto horizontal e ajusta a altura
  ao quebrar linhas. O editor usa `TModernScrollBar` com o seu tema.

- `TModernParchmentEdit` e `TModernParchmentToolbar` são registrados
  pelo pacote `moderncontrols`. A toolbar usa `TModernPanel`,
  `TModernButton` e `TModernDivider` com a paleta do painel.

- `TModernThemeManager` renomeou os presets anteriores `Light` e `Dark` (paletas do catálogo Xolmis) para `Xolmis Light` e `Xolmis Dark` e substituiu `Light` e `Dark` por paletas neutras com cores padrão do sistema operacional. Novos itens criados em `TModernTheme` começam com os defaults neutros de `Light`, preservando `clDefault` nos tokens opcionais para compatibilidade com `.lfm` legados.

- `TModernChipsPanel` usa `TModernScrollBox` com barras temáticas nos dois layouts.

- A barra vertical de `TModernListBox` usa `TModernScrollBar` e acompanha o tema da lista.
- Os rótulos internos de `TModernCard` e `TModernStatBox` derivam de `TModernLabel` e recebem o gerenciador de temas do painel.

- O `ChipKind` padrão de `TModernChipsPanel` passa a `mckFilter`. Use `mckAssist` explicitamente nos formulários que precisam desse tipo.

- `TModernNavDrawer.ActionButton` passou a usar um `TModernButton` embutido.
  Os avatares de cabeçalho e rodapé usam `TModernAvatar` e podem mostrar
  foto, iniciais ou presença.

- A ação de destaque do `TModernNavDrawer` ganhou espaço acima e abaixo.

- `TModernStatusBar` passa a derivar de `TCustomControl` para hospedar
  sliders com foco de teclado. Os painéis existentes mantêm o modo de
  texto e imagem.

- `TModernNavDrawer` mostra **More destinations…** quando a lista excede
  a área disponível. O acionador abre um menu com os destinos ocultos.
  `OverflowMode = nomScroll` mantém a navegação por rolagem.

- O ícone do `TModernScrollBox` mostra barras de rolagem nos dois eixos.

- `TModernSlider.ThumbBorderWidth` passa a iniciar em 2 px lógicos.

- `TModernNumberBox.MinValue` e `MaxValue` começam em zero. Com ambos em
  zero, o controle aceita toda a faixa do tipo. Formulários legados
  com um único limite preservam a faixa anterior.

- O formulário do demo da grade deixa de gravar dimensões de cliente e
  páginas obsoletas nos scrollboxes das abas de propriedades; suas métricas
  são calculadas pelo viewport atual.

- `TModernScrollBox.Content` expõe o viewport que é o `Parent` efetivo dos
  filhos; `ChildSizing` passa a configurá-lo. Âncoras de formulários antigos
  que apontam diretamente ao scrollbox são migradas ao carregar. As dimensões
  de cliente do scrollbox agora descrevem a área externa; as da área rolável
  estão em `Content`.

- `TModernScrollBox` passa a herdar diretamente de `TCustomControl`, mantendo
  as propriedades, métodos e eventos públicos de `TScrollBox` por uma
  implementação própria que usa `TModernScrollBar` nos dois eixos. O controle
  agora também oferece `BorderColor`, `ShowBorder`, `RoundedCorners` e
  `CornerRadius`, com streaming compatível com o restante do ModernControls.

- A rolagem de `TModernScrollBox` passa a deslocar os controles filhos pelas
  coordenadas da LCL e a manter o cálculo de overflow em coordenadas lógicas.
  As referências
  redundantes `HorizontalScrollBar` e `VerticalScrollBar` deixam de ser
  publicadas; somente `HorzScrollBar` e `VertScrollBar` fazem parte da API.
  A borda e os cantos arredondados agora envolvem também as faixas ocupadas
  pelas barras de rolagem.

- Os componentes do ModernControls que publicam `RoundedCorners` agora começam
  com cantos arredondados (`True`), inclusive editores, memo, calendário, grupo
  de botões e editor de chips. Formulários que serializam `False` preservam
  cantos retos.

- `TModernScrollBox` mantém as barras `TModernScrollBar` fixas como controles
  irmãos, reserva seu espaço na área cliente e sincroniza posições limitadas
  pela rolagem nativa da LCL.

- `SimplePanel` do `TModernStatusBar` passa a iniciar em `False`. Para usar `SimpleText`, grave `SimplePanel = True` explicitamente, inclusive em formulários que dependiam do padrão anterior.

- `TModernSearchBox` usa `OnButtonClick` para a ação auxiliar. Formulários antigos com `OnAction` carregam o evento em `OnButtonClick`.

- O título padrão de `TModernCard` usa a fonte do card acrescida de 5 pontos.

- `TModernCard` e `TModernStatBox` usam `TModernButton` nas ações, com tema compartilhado e ativação por teclado.

- `TModernChipsEdit` desloca toda a faixa, incluindo o editor, para acompanhar o foco sem barra visível.
- `TModernSplitButton` usa uma moldura compartilhada com divisória e remove o contorno de foco.
- `TModernSearchBox` tem lupa decorativa à esquerda, ação auxiliar configurável em `OnButtonClick` por clique ou F4 e botão de limpeza na extremidade direita. Enter dispara `OnSearch`.

- `TModernTabs` mantém a indicação de seleção sem contorno de foco. Em Border, só a aba ativa recebe sublinhado.

- O `TModernTimeEdit` usa um seletor próprio com colunas circulares de horas, minutos e segundos opcionais, sem barras de rolagem. O popup tem cores configuráveis, confirmação explícita por Enter ou Apply e a mesma sombra nativa do combo e do editor de data.

- Interface do demo ModernControls em inglês, incluindo mensagens dinâmicas e descrições de acessibilidade. A tradução pt-BR permanece como fixture de teste.

- Raio padrão do `TModernButton` reduzido de 4 para 2 px a 96 DPI.

- Demo ModernControls reúne `TModernEdit`, `TModernCalendar` e `TModernButton` em abas no formulário principal. A aba do calendário substitui a janela separada.

- Reduzido o raio dos cantos arredondados da seleção do TModernCalendar de 6 para 3 px a 96 DPI.

- O seletor de mês e ano alterna entre grades no próprio TModernCalendar. O demo inclui um TCalendar nativo ao lado para comparação.
- O dia selecionado no `TModernCalendar` mantém o preenchimento arredondado e deixa de exibir o contorno pontilhado de foco.

- `TModernCalendar` no pacote `moderncontrols`, com calendário mensal independente, cores personalizáveis, navegação por mouse e teclado e evento de confirmação da data. O demo ModernControls inclui um formulário com paleta personalizada e indicação da data ativa e confirmada.

- As colunas de lista usam `TModernComboBox` e as de data usam `TModernDateEdit` com `TModernCalendar`. A seleção no popup atualiza o candidato da célula. Os dois campos seguem a área interna e o estilo de edição da grade.

- O botão do `TModernComboBox` usa um chevron no lugar da seta preenchida.

- O dropdown do `TModernComboBox` usa `TModernListBox` para desenhar os itens, navegar e rolar a lista em linhas inteiras.

- `TModernListBox` passa a controlar itens, seleção, teclado e pintura diretamente. A implementação de coluna única usa reticências e altura uniforme, substituindo `Columns`, `ScrollWidth` e `OnMeasureItem` da versão inicial.

- `TModernComboBox` passa a usar a moldura e o botão personalizáveis do `TModernEditButton`, com uma lista popup desenhada pelo componente. O demo mostra cores coordenadas de campo, seta e lista.

- Roadmap revisado para uso em produção: identidade/projeção de linhas e API tipada antes de sort/filtros; rodapé com agregadores e escopos definidos; congelamento nos dois lados com controle de edição; autoajuste/multilinha; clipboard e persistência versionada JSON/XML/INI. Contratos propostos separados da API implementada, com dependências e critérios de aceite.
- Estabilização de TModernEdit organizada como frente própria (Unicode/IME, foco, acessibilidade e matriz por widgetset); incluídos critérios para publicação preview no GitHub, sem criar repositório, definir licença ou publicar código nesta etapa documental.

- Retiradas as tentativas de reposicionamento forçado/assíncrono e repaint síncrono dos editores após persistência da falha horizontal e relato de regressão vertical no Windows; mantido o fluxo SetBounds da LCL.

- TModernGrid usa TModernEdit como editor padrão de texto e número; o caminho TCustomMaskEdit foi removido. TextEditorKind permanece para streaming e resolve mtekNative legado para mtekModern; o demo passa a demonstrar Layout em vez de alternar backends.
- TModernEdit mantém cache do texto exibido e de larguras de prefixos, reaproveitado ao mover mouse/caret e invalidado por mudanças de texto, fonte, máscara, DPI e estados.

- ModernGrids.lpk passa a depender de moderncontrols para a integração textual; trocar TextEditorKind cancela edição textual ativa preservando o original.

- Undo do TModernEdit agrupa digitação contínua com intervalo de até 1 s, separando navegação, substituição de seleção e operações explícitas; redo restaura o grupo.
- Seleção/navegação por palavras distingue palavras, espaços Unicode e pontuação; letras, números, marcas combinantes e underscore permanecem no grupo de palavra.
- Hit-test do TModernEdit usa busca binária entre posições do texto, reduzindo medições por movimento; o case normal evita remapear repetidamente prefixos convertidos.

- Especificações de ModernControls e colunas distinguem recursos existentes de propostas, detalham propriedades/eventos, pintura, foco/popup, validação, ownership e critérios de aceite dos controles standalone/inplace.
- Planejamento antecipa prova técnica de ModernEdit, seguida por integração incremental de ModernControls; mantém DataType separado da escolha de editor e adia subclasses de coluna. Nenhum controle ou dependência de pacote foi implementado nesta etapa documental.

- Editores de texto usam `TCustomMaskEdit` com `AutoSize=False`; texto/lista ocupam a altura útil da célula menos 1 px, respeitando o padding horizontal, e o bounds do `TDateEdit` permanece inalterado nesta etapa.
- O ajuste de altura de texto/lista preserva a altura mínima inicial do controle nativo e acompanha rows mais altas; a validação visual por widgetset continua pendente.
- Roadmap e README registram que os helpers widgetset-aware da `TStringGrid` são específicos de `TWSCustomGrid`; a ModernGrid precisa de um adaptador de bounds ou editores próprios antes de retomar o redimensionamento por altura de row.
- README esclarece que `mgoMultiSelect` representa um único intervalo retangular e mostra como percorrer e remover suas rows de baixo para cima.
- Indicador de linha ocupa uma faixa opcional de 24 px; arrastar um divisor com `mgoResizeRows` altera somente aquela linha, com mínimo de 12 px pelo mouse.
- A faixa indicadora participa do layout horizontal, pintura, hit-test, seleção e posicionamento do editor.
- A pintura percorre apenas as linhas visíveis; o demo agrupa a inclusão de 10 mil linhas com `BeginUpdate`/`EndUpdate`.
- Fases 4.1–4.5 concluídas no código: Appearance/Options, fonte e imagem por coluna, menus e hover de cabeçalho, tokens e temas básicos.
- Barras de rolagem ficam dentro da margem reservada para a borda externa, que agora contorna todo o componente.
- Estilos de Appearance usam `Font.Color` no lugar de `TextColor`; padding individual por estilo foi removido.
- Demo projetado na IDE demonstra colunas booleanas e de lista, além do indicador/redimensionamento individual, fonte/imagem por coluna, menus do cabeçalho e hover configurável.
- BergSoft NextGrid e sua documentação técnica adicionados às referências; o roadmap registra provider virtual, accessors tipados compatíveis, eventos de edição, inserção em lote/rápida, resumo no rodapé e utilitários de coluna como ideias a avaliar, e marca views alternativas/colunas ricas como fora do escopo base.
- Colunas ocultas deixam de ocupar espaço e são ignoradas pela pintura, hit-test e navegação, preservando seus valores.
- A formatação `mcdNumber` afeta apenas o texto exibido e mantém o valor original da célula.
- `mcdNumber` rejeita commits inválidos; vazio é permitido por padrão e pode ser bloqueado com `AllowEmpty := False`.
- Documentação do README e roadmap alinhada ao comportamento atual e às próximas etapas previstas.

### Added

- `TModernTabs.Multiline` distribui as abas em linhas ou colunas quando
  a primeira fileira fica sem espaço.

- `TModernStatusPanel.MinWidth`, `MaxWidth` e `Spring`, e indicador
  opcional `TModernStatusBar.SizeGrip`.
- Altura automática por linhas em `TModernMemo`, configurações de
  máscara publicadas e atalho configurável em `TModernEditButton`.
- `TModernCheckList.UncheckAll`, pesquisa com atraso e histórico em
  `TModernSearchBox`, e `AutoCompleteOptions` e `StyleEx` em
  `TModernComboBoxEx`.
- `MaxTabWidth` e reordenação por arraste opcional em `TModernTabs`.

- `TModernComboBoxEx` acrescenta ao combo temático itens com imagens
  normal, selecionada e de sobreposição e recuo configurável no popup.
  A coleção `ItemsEx` está disponível no Object Inspector.
  O componente usa um ícone próprio na paleta, em 24, 36 e 48 px.

- `TModernProgressRing.Min` configura o limite inferior da faixa.

- `WindowColor` na paleta e no gerenciador para o fundo de edição.
- `TModernSwitch.Transparent` mantém visível o fundo do contêiner.

- `TModernButtonPanel.ButtonWidth` e seis eventos de clique por botão.

- `TModernPanel.Corners` permite escolher individualmente os cantos arredondados.

- Cinco cores de superfície por tema e acesso às cores resolvidas no
  `TModernThemeManager`. `TModernPanel.Tone` escolhe a superfície do painel.
- `TModernNavDrawer.Padding` configura os quatro recuos do conteúdo.
- `TModernDBDateEdit` e `TModernDBTimeEdit` exibem `TextForNull` para campos vinculados nulos.

- `TModernNavDrawer` publica `ShowBorder` (padrão `True`), `HeaderSpacing` e
  `FooterSpacing` (padrão `0`, em unidades lógicas escaladas por DPI) para
  ocultar a borda direita e controlar o espaçamento entre `Header`/`Footer` e
  `Items`.
- `TModernDBLookupComboBox` publica `ListFieldIndex` (padrão `0`), `EmptyValue`,
  `ScrollListDataset` (padrão `False`) e `LookupCache` (padrão `False`),
  completando com `NullValueKey` a paridade de propriedades de lookup com
  `TDBLookupComboBox` da LCL.

- `TModernEditButton` publica atalhos para aparência, estado, legenda e
  índice de imagem do botão embutido.
- Os combos comum e data-aware publicam eventos para preencher, medir e
  pintar itens da lista.
- `TModernSearchBox` permite ocultar cada botão e exibir a limpeza apenas
  quando o texto estiver preenchido.

- `TModernTabs.PopupMenu` permite configurar o menu de contexto.

- `TModernSlider.ShowButtons` e `TModernStatusPanel.ShowSliderButtons`
  habilitam comandos de um passo nas extremidades da trilha.

- `TModernColorButton.OnColorSelect` sinaliza cada confirmação do usuário,
  incluindo a confirmação repetida da mesma cor.

- A toolbar Parchment aplica a cor de fundo do texto e publica
  `TokenShape`, `ColorDialog`, `ShowAddColorButton`, `Images`,
  `ImagesWidth` e `ShowButtons`.

- `TModernButtonPanel` combina seis botões de diálogo configuráveis com
  ordem, visibilidade, ícones compartilhados e divisória em uma borda.
  O componente tem ícone próprio na paleta em 24, 36 e 48 px.

- `TModernButtonGroup.ShowCaption` permite ocultar as legendas dos segmentos
  e centraliza as imagens e marcas de seleção restantes.

- `TModernTheme` oferece oito fontes de texto e novos tokens de cor. `TModernLabel.Style` e `Tone` consomem a paleta ativa, inclusive na medição para `AutoSize`.

- Adicionados `TModernColorButton`, `TModernSliderEdit`,
  `TModernToggleButton`, `TModernFileNameEdit`, `TModernDirectoryEdit`,
  `TModernGroupBox`, `TModernDateTimeEdit` e `TModernExpandPanel`, com
  ícones próprios em três escalas e exemplos na página **Composite Controls**.

- A categoria **ModernControls Data-aware** ganhou `TModernDBEditButton`,
  `TModernDBNumberBox`, `TModernDBDateEdit`, `TModernDBTimeEdit`,
  `TModernDBMemo`, `TModernDBComboBox`, `TModernDBText`, `TModernDBCheckBox`
  e `TModernDBLookupComboBox`, com ícones em três escalas e exemplos em memória.

- `TModernDBEdit` vincula um editor temático a um campo de dataset e
  oferece edição com máscara, validação e restauração do valor do campo.
  A categoria **ModernControls Data-aware** do Lazarus inclui o ícone
  em três escalas. O demo mostra navegação, post e cancelamento.

- `TModernColorGrid` oferece botão opcional de adicionar cores, referência a
  `ColorDialog` e evento `OnAddButtonClick` para configurar o diálogo ou
  cancelar a abertura.

- `TModernAlert` e `TModernChip` aceitam `Glyph`. O chip também publica
  `ImageWidth` e `OnSelect`.
- `TModernComboBox` permite definir as medidas do popup, a largura de
  imagem, a ordenação, a navegação pelas setas, a abertura automática
  e as opções de autocompletar.
- `TModernColorGrid` publica `OnTokenClick` e `OnSelect`.
  `TModernSplitButton` publica `OnDblClick`, `OnContextPopup` e `OnPaint`.
- `TModernButtonGroup` oferece imagens por item, marca no segmento
  selecionado e eventos de clique e duplo clique.
- `TModernTabs.Options` controla os botões de fechar, a navegação pelo
  teclado e a notificação na atribuição de `TabIndex`.
- `TModernBadge.GlyphKind` oferece símbolos com ou sem legenda.

- Os editores ganharam modos de eco, filtro de dígitos, largura de ícone
  e rótulos configuráveis para o campo e sua mensagem. O botão embutido
  pode aparecer somente com foco.
- Número, data e hora podem bloquear entrada direta. Data aceita valor
  inicial local e restrições por data ou dia da semana. Hora aceita valor
  inicial local, formato, separador e indicadores AM/PM configuráveis.
- O memo oferece os modos de barra de rolagem da LCL e a lista expõe
  `ShowFocus` como atalho para a opção de desenhar o retângulo de foco.

- Ícones de paleta para `TModernParchmentEdit` e `TModernParchmentToolbar`
  em 24, 36 e 48 px.

- `TModernButton` ganhou as propriedades publicadas `DropDownMenu`, `ShowDropDownArrow` (padrão `True`, exibindo chevron suavizado na borda final quando `DropDownMenu` está atribuído), `ShowImage` (padrão `True`), `ShowBadge` (padrão `False`), `BadgePosition` (`TModernButtonBadgePosition`: quatro posições inline e quatro posições de canto, com espelhamento RTL), `BadgeSize`, `BadgeCaption`, `BadgeColor`, `BadgeFont` (acompanha `Font` até ser personalizada e aceita `nil` para restaurar o vínculo), `BadgeTone` e `BadgeVariant`, além do método público `DropDown`. O painel **TModernButton** do `ControlsDemo` adicionou o alternador **Show image** e a faixa **Drop-down and badge options**.

- `TModernBitButton` derivado de `TCustomControl` na paleta **ModernControls Buttons** (com ícone em 24, 36 e 48 px e editores de imagem no Object Inspector) como contraparte focável de `TModernButton`:
  - Publica `TabStop` (padrão `True`), `TabOrder`, `Default` (padrão `False`), `Cancel` (padrão `False`), `ModalResult` (padrão `mrNone`), `ShowFocus` (padrão `True`), `FocusColor` (padrão `clDefault`) e eventos LCL de foco e teclado (`OnEnter`, `OnExit`, `OnKeyDown`, `OnKeyUp`, `OnKeyPress`, `OnUTF8KeyPress`).
  - Integra-se ao contrato de diálogo da LCL (`Form.DefaultControl`, `Form.ActiveDefaultControl`, `Form.CancelControl`, `ExecuteDefaultAction`, `ExecuteCancelAction` e atribuição de `Form.ModalResult` antes de `OnClick`), além de oferecer paridade visual e funcional com `TModernButton` (`ThemeManager`, `Tone`, `Primary`, `Flat`, `RoundedCorners`, `Glyph`/`Images`/`ShowImage`, `ShowBadge`/`Badge*`, `DropDownMenu`/`ShowDropDownArrow`, `GroupIndex`/`Down`/`AllowAllUp`, `DialogChar`, `AutoSize`, RTL e HiDPI).
  - A aba **Buttons** do `ControlsDemo` inclui o painel **TModernBitButton** com alternadores **Default** e **Enabled** e teste interativo de diálogo modal.

- `TModernCalendar` ganhou suporte a datas e dias da semana desabilitados e seleção por intervalo com duração máxima configurável:
  - `DisabledDates` (`TStrings`, em formato ISO `yyyy-mm-dd` com helpers `AddDisabledDate`, `RemoveDisabledDate`, `ClearDisabledDates`, `IsDateDisabled` e `IsDateSelectable`) e `DisabledWeekDays` (`TModernCalendarWeekDays`: `mcwdSunday`..`mcwdSaturday`, padrão `[]`) bloqueiam interação, esmaecem e riscam as datas indisponíveis e são saltados automaticamente na navegação por teclado.
  - `SelectionMode` (`TModernCalendarSelectionMode`: `mcsmSingle` padrão, `mcsmRange`) habilita seleção de intervalo contínuo (`RangeStart`, `RangeEnd`, `HasRange`, `SelectingRange`, `RangeDays`, `SetRange`, `TrySetRange`, `ClearRange`) com prévia ao vivo ao mover o mouse ou as setas, cancelamento com `Esc`, extensão via `Shift` + setas, navegação entre meses preservando a âncora e pintura coordenada da faixa e dos extremos com `ThemeManager` (`RangeColor` e `DisabledDateTextColor` configuráveis localmente).
  - `MaxRangeDays` (`Integer`, padrão `0` = ilimitado) limita a duração inclusiva do intervalo em dias corridos, esmaecendo e bloqueando datas fora da janela permitida durante a seleção.
  - O painel **TModernCalendar** na aba **Selectors** do `ControlsDemo` demonstra o modo de intervalo com fins de semana e datas desabilitadas e limite de 7 dias.

- `TModernSplitButton.DropDownSpacing` (padrão `2` px a 96 DPI, escalado em HiDPI e limitado a valores não negativos) define o espaço vertical entre o botão e a abertura do `DropDownMenu`.

- Novos temas pré-definidos no `TModernThemeManager`: `Wheat Light` (baseado no tema **Campo** do catálogo de UI) e `Wheat Dark` (contraparte escura quente), somando seis presets de fábrica (`Light`, `Dark`, `Xolmis Light`, `Xolmis Dark`, `Wheat Light` e `Wheat Dark`) com divisórias, acentos e tokens semânticos preenchidos. A barra superior do `ControlsDemo` passa a exibir o seletor `Theme` (`TModernComboBox`) sincronizado com o alternador `Dark mode`.

- `TModernCalendarHeatmap` e `TModernHeatmapBar` registrados na paleta **ModernControls Gauges** (com ícones em 24, 36 e 48 px):
  - `TModernCalendarHeatmap` renderiza um mapa de calor diário (estilo gráfico de contribuições do GitHub) com eixos de meses e dias da semana, `MinDate`/`MaxDate` (com padrão automático terminando na data de hoje), `SetYear`/`SetDateRange`/`ResetDateRange` com suporte completo a anos bissextos (366 dias e 29 de fevereiro), `Orientation` horizontal/vertical, inversão de eixos (`ReverseWeeks`, `ReverseDays`), `FirstDayOfWeek`, legenda `Less`/`More`, esquemas de cor e cores por nível personalizáveis (`ColorScheme`, `ScaleMode` discreto/contínuo, `EmptyColor`, `Level1Color`..`Level4Color`, `OnGetCellColor`), `ThemeManager` (claro/escuro), dicas por dia, clique, navegação por teclado, `AutoSize`, `FitToBounds`, HiDPI e RTL.
  - `TModernHeatmapBar` renderiza uma única linha (ou coluna vertical) configurável de blocos de mapa de calor (`BlockCount` sincronizado com a coleção `Items`, além de `Values[]`, `Labels[]`, `SetValues` e `SetLabels`) para abundância/frequência por mês, ano ou localidade. Inclui `Orientation` horizontal/vertical, `Reverse`, `LabelPosition` (`mhlpAfter`, `mhlpBefore`, `mhlpInside`), `ShowValues` com contraste automático, `StretchBlocks`, `ShowLegend`, cores personalizáveis por nível ou item (`ColorScheme`, `ScaleMode`, `Item.Color`, `OnGetBlockColor`), `ThemeManager`, dicas por bloco, clique, teclado, `AutoSize`, HiDPI e RTL.
  - A aba **Feedback** do `ControlsDemo` inclui exemplos interativos dos dois componentes.

- `TModernColorGrid.ShowCaption` (padrão `False`) exibe `DisplayText` centralizado dentro de cada amostra de cor, junto com a publicação de `Font` e `ParentFont`. Legendas longas que excedem a largura útil da amostra (considerando a corda inscrita no modo circular) são reduzidas aos primeiros 3 caracteres UTF-8, com ajuste automático de altura da fonte quando necessário, e a cor do texto é calculada dinamicamente via `ModernContrastColor` (texto claro sobre amostra escura e escuro sobre amostra clara; `clNone` contrasta com a superfície ativa). A aba **Selectors** do ControlsDemo inclui o alternador **Show caption**.

- Publicadas propriedades de layout da LCL faltantes em componentes do ModernControls, completando a cobertura em todos os controles visuais registrados: `BorderSpacing` em `TModernAvatar`, `TModernChipsEdit` e `TModernChipsPanel`; `Constraints` em `TModernProgressRing`, `TModernBadge`, `TModernCheckBox`, `TModernRadioButton`, `TModernSlider` e `TModernNavDrawer`; e `BorderSpacing` e `Constraints` em `TModernChip` e `TModernHyperlink`.

- `TModernCheckList` derivado de `TModernListBox` na paleta **ModernControls Lists** (com ícone em 24, 36 e 48 px) para listas com checkboxes por item. Compatível com a API de referência de `TCheckListBox` (`Checked[]`, `State[]`, `ItemEnabled[]`, `Header[]`, `AllowGrayed`, `HeaderBackgroundColor`, `HeaderColor`, `Toggle`, `CheckAll`, `Exchange`, `OnClickCheck`) e estendido com `CheckedItems`, `CheckedCount`, `GetCheckedItems`, `CheckedIndices`, `CheckOnClick`, `ReadOnly`, `CheckBoxRect`, `CheckWidth`, métricas e cores de checkbox, `OnCheckChanging` (com veto), `OnItemCheck`, preservação de metadados em operações de `Items` (incluindo `Sorted`), streaming `.lfm`, HiDPI, RTL, `ThemeManager` e exemplo interativo na aba **Selectors** do ControlsDemo.

- `TModernRating` derivado de `TCustomControl` na paleta **ModernControls Choices** (com ícone em 24, 36 e 48 px) para exibição e edição de avaliações com 3 a 5 símbolos (`Max`) nas formas estrela (`mrsStar`, padrão), coração (`mrsHeart`) e círculo (`mrsCircle`). Suporta notas inteiras ou meio ponto (`AllowHalf`), limpeza opcional (`AllowClear`), `ReadOnly`, `ShowFocus` (para ativar/desativar o desenho da borda de foco, preservando leitura legada de `ShowFocusBorder`), cores uniformes configuráveis (`ActiveColor`, `InactiveColor`, `HoverColor`, `BorderColor`, `BorderWidth`, `DisabledColor`, `FocusColor`), anti-aliasing nativo sem dependências externas, HiDPI na escala efetiva do canvas, RTL, teclado, mouse/arraste, `AutoSize`, `ThemeManager` e exemplos interativos na aba **Selectors** do ControlsDemo.

- `TModernAlert` derivado de `TModernPanel` na paleta **ModernControls Containers** (com ícone em 24, 36 e 48 px) para exibir alertas semânticos (`Kind`: `makNeutral`, `makInfo`, `makSuccess`, `makWarning`, `makError`) com cores e ícones vetoriais suavizados, `Title` e `Caption` configuráveis via `TitleFont` e `Font`, substituição do ícone padrão por `Images`, `ImageIndex` (com editor visual no Inspetor de Objetos) e `ImageWidth`, `ShowIcon`, botão de fechamento opcional `Closable` (`TModernButton` plano no canto superior direito com método `Close` e evento `OnClose`), `ContentPadding`, `AutoSize` com quebra de linha, suporte a RTL, HiDPI, `ThemeManager` e exemplos na aba **Feedback** do ControlsDemo.

- `TModernSegmentedGauge` na paleta ModernControls (com ícone em 24, 36 e 48 px) para exibir barras segmentadas de cotas e distribuição proporcional. Inclui coleção `Segments` com `Caption`, `Value`, `Color` (com paleta automática distinta para `clDefault`), `Hint` e `ShowInLegend`, legenda opcional abaixo da barra com quebra de linhas (`ShowLegend`), dicas sob o cursor por segmento (`ShowSegmentHints` e `OnSegmentHint`), texto opcional na área restante (`ShowRemainingCaption` e `RemainingCaption`), `DisplayFormat`, `OnSegmentClick`, RTL, HiDPI, `ThemeManager` e exemplo interativo no ControlsDemo.

- `TModernMemo` publica `BorderSpacing` e `Constraints` para configuração no Inspetor de Objetos e no formulário Lazarus.

- `TModernColorGrid.ShowFocusBorder` controla a exibição do contorno de foco. O padrão é `True`.

- `TModernBadge.Color` permite definir uma cor para as quatro variantes com `Tone = mbtCustom`.

- Ícone do `TModernTDINotebook` na paleta ModernControls em 100%, 150% e 200%.

- `TModernTDINotebook` na paleta ModernControls para hospedar, ativar e fechar formulários TDI sem abas nem bordas. Inclui eventos de veto e notificação, fundo com `ThemeManager` e exemplo de documentos no ControlsDemo.

- Chips aceitam cores de borda, fundo e texto por estado, `ShowBorder`, `CornerRadius`, `Padding`, metadados `ID`, `Data`, `Index`, `ColorIndex` e eventos de seleção e remoção.
- `TModernChipsPanel` oferece seleção única ou múltipla, `Selectable`, `SelectedChips`, `SelectedIDs`, seleção por legenda ou ID, paleta personalizada, espaçamentos e AutoSize somente vertical.
- `TModernChipsEdit` oferece `InvalidTokens`, `AutoCompleteTokens`, `AutoCompleteMinChars` e eventos `OnChipAdded`/`OnChipRemoved`.

- `TModernSwitch` publica `BorderSpacing`, `Constraints`, `AutoSize` e `Font`, com legenda opcional em `TModernLabel`, tema compartilhado, textos por estado e quatro posições de `Layout`. O demo inclui as quatro posições.

- `Header.DropDownMenu` e `Footer.DropDownMenu` no `TModernNavDrawer`
  abrem menus à direita das áreas acionadas. Os eventos de clique
  continuam disponíveis quando a área está sem menu.

- `TModernStatusBar.OnPanelClick` entrega o painel clicado a um handler
  da barra. Cada painel também pode exibir um ponto semântico, uma barra
  ou anel de progresso determinado ou indeterminado ou um slider
  interativo com `OnChange`. Os painéis visuais aceitam rótulo opcional.

- `TModernNavDrawer` ganhou `AllowCollapse`, badges por destino, seções
  com títulos ou divisores, cabeçalho e rodapé clicáveis com avatar e
  uma ação de destaque configurável. O rodapé permanece fixo durante a
  rolagem e o demo exercita os dois modos da gaveta.

- `TModernTabs` oferece quatro posições, dimensionamento por conteúdo,
  espaçamento, divisórias, cantos e borda configuráveis, incluindo Box.
- `TModernTabs` publica `ShowAddButton`, `ButtonPosition`,
  `OnAddButtonClick`, `ImagesWidth`, `Constraints` e `ShowHint`.

- Ícone da paleta do Lazarus para `TModernColorGrid`, em 24, 36 e 48 px.

- Ícone de paleta do `TModernScrollBar` em 24, 36 e 48 px.

- `TModernColorGrid` no ModernControls, com amostras configuráveis,
  seleção única ou múltipla, dimensionamento proporcional, três formas,
  contornos e suporte a tema. A aba **Selectors** do ControlsDemo mostra
  os dois modos de seleção.

- `AutoSize` transversal em `TModernDivider` e `TModernSlider`.
- `TModernSlider` suporta orientação vertical, marcas configuráveis
  e legenda de valor com fonte e posição configuráveis.
- `TModernListBox` publica `Columns`, `OnMeasureItem` e `OnShowHint`.
- `TModernPanel` oferece uma faixa de decoração de borda com posição,
  cor e espessura configuráveis.

- `TModernNumberBox.DecimalPlaces` define as casas decimais nas
  atribuições a `Value` e no ajuste por passo em modo decimal.

- `TModernAvatar` e `TModernDivider` publicam eventos de clique, menu de
  contexto, mouse e arraste da LCL e `OnPaint`.

- `TModernEdit` e seus descendentes oferecem `PrefixCaption` e `SuffixCaption`
  para legendas fixas dentro do campo, como símbolos de moeda e unidades.
  As legendas não alteram `Text` nem valores de máscaras/números e compartilham
  `CaptionFont`, inicialmente cinza e acompanhando a fonte do editor.

- `TModernScrollBar` na paleta ModernControls, com aparência própria,
  `ThemeManager`, orientação, limites, página, mouse, roda, teclado, RTL,
  `OnScroll` e `OnChange`. O thumb em formato de pílula fica fino no repouso,
  expande no hover e as setas aparecem apenas com o cursor sobre o controle.
  As setas repetem a rolagem enquanto pressionadas, não têm fundo circular
  e o mouse não move o foco para a barra.
  `TModernGrid` usa o novo controle nas duas barras internas e sincroniza sua
  paleta, com passo vertical de uma linha. `TModernScrollBox` não reserva o
  canto horizontal quando a barra correspondente está oculta e omite barras
  sem conteúdo rolável no Designer.

- `TModernProgressBar` oferece quatro direções, `Min`, legenda opcional e formatável, fonte, `AutoSize` no eixo transversal e `Constraints`; o demo mostra legenda e direções alternativas.

- `TModernStatusPanel.HintPosition` permite ancorar a dica acima do painel, com posicionamento abaixo quando falta espaço acima.

- Painéis do `TModernStatusBar` aceitam `ImageIndex`, `Layout`, `AutoSize`, `Hint`, `OnClick`, `Font` e `Color`. Vincule a lista de imagens à propriedade `Images` da barra.

- Ícone de paleta para `TModernStatusBar` em 100%, 150% e 200%.

- `TModernStatusBar` no ModernControls, com mensagem única ou painéis de texto, aparência configurável, vínculo com `ThemeManager` e exemplo no ControlsDemo.

- `TModernColorBox` aceita uma paleta personalizada serializável e abre um `TColorDialog` vinculado ou padrão para acrescentar cores. Largura, altura, espaçamento e cores especiais das amostras são configuráveis.

- `BorderSpacing` publicado no `TModernEdit` e nos seus descendentes para ajustar as margens externas no Inspetor de Objetos.

- `TModernSearchBox` oferece `OnClearClick` para substituir a limpeza padrão e `ButtonImageIndex` / `ClearImageIndex` para personalizar os ícones com a lista `Images`.

- `TModernScrollBox` na paleta ModernControls, com ícone em três escalas,
  barras `TModernScrollBar` personalizáveis com espaço reservado, rolagem
  integrada à LCL e fundo vinculado ao `CanvasColor` do `ThemeManager`.

- `TModernLabel` na paleta ModernControls, com a API do `TLabel` e cor de texto vinculável ao `ThemeManager`. Exemplo na aba de temas do ControlsDemo e ícone de paleta em 24, 36 e 48 px.

- `RoundedCorners` em `TModernSplitButton` e `TModernPanel`, e `ShowBorder`
  em `TModernPanel`, com os padrões de aparência anteriores.

- `TModernPopupMenu.ThemeManager` aplica as cores do tema ativo ao menu
  personalizável, inclusive quando a paleta muda com o menu aberto.

- `OnChipClick` em `TModernChipsPanel` e `TModernChipsEdit`, com índice e chip acionado para personalizar o comportamento.

- `Tone` em `TModernProgressBar` e `TModernProgressRing` aplica ao indicador a paleta semântica de `TModernBadge`.

- `TModernTheme.ButtonColor` configura a superfície dos botões neutros em repouso. Os temas claro e escuro diferenciam botões embutidos da superfície do campo mesmo com a borda do botão oculta.

- `TModernSplitButton.AutoSize` ajusta o tamanho à legenda, às imagens e
  à largura do segmento de menu.

- `TModernSplitButton` aceita `Glyph`, lista de imagens, largura e índices
  por estado na ação principal, incluindo seleção persistente via `Down`.

- `Tone` em `TModernButton` e `TModernSplitButton`, com `mbtNeutral`
  como padrão e tons semânticos aplicados aos dois segmentos do split button.
  `TModernTheme` publica `SecondaryColor`, `AccentToneColor`, `InfoColor`,
  `SuccessColor` e `WarningColor`, também usadas por badges temáticos.

- `TModernCard.Primary` aplica o estilo primário de `TModernButton` à ação principal.

- `ImageWidth` no `TModernStatBox` permite ajustar a largura do ícone em pixels lógicos e preservar a proporção. O padrão zero usa as dimensões da imagem.

- `TModernProgressBar.Indeterminate` anima um segmento na trilha enquanto o total é desconhecido. O demo permite alternar o modo da barra arredondada.

- `TModernEdit` e seus descendentes aceitam ícones à esquerda por `Images` / `ImageIndex` ou `Glyph`. No `TModernSearchBox`, as mesmas propriedades personalizam a lupa padrão.

- `Shadow` habilita sombra translúcida com desfoque gaussiano em `TModernPanel`, `TModernCard` e `TModernStatBox`. A propriedade é desativada por padrão.

- `TModernTheme` publica `AccentColor`, `OnAccentColor` e `DividerColor`, com fallback para temas existentes. `TModernButton` e `TModernSplitButton` aceitam `Primary` para usar o par de acento e texto. O demo inclui `Xolmis Light` e `Xolmis Dark`.

- `TModernPopupMenu` na paleta ModernControls com aparência configurável,
  sombra nativa no Cocoa e no Windows, faixa opcional de comandos, suporte a
  listas de imagens HiDPI e separadores. Pode ser atribuído às propriedades
  `PopupMenu` e `DropDownMenu` existentes.

- `TModernChipsEdit` compartilha a moldura, o editor de texto e as opções de aparência do `TModernEdit`. Publica `OnTextChange`, `OnEditingDone` e `OnValidate`.
- `TModernChip`, `TModernChipsEdit` e `TModernChipsPanel` publicam eventos LCL de mouse, clique, menu de contexto, foco, teclado e geometria.

- `TModernCard` e `TModernStatBox` publicam fontes individuais para os textos e as legendas das ações.

- `TModernStatBox` aceita `Images` e `ImageIndex` para o ícone, com fallback para `Icon`.

- `TModernButtonGroup` oferece cantos externos opcionais e seleção que preenche todo o segmento.

- `TModernMemo` permite configurar `RoundedCorners` e `CornerRadius`.

- `TModernSplitButton` na paleta ModernControls, com ação principal, menu
  nativo de ações relacionadas, teclado, tema opcional, demo e ícone em
  três escalas.

- `TModernButtonGroup` na paleta ModernControls, com seleção única, segmentos
  editáveis, navegação por mouse e teclado, tema opcional, demo e ícone em
  três escalas.

- `TModernTimeline` na paleta ModernControls, com histórico vertical, marcos
  editáveis, horários opcionais, descrição com quebra de linha, marcadores
  configuráveis, ordem inversa, tema, demo e ícone em três escalas.

- `TModernStepper` na paleta ModernControls, com etapas concluídas, atual e pendentes, dois layouts, marcadores personalizáveis, tema opcional, demo e ícone em três escalas.

- Cores de seleção locais e fontes configuráveis para título e item ativo no `TModernNavDrawer`.

- Propriedade `Title` para personalizar o cabeçalho expandido do `TModernNavDrawer`.

- `TModernNavDrawer` na paleta ModernControls, com gaveta lateral recolhível, destinos editáveis, seleção, navegação por mouse e teclado, tema opcional, demo e ícone em três escalas.

- `TModernSearchBox` na paleta ModernControls, com lupa integrada, evento de busca por clique, Enter ou F4, limpeza por Esc, demo e ícone em três escalas.

- `TModernBreadcrumb` na paleta ModernControls, com trilha hierárquica, navegação por mouse e teclado, menu para ancestrais recolhidos, tema opcional, demo e ícone em três escalas.

- `TModernDivider` na paleta ModernControls, com linha horizontal ou vertical, recuo, espessura, legenda posicionável, integração ao tema, demo e ícone em três escalas.

- `TModernProgressRing` na paleta ModernControls, com avanço circular, percentual opcional, modo indeterminado, espessura HiDPI, cores tematizáveis e ícone em três escalas.
- `TModernStatBox` na paleta ModernControls, com título, subtítulo, valor em destaque, descrição, imagem, ação com `TModernButton`, tema opcional, demo e ícone em três escalas.

- `TModernPanel` e `TModernCard` na paleta ModernControls, com superfície personalizável, ícones em três escalas e demo. O painel hospeda controles LCL e o card oferece título, subtítulo, prévia de texto ou imagem, rodapé e duas ações.

- `TModernAvatar` na paleta ModernControls, com recorte de imagem, fallback para iniciais ou silhueta, três formas, indicador de presença, tema opcional, demo e ícone em três escalas.

- `TModernChip`, `TModernChipsEdit` e `TModernChipsPanel` na paleta ModernControls, com tipos de chip inspirados no Material 3, campo de entrada com espaço reservado, painel com quebra ou faixa rolável, `MaxChips`, `Items`, `DelimitedText`, conversão JSON/CSV, temas e demo.

- `OnChangeBounds` nos componentes visuais do ModernControls e `OnEditingDone` nos editores de texto e valores, incluindo o memo.
- `OnButtonClick` em `TModernEditButton` e seus descendentes, acionado pelo botão integrado ou por F4.
- `MinValue`, `MaxValue` e `Value` em `TModernNumberBox`. Os limites se aplicam ao ajuste por passo, à atribuição numérica e à validação. O Object Inspector usa `Value` no lugar de `Text` e os formulários existentes continuam aceitando `Text`.

- `TModernSlider` aceita fundo transparente com `Color = clNone` e publica `ThumbBorderWidth` para configurar a espessura da borda do puxador.

- Eventos LCL de mouse, clique, menu de contexto e redimensionamento nos controles visuais do ModernControls, com foco e teclado nos controles que recebem foco. Em `TModernTabs`, um handler pode consumir a roda antes da rolagem das abas.

- `TModernSlider` na paleta ModernControls, com modos de valor simples e intervalo de dois puxadores, ajuste por teclado e mouse, quatro cores configuráveis, tema opcional, demo e ícone em três escalas.
- `TModernProgressBar` na paleta ModernControls, com progresso determinado, cores de trilha e preenchimento, raio configurável, vínculo opcional ao tema, demo interativo e ícone em três escalas.
- Ícone de paleta do `TModernThemeManager` com variantes de 24, 36 e 48 px.
- `TModernThemeManager` na paleta ModernControls, com coleção de temas editáveis, presets `Light` e `Dark`, seleção por nome e evento `OnChange`. O demo mostra a troca de paleta e um tema personalizado.
- `TModernGrid` e `TModernEdit` vinculam cores ao gerenciador por `ThemeManager`, com recuperação dos valores locais ao desvincular, remover o gerenciador ou limpar o tema ativo. Os demos mostram o vínculo no grid e comparam campos vinculados e independentes.

- Os demais componentes visuais do ModernControls passam a aceitar `ThemeManager`. A paleta também cobre os popups de lista, cor, data e hora.

- `TModernHyperlink` aceita `Glyph` ou `Images`, `ImageIndex` e `ImageWidth`. O estilo do texto segue a fonte do estado e o sublinhado passa a ser opcional. O tema ativo tem prioridade nas cores.

- `TModernHyperlink` oferece `AutoSize`, `HoverFont` e `DisabledColor` para personalizar as dimensões e a aparência.

- `TModernHyperlink.ShowFocusBorder` permite ocultar o contorno de foco. O padrão é `True`.

- `TModernHyperlink` com foco visível, texto sublinhado, ativação por mouse ou teclado, destino `URL` ou ação `OnClick`, exemplo no demo e ícone da paleta em 24, 36 e 48 px.

- `TModernTabs` passa a mostrar um menu de abas e permitir rolagem horizontal quando a faixa excede a largura disponível. `MinTabWidth` controla o limite de compactação.

- `TModernTabs` publica ajustes de largura, espaçamento, raio, sublinhado, botão de fechar e cores de seleção e hover. O demo inclui um exemplo de aparência personalizável.

- `TModernTabs` aceita imagens indexadas de uma lista, badge e botão de fechamento por aba. O fechamento pode ser vetado e o demo integra abertura e fechamento dinâmicos ao `TNotebook`. Formulários com `Items.Strings` continuam compatíveis.

- `TModernTabs` na paleta ModernControls, com estilos Border, Lift e Box, navegação por mouse e teclado, cores configuráveis, demo com `TNotebook` e ícone em 24, 36 e 48 px.

- `TModernSwitch` na paleta ModernControls, com `Checked`, ativação por clique ou Espaço, cores configuráveis e pintura HiDPI. O demo inclui os estados padrão, personalizado e desabilitado. O ícone acompanha a escala da paleta em 100%, 150% e 200%.

- `TModernColorBox` na paleta ModernControls, com amostras no campo e na lista, cores da LCL, seleção por `TColor`, aparência do combo, exemplo interativo e ícone em 24, 36 e 48 px.

- `TModernTimeEdit` na paleta ModernControls, com aparência configurável, validação de horário, segundos opcionais, ícone em 24, 36 e 48 px e exemplos no demo.

- `TModernButton.Badge` configurável, oculto por padrão, com posição vinculada ao layout do glifo e exemplo interativo no demo.

- `TModernRadioButton` na paleta ModernControls, com seleção exclusiva por grupo, navegação por setas, ativação por clique, Espaço e mnemônico, cores configuráveis, ícone em 24, 36 e 48 px e exemplo no demo.

- `TModernCheckBox` na paleta ModernControls, com cores e cantos configuráveis, três estados, alternância por clique ou Espaço, veto de alteração e modo somente leitura. Inclui ícone em 24, 36 e 48 px e comparação com o checkbox nativo no demo.

- `TModernMemo` na paleta ModernControls, com edição multilinha, quebra visual configurável, clipboard, undo/redo, cores e padding personalizáveis. Inclui ícone em 24, 36 e 48 px e exemplos editável e somente leitura no demo.

- Conjuntos ASCII em `TModernMaskEdit.EditMask`, incluindo listas, intervalos, negação e posições opcionais.

- Sobrescrita por posição, exclusão através de separadores, letras Unicode e sintaxe de máscara LCL com gravação opcional de literais e caractere reservado no `TModernMaskEdit`. Colunas de texto da grade podem ativar o editor com `EditMask`.

- `TModernMaskEdit` na paleta ModernControls, com ícone em 24, 36 e 48 px, máscara ASCII, texto com e sem literais, validação explícita e exemplo no demo.

- Ajustes de aparência ao vivo na aba do `TModernEditButton` e exemplo de botão de limpeza com glifo e sem legenda.

- Ícone de paleta do `TModernEditButton` em 24, 36 e 48 px no pacote ModernControls.

- `TModernEditButton` no pacote ModernControls, com botão configurável dentro da borda, largura ajustável, acionamento por clique ou F4 e exemplo de busca no demo.

- Ícone de paleta do `TModernButton` em 24, 36 e 48 px, integrado à unidade de registro do ModernControls.

- Ícone de paleta do TModernCalendar em 24, 36 e 48 px.

- `RoundedCorners` no `TModernButton` e ajustes ao vivo de modo Flat, cantos, borda e cor normal no demo, com um exemplo usando `Glyph`.

- `TModernButton` com a API de `TSpeedButton` e configuração de cores por estado, borda e arredondamento.

- Controles no demo do TModernCalendar para testar arredondamento externo e da seleção, visibilidade e espessura da borda.

- Eventos `OnDayChanged`, `OnMonthChanged` e `OnYearChanged` no TModernCalendar para as partes da data ativa que mudaram.

- `RoundedCorners`, `BorderVisible`, `Border` (TPen) e `SelectionRoundedCorners` no TModernCalendar. A forma da seleção é configurável nas vistas de dias, meses e anos.

- Limites inclusivos `MinDate` e `MaxDate` no TModernCalendar, aplicados a atribuições e à navegação. O demo mostra datas indisponíveis e meses parcialmente selecionáveis.

- Seletor de mês e ano no `TModernCalendar`, acessível pelo título do cabeçalho e por F4. Cores independentes para o título, os nomes dos dias e os números das semanas.

- `TModernBadge` no ModernControls, com tons semânticos, estilos suave, sólido, contornado e ghost, tamanhos ajustáveis, ponto sem legenda e pintura reutilizável em componentes compostos. O demo mostra status e contador e a paleta tem ícone em três escalas.

- `TModernDateEdit` na paleta ModernControls, com dropdown de `TModernCalendar`, opções de calendário no Inspetor de Objetos, máscara derivada do formato de data, validação de limites e ícone em três escalas. O demo mostra entrada com e sem máscara.

- TModernNumberBox oferece aparência compartilhada dos botões e ajuste pela roda com foco, configurável por `UseMouseWheel`. O demo permite ajustar a aparência, o incremento e a roda.

- TModernNumberBox ganha botões integrados de incremento e decremento com quatro layouts, largura configurável e passo por clique ou setas. O demo permite alternar os layouts ao vivo.

- TModernNumberBox na paleta ModernControls, com ícone em três escalas, validação de inteiros e decimais e exemplo no demo.

- Ícone de paleta do `TModernListBox` em 24, 36 e 48 px.

- `TModernListBox` independente na paleta ModernControls, com fundo, fonte, seleção, borda e cantos configuráveis. O demo inclui seleção simples e múltipla.

- Autocompletar por prefixo no `TModernComboBox` editável e busca por digitação no modo de seleção.

- Sombra do compositor DWM para o popup do `TModernComboBox` no Windows.

- Controles de aparência ao vivo para os dois exemplos de `TModernComboBox` no demo.

- Ícone de paleta do `TModernComboBox` em 24, 36 e 48 px.

- `TModernComboBox` na paleta ModernControls, com cores configuráveis para itens e destaque em estilos owner-draw da LCL. O demo inclui seleção fechada e edição livre.

- UseSystemCaretBlink permite seguir a preferência do Windows no TModernEdit.

- Posicionamento inicial das janelas de composição e candidatos do IME junto ao ponto de inserção do TModernEdit no Win32.

- TModernEdit passa a navegar/selecionar/apagar grafemas estendidos Unicode 17 (acentos combinantes, emoji compostos, bandeiras e outros), com hit-test/arraste nas mesmas fronteiras; offsets programáticos continuam em pontos de código e PasswordChar conserva paradas por símbolo mascarado. Segmentador independente com tabelas versionadas, licença e testes oficiais; botão de demonstração no formulário standalone.

- Diagnóstico opcional --modern-grid-editor-trace registra fonte/compilação, eventos de scroll/pintura e posições LCL/nativas do host/editor, sem valores editados. Correção do bug de rolagem confirmada pelo usuário no Windows; funcionamento aparente também no macOS.

- Integração opcional de TModernEdit em colunas textuais da TModernGrid por TextEditorKind=mtekModern, com Layout vertical, alinhamento/padding/fonte da coluna e recorte que preserva a geometria da célula durante rolagem parcial. Padrão mtekNative mantido; outros tipos não mudam.
- Checkbox no demo da grade para comparar os editores de texto e teste de defaults/streaming das opções. Durante edição moderna, a célula é mantida no viewport ao tentar rolá-la totalmente para fora.

- Appearance.Hover, ReadOnly e Disabled no TModernEdit, com fundo, borda e fonte opcionais; fonte efetiva compartilhada por pintura, seleção, caret, hit-test e tamanho preferido. Demo com exemplo dos estados.
- Ícone PNG de paleta do TModernEdit com variantes 24/36/48 px e recurso compilado incluído na unidade design-time moderncontrolsreg.pp, sem mudar pacote ou projeto.

- Metadados básicos de acessibilidade do TModernEdit: papel de editor de linha única, AccessibleName/AccessibleDescription publicados e valor acessível que acompanha Text, oculto enquanto PasswordChar está ativo. Integração completa com leitores de tela continua pendente.
- CaretBlinkInterval, CaretWidth e CaretColor no TModernEdit, incluindo opção de não piscar, reinício da fase visível após editar/mover e exemplo no demo.

- Seleção por arraste do TModernEdit com rolagem contínua fora das bordas, encerrada ao soltar o mouse, perder foco ou captura.
- Exemplo .po de tradução pt-BR do menu e mensagem padrão de validação, com botão de carga no demo. Menus existentes atualizam suas captions ao serem reabertos após a tradução.

- Menu padrão de edição do TModernEdit, controlado por DefaultContextMenu: undo/redo, clipboard, excluir seleção e selecionar tudo, com permissões de ReadOnly/PasswordChar e prioridade para PopupMenu da aplicação. OnContextPopup publicado e demo com opção para habilitar/desabilitar o menu.

- TModernEdit.TryValidate/OnValidate para validar e transformar um candidato sem alterar Text, Modified ou histórico; sem bloqueio automático de foco. Callback que altera o texto ou destrói o controle invalida o resultado; recursão é rejeitada e exceções restauram o estado de validação.
- Estado Invalid, ValidationMessage, ClearValidation e InvalidColor no TModernEdit, com borda/linha de erro e demonstração de validação explícita no formulário.

- PasswordChar em TModernEdit: máscara visual por ponto de código UTF-8, com caret/seleção/rolagem coerentes; cópia/recorte bloqueados e histórico desativado durante a máscara. Trocar a máscara limpa o histórico sem alterar Text.

- CharCase em TModernEdit, com modos LCL normal/maiúsculas/minúsculas e conversão UTF-8 de entrada e Text; troca de modo converte o conteúdo existente e limpa o histórico anterior. Demo permite selecionar o modo no editor central.
- Atalhos Ctrl+Insert para copiar, Shift+Insert para colar e Shift+Delete para recortar; sem seleção, Shift+Delete não exclui o próximo caractere.

- TModernEdit.TextHint e TextHintColor: placeholder quando Text está vazio, respeitando alinhamento/padding sem alterar valor, histórico ou OnChange.
- TModernEdit.RoundedCorners (padrão False): arredondamento sutil ajustado ao DPI, aplicado ao fundo e à borda, inclusive com borda oculta. Demo mostra placeholder e alternância dos cantos; cantos externos pressupõem fundo sólido do Parent.

- Protótipo isolado TModernEdit em ModernEdit.pas, sem pacote nem dependência da grade: pintura própria, Layout/Padding, borda e cores, edição/seleção UTF-8, ReadOnly/MaxLength, clipboard e histórico undo/redo.
- Demo independente com formulário projetado para comparar TModernEdit com TEdit e experimentar alturas, alinhamento, fontes e cores; testes de modelo e streaming. Entrada IME/acessibilidade e validação gráfica permanecem pendentes.

- Tipo de coluna `mcdDate`, com edição por calendário `TDateEdit`, armazenamento textual ISO `yyyy-mm-dd`, `DisplayFormat` para exibição/entrada e validação de vazio via `AllowEmpty`.
- Fonte por coluna, `HeaderImageList`/`HeaderImageIndex`, `Appearance.Header.HoverColor` e `HeaderPopupMenu`; `PopupMenu` herdado fica publicado como menu geral.
- Opções `mgoIndicator` e `mgoResizeRows` para mostrar a linha ativa e redimensionar linhas individualmente pela faixa indicadora.
- Propriedade `TModernRow.Height`; zero usa a altura padrão `TModernGrid.RowHeight`.
- Opção `mgoSelectionAlpha` para misturar aproximadamente 50% da cor de seleção com o fundo da célula.
- Evento `OnEditCanceled`, com a coluna, linha e valor original da edição cancelada.
- Tipos de coluna `mcdBoolean` e `mcdList`; checkbox temático para valores booleanos, editor nativo `TComboBox` para listas e `TModernColumn.ListItems` para suas opções.
- `Appearance.CellPadding` global e propriedades `TPen` em `Appearance.GridLines`, `Border` e `Focus`.
- Opções `mgoAlternateRowColor` e `mgoBorder` para controlar alternância de linhas e borda externa.
- Propriedades por coluna `Name`, `Visible`, `Alignment`, `DataType`, `DisplayFormat` e `ReadOnly`.
- `AllowEmpty`, `DecimalSeparator` e `ThousandSeparator` por coluna, com fallback para `DefaultFormatSettings`.
- Demonstração de alinhamento e formatação numérica de exibição no demo.
- API pública `Selection` para consultar e definir um intervalo retangular e eventos para vetar/notificar mudanças de seleção.
- Propriedade global `ReadOnly` e eventos `OnBeforeEdit`, `OnValidateEdit` e `OnCellEdited` para controlar e validar a edição em memória.
- Guia de contribuição para agentes de IA em `AGENTS.md`, incluindo as regras para manter README, roadmap e changelog atualizados.

### Removed

- Removida a propriedade publicada `Badge` de `TModernButton` (substituída pelas propriedades diretas `ShowBadge`, `BadgePosition`, `BadgeSize`, `BadgeCaption`, `BadgeColor`, `BadgeFont`, `BadgeTone` e `BadgeVariant`, eliminando a serialização de `Badge.Left/Top/Width/Height` em `.lfm`). Formulários existentes que gravaram `Badge.*` em `TModernButton` (ou em botões embutidos como `Button.Badge.*` e `ActionButton.Badge.*`) devem migrar para as novas propriedades planas.

- Removidos a faixa e o formulário de inserção e a API experimental `InsertRowVisible`, `InsertRow` e `OnRowInserted`.

- Propriedades legadas `SelectionColor`, `HoverColor`, `HeaderColor`, `GridLineColor`, `FocusColor`, `BorderColor`, `AlternateRowColor`, `AlternateRowColorEnabled`, `BorderVisible`, `FocusLineStyle` e `FocusLineWidth`. Use as propriedades de `Appearance` e as opções correspondentes.

### Documentation

- Atualizada a documentação do pacote `moderncontrols` ([README.github.md](README.github.md) e [docs/README.md](docs/README.md)) para refletir todos os 90 componentes registrados (incluindo `TModernMainMenu`), expandidos os 15 guias recentes (`TModernCommandButton`, `TModernCheckGroup`, `TModernRadioGroup`, `TModernPageControl`, `TModernMainMenu`, `TModernToast` e os 9 novos controles data-aware) para o formato completo de referência e sincronizados os guias existentes com as alterações recentes da API (como `TModernScrollBox.Border`, `TModernTabs.Tabs`, `TModernBitButton.Kind`, `TModernColorButton`, `TModernNumberBox`, `TModernRating.DrawRating`, `TModernCard`, `TModernGroupBox`, `TModernExpandPanel` e `TModernTreeView`).

- Criado [README.github.md](README.github.md) em inglês voltado para publicação do pacote `moderncontrols` no GitHub (com visão geral, instalação, exemplo rápido, catálogo dos 75 componentes, demos, limitações e licença MIT), preservando o `README.md` interno.

- Adicionada a documentação de referência em inglês do `TModernSplitter` em [docs/TModernSplitter.md](docs/TModernSplitter.md) e atualizada a entrada correspondente no índice [docs/README.md](docs/README.md).

- Adicionada a pasta [docs/](docs/README.md) com índice e documentação individual em inglês (Markdown) para todos os 73 componentes registrados no pacote `moderncontrols`.

- Revisão da paleta para o Xolmis, com mapeamento por controle e plano incremental para cores de marca, divisórias e estados semânticos.

- Referência técnica dos componentes disponíveis no ModernControls e dos controles planejados ou propostos para o pacote.

- As etiquetas do catálogo usam preenchimento semântico suave nos temas claro e escuro.

- A prévia do TModernCalendar reproduz o cabeçalho e a grade mensal de seis semanas, com seleção, indicação de hoje e dias do mês seguinte.

- O catálogo mostra botões integrados nas prévias do TModernComboBox e do TModernTimeEdit e retira a prévia do editor combinado de data e hora.

- As prévias do TModernEditButton e do TModernDateEdit no catálogo mostram o botão integrado à moldura do campo.

- O catálogo de UI compara as quatro disposições dos botões do TModernNumberBox e indica o valor de `ButtonLayout` correspondente.

- Catálogo de UI navegável e guia de implementação com paletas, métricas e estados propostos para ModernControls e ModernGrids.

- Roadmap do TModernCalendar registra a seleção de intervalo de datas como extensão futura e opcional.

<!--
Manutenção:
- Mantenha as entradas em ordem cronológica inversa dentro de [Unreleased].
- Use Added, Changed, Deprecated, Removed, Fixed e Security, omitindo categorias vazias.
- Ao publicar uma versão, mova as entradas concluídas para um cabeçalho versionado com data ISO (AAAA-MM-DD) e abra uma nova seção [Unreleased].
- Adicione links de comparação somente quando existirem tags/versões correspondentes no repositório.
-->
