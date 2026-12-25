# ModernControls Demo

Abra `ModernEditDemo.lpi` no Lazarus 4.8/FPC 3.2.2. O projeto atual usa LCL e o pacote `moderncontrols` instalado manualmente, com alvo Win64 configurado pelo usuário. O formulário principal em [ueditdemo.lfm](ueditdemo.lfm) usa um `TPageControl` com uma aba por componente. Atualize/recompile a unidade ModernEdit no pacote e use Limpar e construir se houver PPUs antigas.

Em [ModernControlsDemo.lpi](ModernControlsDemo.lpi), a aba **Selectors** inclui o `TModernColorGrid` ao lado do seletor suspenso
de cores. O primeiro exemplo seleciona um quadrado arredondado por vez.
No segundo, clique nos círculos para alternar cada seleção. Use a caixa
**Show caption** para exibir ou ocultar as legendas dentro das amostras
com contraste automático. Aponte para as amostras para ver seus nomes
completos, ou use Tab, as setas e Espaço para experimentar a seleção
pelo teclado.

## Data-aware fields

Na aba **Editors** do [ModernControlsDemo](ModernControlsDemo.lpi), abra
**Data-aware fields**. Use o navegador acima da seção para alternar entre
os dois registros em memória. O botão embutido em **Code** propõe o
código BR001. Confira o valor no rótulo após sair do editor, depois use
**Post** ou **Cancel** no navegador. A lista **Region** mostra nomes
do segundo dataset e grava a chave correspondente.

## TDI Notebook

No **ModernControlsDemo**, escolha **TDI Notebook** na navegação lateral.
Abra dois documentos com **Open document** e escreva um texto em cada
um. Use **Next** para alternar e conferir o conteúdo de cada formulário.
Feche a página ativa com **Close** e confira a página selecionada e a
contagem. Ao fechar todos os documentos, troque o tema na barra superior
para observar a mudança do fundo do notebook.

## Breadcrumb

A aba **Breadcrumb** mostra a mesma trilha em duas larguras. Clique em
**Home** ou **Projects**, ou escolha **Projects** no menu **…** da faixa
compacta. A legenda abaixo exibe o destino recebido por `OnNavigate`.
Use Tab, setas, Home/End e Enter/Espaço para repetir o percurso com o teclado.
**Archive** está desabilitado e **Release notes** representa a página atual.

## Temas

A barra superior do `ControlsDemo` traz o seletor **Theme** (`TModernComboBox`) com os seis presets de fábrica do `TModernThemeManager` (`Light`, `Dark`, `Xolmis Light`, `Xolmis Dark`, `Wheat Light` e `Wheat Dark`) e o alternador **Dark mode**, que comuta entre a variante clara e escura da família de tema ativa (`Light`/`Dark`, `Xolmis Light`/`Xolmis Dark` e `Wheat Light`/`Wheat Dark`).

Na página que reúne rótulos e badges, o painel **TModernLabel** mostra os
estilos e tons. Troque o tema para comparar os pares de fundo e texto nas
amostras **OnPrimary** a **OnSelection**.

O rótulo **Theme:** usa `Style = mtsLegend` e `Tone = mltMuted`.
Ao escolher outro tema, ele acompanha `LegendFont` e `MutedTextColor`.

Na aba **TModernThemeManager** do [ueditdemo.lfm](ueditdemo.lfm), os temas **Xolmis Light** e **Xolmis Dark** mostram o par de cores do botão **Primary action** e o acento independente no hyperlink. Na mesma aba, alterne entre **Light**, **Dark** e **Ocean**. O primeiro editor acompanha o gerenciador pela propriedade `ThemeManager`. O segundo usa as cores locais. Experimente a seleção, o foco e o hover no primeiro campo. Abra os seletores de lista, data e hora e confira botões e símbolos com **Dark** enquanto o sistema estiver em modo claro. `Ocean` é adicionado em `FormCreate`.

## Navigation drawer

Na aba **Navigation drawer**, escolha **Projects** ou **Settings** para
trocar a página do `TNotebook`. **Reports** está desabilitado. Clique
no botão de menu para alternar entre gaveta e faixa e observe o
redimensionamento do conteúdo. Passe o mouse sobre uma inicial para ler
o nome. Com Tab, entre na gaveta e use Home, setas e Enter ou Espaço.
Troque o tema em **TModernThemeManager** e volte à gaveta para conferir
o estado ativo, o foco e o destino desabilitado.

No cartão **TModernNavDrawer**, **Collapsed** alterna a primeira
gaveta. O botão **New** usa um `TModernButton` embutido. A segunda
gaveta mostra **John Doe** com `Header.ImageIndex` e **Workspace** com
um avatar de iniciais e presença no rodapé. Recolha essa gaveta pelo
botão do título para ver como o ícone e o avatar aparecem na faixa.

## Edição de texto

A aba **TModernEdit** compara um TEdit nativo com três ModernEdit. Teste Layout superior/central/inferior, padding, alinhamento horizontal, borda tracejada, seleção inativa, altura de 12–96 px, fonte grande, cores claras/escuras e ReadOnly. Undo/Redo por botão operam sobre o editor central; os atalhos operam no editor focado.

Verifique manualmente:

- Texto longo: caret visível, seleção, recorte, arraste até as bordas e rolagem horizontal.
- Setas, Home/End, Shift, Ctrl+setas (Option+setas no macOS), Backspace/Delete e duplo clique.
- Ctrl+A/C/X/V/Z/Y, ou Cmd no macOS; Shift+Cmd/Ctrl+Z refaz. Tab/Shift+Tab continuam sendo navegação do formulário; Enter/Escape não têm commit próprio.
- Clique e tabulação entre controles, clipboard, acentos e entrada por teclado real. O teste de UTF8KeyPress não comprova teclas mortas nem IME.
- Fontes, DPI e redimensionamento; altura menor que fonte/padding deve recortar sem redimensionar automaticamente quando AutoSize=False.

## Bit Button

No painel **TModernBitButton** da aba **Buttons**, use Tab/Shift+Tab para mover o foco entre **Save** (`Default = True`, `ModalResult = mrOK`), **Apply** (com badge), **Cancel** (`ModalResult = mrCancel`) e **Test modal dialog…**, pressione **Enter** ou **Espaço** (ou os mnemônicos) e acompanhe o rótulo de status. Use as caixas **Default** e **Enabled** para testar a alternância em tempo real e clique em **Test modal dialog…** para abrir um diálogo com `TModernButtonPanel`. O painel ajusta a altura, desenha a divisória superior e posiciona **OK** antes de **Cancel**. Use Enter para confirmar, Escape para cancelar e Tab para mudar o foco.

## Split Button

Na aba **TModernButton**, clique em **Export as PDF** ou pressione Enter
ou Espaço com o botão em foco. Abra o menu pelo chevron, F4, ↓ ou Alt+↓ e
escolha **Export as CSV** ou **Export as JSON** na faixa de comandos, ou
**Export as text** depois do separador. O menu usa ícones de um `TImageList`.
Clique com o botão direito na legenda para abrir o mesmo menu como menu de
contexto. A legenda indica qual ação foi acionada. Confira a divisória entre
os segmentos e a moldura externa compartilhada ao passar o ponteiro e usar Tab.

## Botão

No botão **Export**, a faixa inicial mostra duas opções de exportação. Abra **Export options** para alternar **Include headers** e escolher um dos dois delimitadores.

No painel **TModernButton** da aba **Buttons** do `ControlsDemo`, alterne **Show image**, **Enabled**, **Rounded** e **Flat** para conferir o comportamento nos grupos **Caption without image**, **With image**, **Group**, **Styles** e **Drop-down and badge options**. Na faixa **Drop-down and badge options**, clique em **Export** (`DropDownMenu = pmExport`, com chevron), **Menu (no arrow)** (`DropDownMenu = pmImport`, `ShowDropDownArrow = False`), **Inbox** (`BadgePosition = mbbpLeft`) e **Alerts** (`BadgePosition = mbbpTopRight`, `BadgeTone = mbtCustom`, `BadgeColor` personalizado e `BadgeFont.Style = [fsBold]`).

No demo legado `ModernEditDemo` (aba **TModernButton**), passe o mouse sobre **Run**, que usa um glifo da LCL, alterne **Show badge** e experimente **Glyph and badge layout**, além de **Flat mode**, **Rounded corners**, **Show border**, **Corner radius** e o `TSpeedButton` de referência. Os exemplos de `TModernButton` são compilados a partir de [ModernButton.pas](../ModernButton.pas).

## Calendário

No painel **TModernCalendar** da aba **Selectors**, dois calendários permitem comparar o modo padrão (`mcsmSingle`) e o modo de intervalo (`mcsmRange`) com `DisabledWeekDays = [mcwdSunday, mcwdSaturday]`, duas datas específicas adicionadas a `DisabledDates` no mês corrente e `MaxRangeDays = 7`. Use as caixas **Range selection**, **Disable weekends** e **Max 7 days** para alternar o comportamento em tempo real e acompanhe o rótulo de status abaixo. No modo de intervalo, clique na data inicial, passe o cursor para ver a prévia e a janela permitida por `MaxRangeDays`, navegue entre meses pelos chevrons e clique na data final (ou pressione Esc para cancelar). O calendário também suporta o seletor de mês/ano pelo título ou por F4 e herda as opções **Enabled**, **Rounded corners** e o tema ativo da barra superior.

## TextHint e cantos arredondados

`TextHint` (padrão vazio) aparece sempre que `Text=''`, inclusive com foco e em ReadOnly, com `TextHintColor=clGrayText` por padrão. Usa Font, Padding, Alignment e Layout do controle, com recorte na mesma área útil e sem rolagem própria. Não altera Text, Modified, histórico, seleção, clipboard ou tamanho preferido/AutoSize; não dispara OnChange. Em Disabled usa clGrayText. Quebras de linha/caracteres de controle são exibidos como espaços, sem modificar a propriedade.

`RoundedCorners=False` mantém os cantos anteriores. Com True, desenha o fundo e a borda visível arredondados, com suavização no fundo e nas bordas sólidas e raio de 4 pixels lógicos a 96 DPI, limitado ao tamanho disponível. Com borda oculta, o fundo continua arredondado. Foco, largura/estilo de Border e cores continuam aplicáveis; a área de texto e o hit-test permanecem retangulares. Os pequenos cantos externos usam a cor efetiva do Parent (GetRGBColorResolvingParent), inclusive com clDefault: por enquanto o controle pressupõe fundo sólido do pai, sem transparência sobre imagens ou pintura complexa.

```pascal
Edit.TextHint := 'Digite seu nome';
Edit.TextHintColor := clGrayText;
Edit.RoundedCorners := True;
Edit.Border.Style := psSolid; // psClear oculta só a borda, mantendo o fundo arredondado
```

O editor superior do demo começa vazio com TextHint. A checkbox de cantos controla os três editores; para testar borda oculta, defina Border.Style=psClear no Object Inspector após instalar manualmente ou por código.

## CharCase e atalhos de clipboard

`CharCase: TEditCharCase` usa ecNormal (padrão), ecUppercase e ecLowerCase. UTF8UpperCase/UTF8LowerCase da LazUTF8 são aplicados à digitação, SelText/colagem e atribuição a Text; não há configuração de idioma. MaxLength limita a entrada já convertida, sem truncar atribuições programáticas a Text.

Trocar o modo reaplica a conversão a uma fonte interna que preserva a capitalização original e limpa Undo/Redo. Voltar para ecNormal restaura essa capitalização, inclusive após alternar entre maiúsculas e minúsculas. Edições e atribuições programáticas atualizam a fonte sem conversão: os trechos existentes mantêm seu case original e os novos trechos guardam o case fornecido. Undo/Redo da edição restaura também essa fonte. Se o texto exposto mudar ao trocar o modo, Modified=False, seleção colapsada e OnChange uma vez. TextHint não é convertido.

A fonte de capitalização é estado de runtime, não uma propriedade publicada adicional: ao salvar um form, Text continua serializando o valor convertido; ao carregar, esse valor torna-se a fonte inicial. Se uma conversão Unicode expandir um caractere em vários pontos de código, uma seleção que corte essa expansão substitui o caractere de origem inteiro. Alterar apenas o case original de um trecho sem mudar o Text convertido atualiza Modified/histórico sem OnChange, que continua associado à mudança de Text. O seletor recuperado no demo atua no editor central.

Ctrl+Insert copia, Shift+Insert cola e Shift+Delete recorta. Sem seleção, recorte não apaga nada; ReadOnly permite copiar e bloqueia recorte/colagem. Atalhos Ctrl/Cmd anteriores continuam disponíveis.

## PasswordChar — etapa atual

`PasswordChar: Char` usa #0 por padrão (sem máscara) ou um caractere ASCII imprimível, por exemplo `'*'`. Valores fora de #32..#126 e #0 são rejeitados com ERangeError. O demo inclui checkbox no editor central.

Com máscara ativa, o texto pintado contém um símbolo por ponto de código UTF-8. Seleção, caret, rolagem e hit-test usam essa mesma representação; AutoSize continua ajustando somente a altura. Text/SelText continuam contendo o valor real para acesso programático; TextHint continua funcionando quando vazio. Mudar a máscara não muda Text/Modified nem emite OnChange.

Copiar e recortar ficam bloqueados (inclusive atalhos); colar e editar continuam permitidos conforme ReadOnly/MaxLength/CharCase. Trocar PasswordChar limpa Undo/Redo; durante a máscara não são criados estados de histórico. Duplo clique seleciona tudo e navegação por palavras vai ao início/fim para não revelar limites de palavras pelo movimento do caret. Não há criptografia ou garantia de limpeza de memória; o backend de acessibilidade/IME continua pendente. Não se declara paridade com controle de senha nativo.

## Validação explícita e indicação de erro

`TryValidate(out Candidate: string): Boolean` chama `OnValidate(Sender; var AValue: string; var Accept: Boolean; var ErrorMessage: string)`. Sem handler, aceita o texto atual. O evento pode transformar o candidato ou rejeitá-lo com mensagem; em caso de aceite o candidato retornado passa pela política CharCase/linha única. Não há escrita em Text, alteração de Modified, histórico ou OnChange. A aplicação decide se e quando atribuir o candidato a Text. Não há validação automática no OnExit nem aprisionamento de foco.

Rejeição retorna candidato vazio, define `Invalid=True` e `ValidationMessage` (mensagem padrão 'Invalid value' se omitida). `InvalidColor=clRed` colore a borda visível e uma linha sob o texto, inclusive com Border.Style=psClear; a mensagem pode ser mostrada em label, sem depender apenas da cor. `ClearValidation`, validação aceita ou mudança efetiva de texto limpam o erro. Estado/mensagem são runtime, não publicados para streaming; InvalidColor e OnValidate são publicados.

Mudança de Text durante callback invalida seu resultado e retorna False sem aplicar erro à versão nova. Validação recursiva retorna False; destruição do sender também retorna False sem acessar o objeto destruído. Exceções propagam ao chamador, restaurando o guard para uma próxima tentativa. O chamador continua responsável pelo lifetime após chamar TryValidate: não deve usar um editor que seu próprio callback destruiu.

O botão 'Validar editor central' demonstra mínimo de 3 caracteres após Trim; exibe o resultado sem gravar o candidato transformado. O handler não inclui conteúdo de senha nas mensagens. Em uma futura integração inplace, o adaptador e a grade continuarão responsáveis pela validação final e pelo commit.

## Menu de edição

`DefaultContextMenu=True` fornece um TPopupMenu LCL criado sob demanda e possuído pelo editor: Undo, Redo, Cut, Copy, Paste, Delete selection e Select all. Captions são resourcestrings traduzíveis. O estado é atualizado ao abrir conforme Enabled, ReadOnly, seleção, histórico, PasswordChar e disponibilidade de texto no clipboard. PasswordChar bloqueia copiar/recortar; excluir seleção continua permitido sem passar pelo clipboard.

Um `PopupMenu` atribuído pela aplicação tem prioridade, inclusive com DefaultContextMenu=False; a aplicação permanece proprietária desse menu. Removê-lo restaura o menu padrão se habilitado. `OnContextPopup` mantém o fluxo da LCL e pode marcar Handled para impedir a abertura; não é um evento de commit. Clique direito e acionamento por teclado seguem a implementação de contexto do widgetset. Não há foco/seleção forçados ao abrir; as ações operam na seleção existente.

O menu usa aparência nativa do widgetset e não recebe as cores do editor. Nenhum menu externo é modificado. A checkbox 'Menu de edição' no demo liga/desliga o menu padrão dos três editores; teste também seleção, ReadOnly e PasswordChar antes de abrir pelo clique direito.

## Tradução e seleção por mouse

As captions do menu são resourcestrings da unidade ModernEdit. O arquivo [modernedit.pt_BR.po](../tests/fixtures/modernedit.pt_BR.po) é usado pelo teste de localização. A interface do demo usa inglês. A aplicação pode usar a infraestrutura i18n do Lazarus ou carregar explicitamente:

```pascal
uses Translations;

// Use a valid path for the application’s selected locale.
TranslateUnitResourceStrings('ModernEdit', 'languages/modernedit.pt_BR.po');
```

Reabrir o menu atualiza suas captions com as resourcestrings vigentes, inclusive quando o menu foi criado antes de trocar o idioma. Menus externos continuam sendo responsabilidade da aplicação. A mensagem padrão de validação também virou resourcestring; mensagens fornecidas por OnValidate pertencem à aplicação. As captions do formulário de demonstração não foram internacionalizadas neste incremento.

Com AutoSelect=True, receber foco por clique ou teclado seleciona tudo. O primeiro clique não desfaz a seleção ao soltar o mouse; um clique posterior reposiciona normalmente o caret. Shift+clique mantém extensão de seleção. Se o primeiro clique se tornar um arraste horizontal de mais de 3 pixels lógicos, a seleção passa a partir do ponto inicial do arraste.

Durante o arraste, manter o mouse fora da área útil à esquerda/direita estende a seleção continuamente e rola para manter o caret visível (timer de 50 ms, passo limitado a 12 grafemas (12 símbolos no modo de senha)). Retornar à área útil interrompe o timer e volta ao hit-test normal. Soltar o botão, perder foco ou perder captura encerra o arraste. ReadOnly permite seleção; PasswordChar usa as métricas mascaradas. A checkbox AutoSelect no demo permite conferir esses caminhos com texto longo.

## Palavras, undo agrupado e hit-test

Digitação contínua, sem seleção e no mesmo ponto de inserção, forma um único grupo de undo enquanto o intervalo entre entradas não ultrapassar 1000 ms. Navegação, mudanças de seleção, perda de foco, validação, undo/redo e operações explícitas como SelText/colagem interrompem o grupo. Substituir uma seleção é uma operação separada da digitação seguinte; Backspace/Delete não são agrupados nesta etapa. O limite continua sendo 100 snapshots/grupos. OnChange continua ocorrendo para cada mudança efetiva de Text, não só por grupo. PasswordChar continua sem histórico.

Duplo clique e navegação por palavras distinguem espaços Unicode, palavras e grupos de pontuação/símbolos. Letras, números, marcas combinantes e pontuação conectora (incluindo underscore) compõem palavras; vírgula e hífen são limites. Ctrl+setas (Option+setas no macOS) e exclusão por palavra usam a mesma classificação. Isso não é segmentação linguística completa Unicode/UAX #29: apóstrofos e hífens separam grupos; navegação por caractere usa grafemas estendidos Unicode 17, preservando offsets públicos em pontos de código. Em PasswordChar, duplo clique seleciona tudo e navegação por palavra continua indo aos extremos.

O hit-test usa busca binária sobre os meios entre prefixos medidos, em vez de medir todos os prefixos em cada movimento. A conversão de índices de CharCase=ecNormal também evita o mapeamento repetido de prefixos convertidos. Há cache sob demanda das larguras de prefixos; layout complexo e benchmark continuam pendentes; textos complexos/RTL continuam pendentes e a busca pressupõe avanços horizontais ordenados no caso de texto simples suportado.

Para experimentar: digite uma palavra, use Undo/Redo; depois mova o caret ou faça uma pausa e digite novamente. Compare duplo clique em `ação, teste_2!` com clique na vírgula. O texto de ajuda do demo indica esses comportamentos.

## Metadados de acessibilidade e caret

O controle publica AccessibleName e AccessibleDescription e usa `AccessibleRole=larTextEditorSingleline` por padrão. AccessibleValue é consultável em runtime e acompanha Text; com PasswordChar ativo, retorna vazio tanto no controle quanto no objeto acessível LCL. Ao mudar Text ou PasswordChar, a cópia usada pela camada acessível é atualizada; a criação do handle também recebe o valor adequado. Não publique dados sensíveis em nome/descrição fornecidos pela aplicação.

Isso é infraestrutura básica, não um backend de acessibilidade completo: seleção, estados editável/desabilitado/focado, ações de edição, notificações e leitura por NVDA/VoiceOver ainda precisam de implementação/validação por widgetset. A LCL define os limites do backend existente; o controle não declara conformidade com leitores de tela. Text/SelText continuam acessíveis por código.

`CaretBlinkInterval=500` é o intervalo de alternância em milissegundos; 0 mantém o caret aceso enquanto focado/habilitado e sem seleção. Valores negativos viram 0. `CaretWidth=1` usa pixels lógicos a 96 DPI (limitado a 1..16); `CaretColor=clDefault` usa a cor efetiva de Font.Color; se a própria fonte usa clDefault, resolve GetDefaultColor(dctFont), evitando que o brush interprete o valor como cor de fundo. O caret é recortado na área útil; rolagem reserva espaço para sua largura. Digitação/movimento reiniciam a fase visível; perda de foco ou Enabled=False interrompem o timer. O ajuste não consulta automaticamente a preferência do sistema, pois não há API uniforme adotada neste backend.

A checkbox 'Caret largo e sem piscar' demonstra largura 3, cor de destaque e intervalo 0 no editor central. Os três editores têm nomes/descrições acessíveis no .lfm. A aparência do caret e o comportamento com leitor de tela ainda precisam de conferência gráfica real.

## Aparência por estado e ícone de paleta

`Appearance.Hover`, `.ReadOnly` e `.Disabled` fornecem sobrescritas opcionais de `Color`, `BorderColor` e `Font`. Color/BorderColor=clDefault herdam a cor base; ParentFont=True herda a fonte do editor. Alterar a fonte do estado ativa ParentFont=False; nesse caso a fonte inteira é usada, inclusive suas métricas. Para mudar só sua cor preservando tamanho/família, primeiro use `Appearance.ReadOnly.Font.Assign(Edit.Font)` e então `.Font.Color := ...`. Voltar ParentFont=True restaura a herança. Não há TextColor duplicado.

Precedência de estado: Disabled > ReadOnly > Hover > base. Com Enabled=True, InvalidColor e FocusColor têm precedência sobre a borda do estado; desabilitado não desenha indicação de erro/caret e usa cinza para texto quando herda a fonte. TextHintColor e cores de seleção continuam com seus contratos próprios. Padding/borda da geometria continuam globais. Layout, caret, hit-test, pintura e AutoSize usam a fonte efetiva; prefira métricas iguais no hover para evitar resize ao entrar/sair quando AutoSize=True.

Os objetos persistentes aceitam Assign e notificam o editor; use BeginUpdate/EndUpdate com try/finally para agrupar configuração. As propriedades anteriores de aparência continuam funcionando como valores base. A checkbox 'Estilos' demonstra hover e fundo readonly e desabilita o editor inferior; a troca claro/escuro do demo configura paletas de estado compatíveis.

O [ícone de paleta](../icons/README.md) está incluído na unidade de registro moderncontrolsreg.pp. Recompile/reinstale seu pacote manualmente para atualizar a IDE. .lpk/.lpi/.lpr foram preservados.

## Integração na grade

A TModernGrid agora oferece uso deste controle em mcdText/mcdNumber como padrão, com migração do seletor legado. Veja [contrato e demo da grade](<../docs/ModernGrid - inplace text.md>). Este demo continua standalone e seus arquivos de projeto foram preservados.

## Cache de medições

O texto exibido (incluindo máscara) e as larguras de prefixos são mantidos em cache. Cada prefixo é medido somente quando necessário; mover caret, seleção ou scroll não invalida essas medidas. Texto, máscara, fonte, DPI e transições/configurações de estado invalidam o cache antes de reutilizá-lo. O cache não altera Text, CharCase ou o contrato de índices UTF-8. Não há benchmark nem suporte adicional a RTL/grafemas por causa dessa otimização.

## Escopo entregue

Pintura integral própria, sem ThemeServices e sem TEdit oculto. Fonte, Color, Border: TPen, Padding e cores de foco/seleção são configuráveis. Layout usa TTextLayout; Alignment usa TAlignment. AutoSize=False por padrão; AutoSize=True ajusta somente a altura pela fonte/padding vertical/borda, preservando a largura definida por código ou layout, como TEdit da LCL.

Text programático limpa histórico e Modified, preserva MaxLength como restrição de futuras inserções e dispara OnChange se mudar. Entrada por teclado/SelText/clipboard respeita ReadOnly e MaxLength; índices de seleção contam pontos de código UTF-8, com SelStart zero-based. Caracteres de controle são substituídos por espaços para manter uma única linha. Undo/redo guardam até 100 estados/grupos, incluindo seleção, fonte de capitalização e Modified, com agrupamento da digitação contínua. BeginUpdate/EndUpdate agrupam atualizações visuais, não suprimem OnChange.

Ainda não há: máscaras de formatação, modos System/Custom alternáveis, interface genérica inplace ou backend completo de acessibilidade/IME. Navegação/exclusão de grafemas combinados e emoji compostos estão implementadas; métricas reais, ligaturas, RTL e scripts complexos continuam sem garantia de layout correto. Seleção por palavras usa categorias Unicode básicas; hit-test usa busca binária e cache sob demanda de prefixos medidos, sem layout complexo completo. O caret é pintado com intervalo/largura/cor configuráveis, ainda sem leitura automática das preferências do sistema. Não usar ainda como substituto geral de TEdit.

## Validação executada

Incremento atual em FPC 3.2.4/LCL 4.8: suíte nogui passou com testes determinísticos de reutilização/invalidação de medidas por texto, fonte, máscara e estado. A grade também foi testada sem janela com editores de texto/número/lista/data acompanhando scroll e preservando candidatos. Compilação para Cocoa sem link; métricas gráficas e interação de janela continuam pendentes.

Appearance: testes nogui de herança de fonte, prioridade Disabled/ReadOnly/Hover, cores e streaming passaram. Ícone: PNGs de 24/36/48 px com alpha e recursos RCDATA carregados/decodificados em teste. Código/recurso do demo e unidade de registro compilados sem link. Não foram executados rebuild da IDE nem validação gráfica dos novos estados.

Metadados/caret: testes nogui passaram para defaults, limites de largura/intervalo, valor acessível normal/mascarado e streaming de nome, descrição e configuração do caret. Demo compilado para Cocoa sem link. Nenhum leitor de tela, notificação nativa ou timer/caret em janela foi validado nesta etapa; .lpi/.lpr preservados.

Testes nogui passaram para agrupamento de digitação UTF-8, pausa simulada com relógio determinístico, separação por caret/seleção/SelText, undo/redo e segmentação por pontuação, underscore/dígitos e marcas combinantes. Código/recurso do demo compilados para Cocoa sem link. Hit-test otimizado revisado estaticamente; métricas reais, mouse e desempenho continuam pendentes de avaliação gráfica/benchmark.

Tradução pt-BR carregada e captions de menu já criado atualizadas em teste nogui: PASS. Código/recurso do demo compilados para Cocoa sem link. AutoSelect pelo mouse, captura e rolagem contínua por arraste precisam de validação manual em widgetset gráfico; não foram cobertos por testes nogui.

Menu: testes do modelo com backend nogui e registro das classes-base LCL de menu (sem janela nativa) passaram para permissões de ReadOnly/PasswordChar, exclusão da seleção, desativação e prioridade/remoção de popup externo. Código/recurso do demo compilados para Cocoa sem link. Abertura por mouse/teclado e clipboard reais continuam pendentes de conferência gráfica.

Validação explícita: testes nogui de rejeição/aceite, candidato transformado sem alteração de Text, limpeza do erro, streaming de InvalidColor, callbacks mutantes, recursivos, com exceção e destruição do sender passaram. Código/recurso do demo compilaram para Cocoa sem link; feedback visual de erro e clique no botão ainda precisam de conferência gráfica.

Recuperação de CharCase no demo e PasswordChar: testes nogui passaram para representação UTF-8, edição mascarada sem histórico, recorte bloqueado e streaming. Código/recurso do demo compilados para Cocoa sem link, usando paths fornecidos na linha de comando e sem alterar o projeto Win64. Transferência de clipboard e pintura em janela não foram testadas nesta etapa.

O usuário confirmou funcionamento satisfatório da primeira versão. Isso é mantido como referência; o widgetset desse relato não foi informado. Para TextHint/RoundedCorners, compilação da unidade e testes nogui passaram, incluindo defaults, streaming dos valores novos e ausência de mudanças no valor/eventos por configuração visual. Código/recurso do demo atual também compilados com Cocoa, sem etapa de link. A pintura nova ainda precisa de conferência visual pelo usuário.

Em 2026-11-09, macOS aarch64, FPC 3.2.2 e LCL 4.8:

- Unidade compilada; testes de modelo/streaming em `../tests/modernedit_model_test.lpr` executados com backend nogui: PASS.
- Código do demo e recurso compilados para Cocoa. Link do executável bloqueado por símbolos UserNotifications nos objetos Cocoa instalados; mesmo adicionando o framework, o linker reportou `malformed method list atom` em `cocoawsextctrls.o`.
- Pintura, clipboard real, foco, teclado real, AutoSize/DPI e acessibilidade não foram validados em janela. Nenhum widgetset gráfico é declarado validado.

Para reproduzir o teste de modelo, a partir da raiz, com `fpc` configurado e `LAZARUS_DIR` apontando para sua instalação (ajuste arquitetura se necessário):

```sh
mkdir -p /tmp/modernedit-model
fpc -Fu. \
  -Fu"$LAZARUS_DIR/lcl/units/$(fpc -iTP)-$(fpc -iTO)" \
  -Fu"$LAZARUS_DIR/lcl/interfaces/nogui" \
  -Fu"$LAZARUS_DIR/components/lazutils/lib/$(fpc -iTP)-$(fpc -iTO)" \
  -Fu"$LAZARUS_DIR/packager/units/$(fpc -iTP)-$(fpc -iTO)" \
  -FU/tmp/modernedit-model -FE/tmp/modernedit-model tests/modernedit_model_test.lpr
/tmp/modernedit-model/modernedit_model_test
```

O diretório de saída separado evita misturar unidades nogui com o demo gráfico. Para instalar manualmente no futuro, adicione ModernEdit.pas ao seu pacote e registre TModernEdit numa unidade de design-time com RegisterComponents; a unidade runtime já registra a classe para streaming e não usa LazarusPackageIntf.

## Grafemas — incremento 2026-11-10

Setas simples, Shift+setas, Backspace/Delete, duplo clique e hit-test passam a respeitar grafemas estendidos Unicode 17: `e` + acento combinante, famílias emoji ZWJ, tons de pele e bandeiras não são fragmentados por essas operações. A seleção por arraste usa as mesmas fronteiras, inclusive no scroll automático. Palavras continuam com a classificação básica anterior, mas seus extremos são ajustados para não cortar um grafema.

A API não mudou de unidade: SelStart/SelLength continuam contando pontos de código UTF-8, zero-based. Um `e` + acento ocupa dois pontos de código e um passo de seta. SelText programático conserva os offsets exatos; se uma seleção programática parcial for apagada pelo usuário, o intervalo é expandido para o grafema completo. Digitação com caret programático interior encaixa a posição numa fronteira; a API continua permitindo offsets interiores explicitamente.

MaxLength continua em pontos de código e restringe inserções, sem truncar Text existente. Quando só parte de um grafema de entrada cabe, essa parte não é inserida. Se nada couber, o valor selecionado não é apagado nem se cria undo. Não há normalização nem conversão de todos os índices para grafemas. PasswordChar mantém um símbolo e uma parada por ponto de código, para não expor o tamanho dos grafemas do valor mascarado pela navegação.

O botão **Test graphemes** carrega exemplos no editor central; confira setas, Shift, Backspace/Delete e undo. Para distribuir os fontes, inclua também ModernEditUnicode.pas e unicode/grapheme_tables.inc; não há dependência de biblioteca externa ou rede em runtime. A origem/licença das tabelas e o gerador reproduzível estão em [Unicode](../unicode/README.md).

**Validação:** 766 casos oficiais Unicode 17, testes de modelo do editor (incluindo hit-test com medidas simuladas) e regressão da grade passaram em FPC 3.2.4/LCL 4.8 macOS aarch64. Demo Cocoa compilado com recursos, sem link. Uma compilação limpa revelou uso incorreto de OnHide num teste antigo da grade; ele foi substituído pelo handler LCL de visibilidade e agora exige que a reentrada tenha sido exercitada. Não houve alteração no runtime da grade.

**Ainda pendente:** IME/preedit/teclas mortas e candidatos, métricas/shaping/BiDi/ligaturas, acessibilidade completa e validação gráfica de mouse/teclado nos widgetsets alvo. O teste do segmentador não comprova desenho desses textos nem paridade total com TEdit. Próximo incremento recomendado do editor: mecanismo de composição IME e posicionamento nativo do ponto de inserção, começando por uma prova por widgetset.

## AutoSize e entrada suplementar UTF-16 — correções 2026-11-10

`Resize`, caret e seleção agora só atualizam scroll/pintura: não invalidam o tamanho preferido nem reiniciam AdjustSize. Alterações de texto, fonte/estado, padding, borda e máscara invalidam as métricas apropriadas; BeginUpdate/EndUpdate adiam o ajuste solicitado até o fim do lote. Isso remove a recursão `TControl.InvalidatePreferredSize loop detected` com AutoSize=True. Como no TEdit da LCL, não há largura preferida pelo conteúdo: AutoSize ajusta apenas altura pela fonte/padding vertical/borda, sem incluir Text ou TextHint no cálculo da largura. A checkbox **AutoSize (editor superior)** permite testar vazio, digitação e limpeza; ao desligar, restaura a altura do exemplo; largura e ancoragem permanecem sob controle do formulário.

No Win32 da LCL 4.8 (`win32callback.inc`, DoMsgChar), pares substitutos UTF-16 seguem o fallback LM_CHAR, enquanto BMP usa IntfUTF8KeyPress. O decodificador reúne high+low surrogate e envia um único escalar UTF-8 pelo fluxo de eventos LCL; a primeira tentativa de alcançá-lo somente por LM_CHAR não resolveu o seletor real do Windows, conforme relato posterior do usuário. A ponte HWND descrita abaixo substitui essa suposição. Não grava metades isoladas; foco, recriação de janela, navegação, alterações de Text e transições ReadOnly/Enabled descartam unidades pendentes. O valor reconstruído segue OnUTF8KeyPress, CharCase, MaxLength, histórico e validação existentes; isso não implementa composição IME/preedit.

A [documentação WM_CHAR da Microsoft](https://learn.microsoft.com/en-us/windows/win32/inputdev/wm-char) especifica esse envio UTF-16 em janelas Unicode. O coração básico pode entrar pelo caminho BMP; muitos outros emojis exigem um par. Logo, não inserir o caractere no Text é problema de entrada, distinto da fonte. Falta de glifo, fallback e desenho monocromático/colorido dependem também da fonte/backend gráfico; este incremento não adiciona suporte a emoji colorido. Para distinguir, observe o status do demo (bytes/pontos) e copie o texto para um editor nativo. Uma sequência emoji pode ter vários pontos de código, mesmo sendo um grafema.

**Verificação executada:** novo teste nogui de AutoSize vazio/preenchido em pai com AutoSize, cache ao mover caret, atualização em lote e limpeza; mensagens LM_CHAR sintéticas para pares, eventos únicos, veto de entrada, undo/redo, baixo isolado, interrupção e transições de estado. Suítes existentes do editor e da grade passaram. FPC 3.2.4/LCL 4.8, macOS aarch64; demo Cocoa compilado com recursos, sem link. O seletor real de emojis do Windows, design-time e AutoSize com métricas gráficas reais ainda precisam de confirmação; não foram executados aqui. Projetos/pacotes não foram alterados.


### AutoSize somente vertical — 2026-11-10

Revisão do contrato para equivalência com TEdit: o fonte LCL 4.8, `include/customedit.inc`, retorna PreferredWidth=0 em CalculatePreferredSize. TModernEdit faz o mesmo; Width, Anchors, Align e Constraints continuam controlando a largura, independentemente do texto, máscara e padding horizontal. A altura segue fonte efetiva, padding vertical e borda; constraints/ancoragem ainda podem limitá-la. AutoSize=False continua sendo o padrão do TModernEdit.

Teste nogui verifica largura inicial não padrão, conteúdo longo/vazio, nova largura definida com AutoSize ativo, padding horizontal, lote e ajuste de altura por padding vertical. Validação gráfica no form/IDE ainda depende dos widgetsets alvo.


## Emoji Win32 — ponte nativa após reprodução negativa

O usuário confirmou que a tentativa baseada só em LM_CHAR não inseria um rosto sorrindo pelo seletor do Windows. O teste com Perform(LM_CHAR) verificava o decodificador, não o encaminhamento pelo widgetset; não deve ser tratado como teste nativo.

Foi adicionada uma ponte por HWND exclusivamente sob MSWINDOWS + LCLWin32. Ela usa [SetWindowSubclass](https://learn.microsoft.com/en-us/windows/win32/api/commctrl/nf-commctrl-setwindowsubclass) de Comctl32 (API do sistema) para consumir WM_CHAR de pares substitutos antes do filtro da LCL. BMP continua no caminho original, evitando duplicidade. [WM_UNICHAR](https://learn.microsoft.com/en-us/windows/win32/inputdev/wm-unichar) também é tratado como escalar UTF-32, com resposta ao probe UNICODE_NOCHAR e rejeição de valores inválidos. Não é uma nova implementação de IME/preedit nem de fonte/color emoji.

A ponte é instalada em CreateWnd e retirada em DestroyWnd, WM_NCDESTROY ou no início da destruição do componente; mensagens não relacionadas seguem DefSubclassProc. Código condicionado ao widgetset impede usar um handle Qt/GTK como HWND. Não há biblioteca de terceiros, mas esta exceção nativa é necessária porque a entrega LCL do evento foi insuficiente no Windows. Projetos Lazarus Win32 normalmente definem LCLWin32; builds manuais precisam definir esse símbolo junto do backend correto.

**Teste novo para Windows:** [modernedit_win32_input_test.lpr](../tests/modernedit_win32_input_test.lpr). Compilar como aplicativo LCL com widgetset Win32 (`-dLCLWin32` em builds manuais), caminho do projeto/LazUtils/LCL e ModernEdit. Ele cria HWND real e envia SendMessageW: par do rosto U+1F600, BMP, UTF-32/probe, veto de OnUTF8KeyPress e ciclos de criação/destruição. Não usa Perform para simular o caminho nativo. Recriação de HWND, seletor real, Win32/Win64 e callbacks destrutivos permanecem cenários a executar/documentar no Windows.

**Verificado aqui:** teste nogui de layout/decodificador passou e demo Cocoa compilou com recursos, sem link, em FPC 3.2.4/LCL 4.8 macOS aarch64. A ramificação nativa e o teste HWND não foram compilados/executados no Windows neste ambiente. Posteriormente, o usuário confirmou compilação e entrada dos outros emojis no Windows, além de AutoSize vertical correto; isso encerra os bugs relatados, sem equivaler à execução do teste HWND separado ou ao aceite completo de IME.


### Compilação do callback Win32

O erro de tipo em RemoveWindowSubclass foi reproduzido num exemplo isolado do FPC: @NomeDaFuncao dentro da própria função era interpretado como Pointer para o resultado. As chamadas SetWindowSubclass/RemoveWindowSubclass agora recebem o retorno de uma função auxiliar SUBCLASSPROC, que obtém o endereço fora do callback; não se força um cast de Pointer. A correção do padrão compilou no teste isolado local. Compilação Win32/Win64 e execução nativa da ponte continuam a confirmar no Windows.


Chamadas de criação de retângulos na unidade runtime agora usam Types.Rect explicitamente. A importação Windows expõe o tipo RECT e fazia o compilador interpretar Rect(a,b,c,d) como conversão de tipo, causando o erro de sintaxe no primeiro separador. As quatro chamadas foram qualificadas; compilação Cocoa verificada, confirmação de compilação/entrada nativa Windows ainda pendente.


### Confirmação funcional no Windows — 2026-11-10

Confirmação do usuário em 2026-11-10: compilação no Windows concluída, entrada dos outros emojis (incluindo o caso de rosto sorrindo antes reportado) funcionando e AutoSize ajustando somente a altura conforme esperado. O relato não identifica arquitetura/versão exata do Windows nem confirma execução do teste HWND separado; esses detalhes e a matriz de IME/acessibilidade continuam pendentes.


Primeiro incremento IME no Win32: a ponte posiciona a janela de composição no início da seleção ou no caret, respeitando o scroll e o recorte do editor, e posiciona a lista de candidatos abaixo da linha de texto. A interface de composição é fornecida pelo Windows. A validação nativa com IMEs segue pendente. Para testar no demo, ative um IME japonês ou chinês no Windows e inicie uma composição no meio de texto rolado ou com uma seleção. Confira a posição das janelas e repita com Layout superior e inferior.


No Win32, Enter e Escape recebidos pelo editor durante a composição IME são consumidos antes dos eventos da grade. A soltura da mesma tecla continua protegida quando a composição termina entre o pressionamento e a soltura. O teste sem interface gráfica passou no macOS. O cenário Windows foi acrescentado ao teste nativo e aguarda execução.


O TModernEdit usa Command+setas para os extremos da linha no macOS, com Shift para estender a seleção. Ctrl+Alt fica fora dos atalhos de edição para preservar a digitação por AltGr. O registro global de classe na inicialização foi removido conforme solicitado. O teste exploratório com IME japonês foi confirmado pelo usuário. A validação por plataforma, os casos de Enter/Escape na grade e os testes com leitores de tela seguem pendentes.

O usuário testou a composição com o IME japonês e relatou comportamento semelhante ao TEdit nos casos experimentados. O teste foi exploratório. A plataforma e os cenários específicos de Enter/Escape na grade não foram informados.

UseSystemCaretBlink permite seguir a preferência de piscar do Windows no widgetset Win32. O padrão mantém CaretBlinkInterval. O valor zero mantém o caret fixo. Clear, Undo e Redo preservam valor e seleção quando o editor está desabilitado. A confirmação com leitores de tela e a validação do piscar no Windows seguem pendentes.


## TModernEditButton

Na aba **TModernEditButton**, digite um termo e clique em **Search**. No segundo campo, clique no ícone para limpar o texto. F4 aciona o botão do editor focado. Os dois campos ligam a ação por `OnButtonClick`. O botão de limpeza usa um glifo padrão da LCL em `Button.Glyph`, com `Button.Caption` vazio e uma dica de uso. Ajuste **Search button width** para conferir o espaço disponível para digitação e use a cor de fundo e as opções Flat, cantos e borda para comparar os dois botões. A configuração está em [ueditdemo.lfm](ueditdemo.lfm).

O fonte do demo foi compilado e linkado com Cocoa no macOS ARM64 (FPC 3.2.4, com o framework UserNotifications informado ao linker). Um teste isolado verificou a geometria, a visibilidade, F4 e o streaming do componente. A validação gráfica do formulário, o Designer do Lazarus e o Windows estão pendentes.

## ComboBox

A lista usa `TModernListBox`. No exemplo **Selection only**, role para ver o quarto item. Alterne a paleta e compare a barra vertical do combo com a barra de **Accent color**.

Na aba **TModernComboBox**, compare **Selection only** com **Editable**. As paletas azul e verde coordenam campo, contorno, botão de seta e lista. Abra a lista pelo botão, por F4 ou por ↑/↓ nos dois modos, navegue com as setas e confirme com Enter. Esc ou um segundo clique na seta fecha o popup preservando o valor. Confira a sombra nativa e se todos os itens cabem na lista sem rolagem quando há espaço no monitor. No segundo exemplo, também é possível digitar texto livre. O grupo **Appearance** aplica aos três campos os ajustes de cantos, borda, largura e fundo do botão e fundo do item selecionado.

Use **Accent color** para conferir a amostra no campo e na lista do TModernColorBox. O exemplo começa em **Teal** e inclui **None**.

Os combos de texto usam `AutoComplete`. Digite **lei** no campo de seleção para escolher **Leipzig** ou **ca** no editável para sugerir **Café**.

Os três campos usam `AutoSize` para acompanhar a altura da fonte, o padding e a borda. Selecione **Leipzig** ou digite **gpqj** no campo editável para conferir os descendentes.

O demo e a unidade de registro foram compilados com FPC 3.2.4 e LCL 4.8 no macOS ARM64. O teste isolado em nogui verificou streaming dos itens Unicode, seleção, estilo e cor e atribuição de texto livre. Aparência e interação do popup ainda precisam de validação gráfica.

## ListBox

No ModernControlsDemo, os exemplos de uma e de várias colunas usam alturas uniformes. Na lista de veículos, a dica mostra o item sob o ponteiro. Role sobre os itens ou a barra vertical. Ao atingir o limite, continue na mesma direção para rolar a página.

Na aba **TModernListBox**, use Tab e as setas para navegar ou selecione com o mouse. Alterne **Rounded corners**, **Show border** e **Multiple selection**. Com a seleção múltipla ativa, use Ctrl ou Command para alternar itens e Shift para selecionar um intervalo. Digite um prefixo para localizar um item. A lista inclui itens Unicode suficientes para exercitar a rolagem.

## NumberBox

Na aba **TModernNumberBox**, altere a massa em gramas e pressione Enter, saia do campo ou clique em **Validate**. Experimente `18,5`, `101`, um sinal isolado e o campo vazio. O formulário configura `Value = 18.5` e limites de 0 a 100. O ajuste por passo para nos limites. `PrefixCaption = 'Mass'` e `SuffixCaption = 'g'` aparecem dentro do campo, sem participar de `Value` ou `Text`; o texto aceito aparece abaixo do campo. Os rótulos usam `CaptionFont` e a cor de texto secundário do tema ativo. O exemplo de massa usa duas casas decimais no ajuste por passo. No ModernControlsDemo, o campo **Area** começa com duas casas e aceita valores positivos e negativos.

O seletor **Spin button layout** alterna entre botões ocultos, empilhados à direita, lado a lado à direita e um em cada lado. Ajuste **Increment** (inicialmente 0,5) e use os botões ou ↑/↓ para aplicar o passo. Com **Mouse wheel adjusts value** marcado, a roda aplica o mesmo passo quando o campo tem foco. Use os seletores de cor e as opções **Flat buttons** e **Rounded button corners** para configurar os dois botões.

Use **Button symbol** para comparar setas/sinais com os chevrons padrão e **Symbol color** para ajustar o contraste com o fundo dos botões.

## Editor de data

Na aba **TModernDateEdit**, o primeiro campo usa máscara `dd-mm-yyyy`, exige preenchimento e abre o calendário com a semana iniciando na segunda-feira. O segundo aceita uma data ISO opcional, com digitação livre. Use **Validate** para verificar data civil e vazio. Abra o calendário pelo botão ou F4, navegue com as setas e confirme com Enter ou clique em um dia. Esc fecha o dropdown preservando o texto.


## Memo

No ControlsDemo, o memo da aba **Editors** usa `BorderSpacing.Top` para afastar o campo do título e `Constraints` para definir a largura e a altura mínimas.

A aba **TModernMemo** tem um campo editável com várias linhas e uma prévia somente leitura com cores e padding personalizados. Alterne **Word wrap**, redimensione o formulário e adicione linhas para testar a rolagem. Use Shift com as setas para selecionar, Ctrl ou Cmd com A/C/X/V para seleção e clipboard e Ctrl ou Cmd com Z para desfazer. Shift+Ctrl/Cmd+Z refaz. Experimente copiar texto da prévia.


## Checkbox

Na aba **TModernCheckBox**, clique na caixa ou no rótulo **Review status** ou
use Tab e Espaço. O exemplo começa no estado misto e percorre os três estados.
A aba compara o controle com um `TCheckBox` da LCL e inclui exemplos somente
leitura e desativado. A cor de seleção, o raio e o estado inicial são definidos
no formulário `ueditdemo.lfm`.

## Radio button

A aba **TModernRadioButton** abre com **Standard delivery** marcada. Clique no
rótulo de **Express delivery** para mudar a seleção e conferir as cores
personalizadas. Use Espaço, as setas ou os mnemônicos das legendas para selecionar.
As setas pulam **Scheduled delivery**, que está desativada.


## Badge

A aba **TModernBadge** mostra um status suave, um alerta contornado e uma legenda ghost. Cada variante inclui um exemplo **Custom** com a mesma cor base. O painel **Review queue** hospeda o contador e um ponto com a dica **Queue online**. Todos os badges da aba são definidos no formulário Lazarus. Troque o tema na barra superior para comparar os mesmos tons nas variantes Soft, Solid, Outline e Ghost.
No grupo **With glyphs**, alterne **Extra small** a **Extra large** e
compare as bordas e os pares com direções opostas.

## Hora

Abra a aba **TModernTimeEdit** para experimentar o campo com cantos arredondados e botão azul, e o campo obrigatório com segundos. Clique no relógio ou pressione F4 para abrir o seletor. O segundo campo demonstra cores próprias para o popup. Use a roda ou clique nos valores para mover cada coluna. Tab ou as setas horizontais trocam de coluna. Confirme com Enter ou **Apply**, ou use Esc para cancelar. Edite o segundo campo e clique em **Validate** para verificar o formato ou o estado vazio.


## Switch

Na aba **TModernSwitch**, clique nos dois primeiros exemplos ou use Tab e Espaço
para alternar o estado. Os rótulos **On** e **Off** acompanham o valor de `Checked`.
O segundo exemplo começa ligado com cores personalizadas, e o terceiro mostra o estado ligado e desabilitado.


## Abas

No ModernControlsDemo, abra **Navigation** e localize **TModernTabs**. O
exemplo Border usa tamanhos pelo conteúdo, separadores e **+** depois
das abas. Lift mostra a aba ativa conectada à borda superior da faixa inferior. Box
tem contorno e cantos retos. A faixa vertical usa **+** antes das abas.
Clique em **+** ou pressione Insert com a faixa focada para acrescentar
uma aba fechável.

Na aba **TModernTabs**, escolha **Border**, **Lift** ou **Box** no seletor **Tab style**. Clique em **Overview**, **Activity** ou **Settings** para navegar no `TNotebook`. Com a barra focada, use ←/→ para navegar de forma circular e Home/End para ir à primeira ou à última página. O estilo pode mudar com qualquer página selecionada.

**Activity** mostra um badge de contagem. Clique em **New document** para abrir outra aba com glifo e um badge em ponto. Feche uma aba pelo × ou pressione Delete com essa aba ativa e a barra focada. Marque **Keep Activity open** para experimentar o veto ao fechar **Activity**.

Marque **Custom tab appearance** para comparar os padrões com abas mais estreitas, sublinhado mais espesso em Border, cantos mais arredondados em Box e botão × visível só na aba ativa. Passe o ponteiro sobre as abas e sobre o × para conferir as cores de hover.

Clique em **New document** várias vezes até aparecer **…**. Use a roda sobre a faixa para percorrer as abas ou abra **…** para escolher qualquer documento, incluindo os que ficaram fora da área visível. Com foco na barra, F4 abre o mesmo menu.

## Hyperlink

Na aba **TModernHyperlink**, use Tab para focar **Open Example Domain**. Clique ou pressione Enter ou Espaço para abrir o endereço configurado. Pressione Tab novamente para comparar com **Open without focus border**, que recebe foco com `ShowFocusBorder = False`. **Disabled link** mostra o estado desativado. Os três exemplos são definidos no formulário Lazarus.

## Status Bar

Na aba **Feedback**, clique no painel **1000 records** para alternar a
legenda do indicador verde. A barra **Importing** mostra progresso
determinado e o anel **Syncing** gira sem legenda. Arraste o slider
**Zoom** ou ajuste-o com as setas após focalizá-lo para ver a
porcentagem mudar. O último painel mostra texto e ícone.

## Progress ring

Na aba **TModernProgressBar**, o slider também ajusta o anel **Progress** de 0 a 100. **Loading preview…** demonstra a animação indeterminada. Ambos usam o tema selecionado na aba **TModernThemeManager**.

## Progress bar

Na aba **TModernProgressBar**, mova o controle deslizante de 0 a 100 para comparar
as barras. A barra amarela avança da direita para a esquerda e mostra o valor
formatado; a barra vertical avança de cima para baixo com a legenda abaixo.

## Segmented gauge

No **ModernControlsDemo**, na aba **Feedback**, o painel **TModernSegmentedGauge**
exibe um exemplo de cota de armazenamento de 512 GB com cinco segmentos coloridos
e o saldo disponível na área restante. Passe o cursor sobre qualquer segmento da
barra ou da legenda para ler a dica formatada, clique em um segmento para atualizar
a linha de status abaixo e use as caixas **Legend**, **Segment hints** e
**Remaining caption** para alternar cada opção em tempo real.

## Alert

Na aba **Feedback** do **ModernControlsDemo**, o painel **TModernAlert** exibe os
cinco estilos semânticos (`makNeutral`, `makInfo`, `makSuccess`, `makWarning` e
`makError`) com título, legenda e ícones vetoriais integrados, seguidos por um
sexto alerta demonstrando a substituição do ícone padrão via `Images`,
`ImageIndex` e `ImageWidth` junto da faixa lateral (`ShowDecoration := True;
DecorationPosition := mpdpLeft`). Os alertas **New version available**, **Storage
almost full** e **Custom image and accent bar** têm `Closable = True`: clique no
botão `×` no canto superior direito para fechar cada alerta (disparando `OnClose`
e atualizando o rótulo de status) e use **Restore closed alerts** para reexibi-los.
Alterne o modo escuro na barra superior para conferir o contraste nos dois temas.

## Rating

Na aba **Selectors** do **ModernControlsDemo**, o painel **TModernRating** apresenta
três instâncias lado a lado: cinco estrelas com meio ponto (`AllowHalf = True`, valor
inicial `3.5`), cinco corações vermelhos em passos inteiros (`Value = 3`) e quatro
círculos verdes com meio ponto e borda de foco desativada (`Max = 4`, `Value = 2.5`,
`ShowFocus = False`). Passe o cursor para ver a
prévia em tempo real, clique ou arraste para definir a nota (clique novamente no valor
atual para limpar para zero), ou navegue por teclado com as setas, `Home`, `End`,
dígitos `0`–`5` e `Delete`. Use **Allow half** e **Read only** no topo do painel ou
**Enabled** na barra da aba para experimentar os estados e acompanhe os valores no
rótulo de status abaixo.

## CheckList

Na aba **Selectors** do **ModernControlsDemo**, o painel **TModernCheckList** exibe
uma lista de módulos com um cabeçalho de seção (`Core modules`), itens pré-marcados
e um item desabilitado (`Experimental (disabled)`). Clique nas caixas de seleção ou
pressione `Espaço` com foco na lista para alternar o estado, use **Check on click**
para permitir alternar clicando em qualquer ponto da linha e **Allow grayed** para
habilitar o terceiro estado (`cbGrayed`). Os botões **Check all** e **Uncheck all**
exercitam `CheckAll` preservando o cabeçalho e o item desabilitado, enquanto o rótulo
de status abaixo atualiza `CheckedCount` e `CheckedItems.CommaText` a cada mudança.

## Slider

No ModernControlsDemo, a seção **TModernSlider** mostra um slider horizontal
com legenda acima e marcas a cada 10 unidades, um intervalo com legenda à
direita e um slider vertical com marcas automáticas. Arraste os puxadores e
compare as legendas ao alternar os temas.

Na mesma aba **TModernProgressBar**, o primeiro `TModernSlider` ajusta o valor
das barras de progresso. **Selected range** mostra os dois valores do slider
abaixo, que tem cores próprias para a trilha, o trecho preenchido, os puxadores
e a borda. O slider de progresso tem fundo próprio. O slider de intervalo
tem fundo transparente e borda de 2 px lógicos. Arraste um puxador ou clique na trilha. Com o controle focado, use
Espaço para trocar de puxador, as setas para mover em incrementos de 5 e Delete
para restaurar o intervalo de 25 a 75 pelo handler de `OnKeyDown`.

## Painel e card

No ModernControlsDemo, o painel de exemplo usa uma faixa de acento à
esquerda. Compare a cor ao trocar o tema.

Na aba **Panel and Card**, compare o painel e o card de texto com sombra ao card de imagem. Edite o campo nativo dentro do painel. Em
**Field notes**, use **Review** para mudar o rodapé para **Reviewed** e
**Reset** para voltar a **Draft**. Experimente as ações com Tab e Espaço.
**Mountain route** exibe uma imagem incorporada ao formulário e usa
`BorderColor = clNone`. Os exemplos são configurados no arquivo
[ueditdemo.lfm](ueditdemo.lfm).

## Chips

No ModernControlsDemo, role o painel de vinhos até a última linha, que deve terminar junto à borda inferior da área visível. O painel usa seleção múltipla e cores de
`ColorPalette`. O painel de queijos mantém seleção única. Clicar um chip
mostra a quantidade selecionada e o último ID no título do exemplo.
No editor, digite **ja** para completar `jane.doe@mail.com`. O valor
`blocked@mail.com` está em `InvalidTokens`. O título acompanha adições e
remoções pela API de eventos.

Na aba Chips do ModernEditDemo, os tópicos usam IDs personalizados e seleção
múltipla com paleta. O campo To completa a partir de dois caracteres e rejeita
`blocked@example.org`.

O campo de chips do ModernControlsDemo mantém a largura e ajusta a altura
com `AutoSize` ao adicionar ou remover destinatários.

A aba **Chips** tem campos **To**, **CC** e **BCC**, cada um com limite de seis
valores. Digite um destinatário e pressione Enter ou vírgula. Remova um chip
pelo × ou retire o último com Backspace enquanto o campo estiver vazio.
Adicione destinatários até a faixa transbordar. Com o cursor no início do editor, use ← para focar os chips e → para voltar à entrada. Toda a faixa acompanha o foco sem barra visível. Compare a moldura padrão de **To**, os cantos arredondados e o padding de **CC**, e a borda tracejada com texto alinhado à direita de **BCC**. Abaixo dos campos há painéis com quebra de linha e faixa horizontal
e exemplos das quatro variantes. Compare os dois chips **Assist** para ver a sombra desfocada do primeiro. Clique em **Filter** para alternar a seleção
e no × de **Input** para ocultá-lo. Use a aba **TModernThemeManager** para
trocar a paleta compartilhada.

O demo foi linkado para Cocoa em macOS arm64. A tentativa de abertura
terminou antes da conferência visual. O teste `modernchips_test` cobre o
modelo, streaming e geometria sem janela.

O teste `modernchips_test --model-only`, executado a partir da pasta
ModernControls, cobre seleção, tokens, metadados, callbacks e streaming.
As configurações novas compilaram nos dois demos para Cocoa. A pintura em
bitmap conferiu as cores e os cantos a 96, 144 e 192 DPI. A interação em
janela e a validação no Windows seguem pendentes para este incremento.


## Avatar

Clique no segundo avatar para alternar o indicador entre ausente e online.

A aba **Avatar** mostra um retrato circular com status Online, iniciais Unicode
em um quadrado arredondado com status Away e uma silhueta quadrada com status
Offline. O retrato está incorporado ao formulário.

## TModernStatBox

Na aba **TModernStatBox**, o indicador com sombra exibe o total de visitas e a variação
em relação ao período anterior. Use **Refresh sample** para alternar os dados.
A imagem está incorporada ao formulário e o indicador segue o tema ativo do demo.

## Divider

Clique no divisor com a legenda `Start` para alterná-la com `Selected`.
O ModernControlsDemo usa `AutoSize` nesse divisor e no divisor vertical
com a legenda `or`.

A aba **Divider** mostra uma linha inteira, uma recuada, uma legenda no
início e um divisor vertical com texto horizontal. Os exemplos usam o
gerenciador de temas do formulário.

## Busca

Na aba **TModernSearchBox**, digite uma consulta e pressione Enter para enviá-la. Clique em ⋯ ou pressione F4 para solicitar opções. O rótulo mostra qual ação foi acionada. O × à direita e Esc limpam o campo.

## Timeline

Abra **Timeline** para ver três eventos de auditoria. Os horários aparecem
à esquerda dos marcadores e as descrições se ajustam à largura da aba.
O último marco usa um círculo preenchido. Alterne o tema do demo para
conferir a superfície, o texto e a linha que conecta os marcos.

## Stepper

Abra **Stepper** para comparar o mesmo processo na horizontal e na vertical.
Clique em **Advance progress** para passar pelas quatro etapas, mostrar o
processo concluído e reiniciar com todas as etapas pendentes. **Review**
demonstra um marcador personalizado.

## Button Group

Na aba **Button Group**, troque o período com o mouse ou use Tab para
focalizar o grupo. Use as setas e Home/End para navegar. O segmento
**Monthly** está desabilitado e o rótulo acompanha a seleção pelo
evento `OnChange`. Use o seletor de tema do demo para conferir as cores.


A aba **TModernSwitch** inclui legendas à esquerda, direita, acima e abaixo, com
`ShowCaption=True` e `AutoSize=True`. Clique na legenda ou na trilha para alternar.

## Composite Controls

A página reúne os oito controles novos em um formulário projetado no
Lazarus. Abra **Color palette** para escolher uma amostra ou adicionar
uma cor e clique na amostra isolada para usar o diálogo de cores. Alterne
**Three-state toggle** para ver as três imagens. Digite um valor em
**Level**, mova os dois puxadores em **Range** ou use as setas com foco
no slider. Os campos abaixo abrem seletores de arquivo e pasta. O último
campo abre uma janela com calendário e roda de hora lado a lado.
Use **Apply** para confirmar a data e a hora ou **Cancel** para manter
o valor anterior. Clique em **Slider, paths, date and time** para recolher ou
expandir os campos. Espaço e Enter também acionam o cabeçalho com foco.
