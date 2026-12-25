# Ícone de paleta TModernEdit

O ícone foi criado com o gerador de imagens integrado (image_gen), sem CLI/API key. A imagem escolhida está em `tmodernedit-source.png`; `tmodernedit.png`, `tmodernedit_150.png` e `tmodernedit_200.png` são exportações mecânicas PNG com alpha, em 24, 36 e 48 pixels. A geração e edição visual foram feitas pelo image_gen; o redimensionamento para empacotamento usou sips. O prompt final está em [prompt.txt](prompt.txt).

O recurso [modernedit_palette.res](modernedit_palette.res) contém os nomes TMODERNEDIT, TMODERNEDIT_150 e TMODERNEDIT_200, tipo RCDATA, usando o nome da classe. Está incluído por `{$R icons/modernedit_palette.res}` somente em `moderncontrolsreg.pp`. Não há dependência de recursos de IDE na unidade runtime ModernEdit.pas e nenhum pacote foi criado ou reconfigurado.

Para aparecer na paleta, recompile o pacote moderncontrols e reconstrua/reinstale a IDE conforme seu fluxo manual. Se copiar os fontes, mantenha a pasta icons ao lado da unidade de registro. Não inclua a mesma .res em mais de uma unidade do pacote. O arquivo .res já está pronto para uso; não precisa do gerador de imagens ou do sips para compilar o componente.

Para regenerar apenas o recurso após substituir os PNGs, execute na pasta icons:

```sh
fpcres -of res -o modernedit_palette.res modernedit_palette.rc
```

Testado: dimensões/alpha dos arquivos exportados, leitura dos recursos pelo FPC e decodificação dos três PNGs com a LCL em teste nogui. Instalação/rebuild da IDE e visualização do ícone na paleta não foram executadas nesta etapa. As variantes de DPI seguem a convenção de nomes da paleta Lazarus; seleção efetiva por escala depende da IDE.

## TModernGrid

O ícone da grade também está disponível em PNG 24/36/48 px e .res, incluído em ModernGridReg.pas. Veja [arquivos, validação e instalação](moderngrid.md) e [prompt de geração](moderngrid-prompt.txt).

## TModernCalendar

O ícone de calendário usa PNGs transparentes de 24, 36 e 48 px. O recurso `moderncalendar_palette.res` é incluído em `moderncontrolsreg.pp`. Para regenerá-lo após alterar os PNGs, execute na pasta `icons`:

```sh
fpcres -of res -o moderncalendar_palette.res moderncalendar_palette.rc
```

## TModernButton

O ícone de paleta mostra um botão azul com uma marca de confirmação. O original gerado está em `tmodernbutton-source.png`. As variantes PNG com transparência têm 24, 36 e 48 px. A unidade `moderncontrolsreg.pp` inclui o recurso e registra o componente na paleta ModernControls. Para atualizar o ícone, recompile o pacote e reconstrua a IDE.

Para regenerar o recurso na pasta `icons`:

```sh
fpcres -of res -o modernbutton_palette.res modernbutton_palette.rc
```

## TModernCommandButton

O ícone mostra um título, uma descrição e um chevron sobre um botão.
O original gerado está em `tmoderncommandbutton-source.png`. Os PNGs
transparentes de 24, 36 e 48 px estão empacotados como RCDATA em
`moderncommandbutton_palette.res`, incluído em `moderncontrolsreg.pp`.

```sh
fpcres -of res -o moderncommandbutton_palette.res moderncommandbutton_palette.rc
```

## TModernEditButton

O ícone mostra um campo com cursor e um botão azul com reticências. Os PNGs transparentes de 24, 36 e 48 px são empacotados como RCDATA em `moderneditbutton_palette.res`, incluído em `moderncontrolsreg.pp`.

Para regenerar o recurso na pasta `icons`:

```sh
fpcres -of res -o moderneditbutton_palette.res moderneditbutton_palette.rc
```

## TModernSearchBox

A lupa azul usa PNGs transparentes de 24, 36 e 48 px. A unidade `moderncontrolsreg.pp` inclui o recurso da paleta, que pode ser regenerado na pasta `icons`.

```sh
fpcres -of res -o modernsearchbox_palette.res modernsearchbox_palette.rc
```

## TModernComboBox

O ícone mostra uma caixa de seleção aberta, com seta azul e uma linha destacada. Os PNGs transparentes de 24, 36 e 48 px são empacotados como RCDATA em `moderncombobox_palette.res`, incluído em `moderncontrolsreg.pp`. Recompile o pacote moderncontrols e reconstrua a IDE para atualizar a paleta.

Para regenerar o recurso na pasta `icons`:

```sh
fpcres -of res -o moderncombobox_palette.res moderncombobox_palette.rc
```

## TModernComboBoxEx

O ícone mostra um combo aberto com imagens por linha e recuo no segundo
item. Os PNGs transparentes de 24, 36 e 48 px são empacotados como RCDATA
em `moderncomboboxex_palette.res`, incluído em `moderncontrolsreg.pp`.

Para regenerar o recurso na pasta `icons`:

```sh
fpcres -of res -o moderncomboboxex_palette.res moderncomboboxex_palette.rc
```

## TModernListBox

O ícone mostra três linhas de lista com a linha central selecionada. Os PNGs transparentes de 24, 36 e 48 px são incluídos como RCDATA em `modernlistbox_palette.res`, carregado por `moderncontrolsreg.pp`. Recompile o pacote moderncontrols e reconstrua a IDE para atualizar a paleta.

Para regenerar o recurso na pasta `icons`:

```sh
fpcres -of res -o modernlistbox_palette.res modernlistbox_palette.rc
```

## TModernMaskEdit

O ícone mostra um campo com caret azul e duas posições separadas por um traço. As variantes PNG transparentes de 24, 36 e 48 px são empacotadas em `modernmaskedit_palette.res`, incluído em `moderncontrolsreg.pp`. Recompile o pacote ModernControls e reconstrua a IDE para atualizar a paleta.

Para regenerar o recurso na pasta `icons`:

```sh
fpcres -of res -o modernmaskedit_palette.res modernmaskedit_palette.rc
```

## TModernNumberBox

O ícone de campo decimal está disponível em [24 px](tmodernnumberbox.png), [36 px](tmodernnumberbox_150.png) e [48 px](tmodernnumberbox_200.png). O recurso `modernnumberbox_palette.res` é gerado a partir de `modernnumberbox_palette.rc` com `fpcres -of res -o modernnumberbox_palette.res modernnumberbox_palette.rc` nesta pasta.

## TModernDateEdit

Ícone de campo com calendário em [24 px](tmoderndateedit.png), [36 px](tmoderndateedit_150.png) e [48 px](tmoderndateedit_200.png). O registro usa `moderndateedit_palette.res`, gerado nesta pasta com `fpcres -of res -o moderndateedit_palette.res moderndateedit_palette.rc`.


## TModernMemo

O ícone tem três linhas de texto e um caret azul. Os PNGs transparentes de [24 px](tmodernmemo.png), [36 px](tmodernmemo_150.png) e [48 px](tmodernmemo_200.png) são empacotados como RCDATA pelo comando abaixo, na pasta `icons`. O pacote inclui o recurso na unidade de registro.

```sh
fpcres -of res -o modernmemo_palette.res modernmemo_palette.rc
```

## TModernCheckBox

Marca branca sobre caixa azul de cantos arredondados em PNG transparente de
[24 px](tmoderncheckbox.png), [36 px](tmoderncheckbox_150.png) e
[48 px](tmoderncheckbox_200.png). O recurso `moderncheckbox_palette.res` é
incluído por `moderncontrolsreg.pp`. Para regenerá-lo, execute na pasta `icons`:

```sh
fpcres -of res -o moderncheckbox_palette.res moderncheckbox_palette.rc
```

## TModernRadioButton

O ícone mostra um botão de opção selecionado, com contorno e ponto azuis.
As variantes transparentes em [24 px](tmodernradiobutton.png),
[36 px](tmodernradiobutton_150.png) e [48 px](tmodernradiobutton_200.png)
são incluídas pelo recurso `modernradiobutton_palette.res` em
`moderncontrolsreg.pp`. Para regenerá-lo, execute na pasta `icons`:

```sh
fpcres -of res -o modernradiobutton_palette.res modernradiobutton_palette.rc
```


## TModernBadge

Ícone de cápsula com ponto e legenda em [24 px](tmodernbadge.png), [36 px](tmodernbadge_150.png) e [48 px](tmodernbadge_200.png). Na pasta de ícones, gere o recurso de registro com:

```sh
fpcres -of res -o modernbadge_palette.res modernbadge_palette.rc
```

## TModernTimeEdit

O ícone combina um campo de entrada e um relógio em fundo transparente. O recurso `moderntimeedit_palette.res` incorpora os PNGs `tmoderntimeedit.png`, `tmoderntimeedit_150.png` e `tmoderntimeedit_200.png` em 24, 36 e 48 px. O registro na unidade `ModernControlsReg` carrega o recurso para a paleta **ModernControls**.

## TModernColorGrid

Quatro amostras em grade, com contorno de seleção na amostra verde-petróleo.
Variantes PNG transparentes de [24 px](tmoderncolorgrid.png),
[36 px](tmoderncolorgrid_150.png) e [48 px](tmoderncolorgrid_200.png).
O registro da paleta usa [moderncolorgrid_palette.res](moderncolorgrid_palette.res).
Para regenerar o recurso, execute na pasta `icons`:

```sh
fpcres -of res -o moderncolorgrid_palette.res moderncolorgrid_palette.rc
```

## TModernColorBox

O ícone mostra quatro amostras de cor e um chevron. As versões PNG transparentes de 24, 36 e 48 px estão no recurso `moderncolorbox_palette.res`, incluído em `moderncontrolsreg.pp`. Para regenerar o recurso na pasta `icons`, execute:

```sh
fpcres -of res -o moderncolorbox_palette.res moderncolorbox_palette.rc
```


## TModernSwitch

O ícone representa a chave ligada com trilha verde-petróleo e botão circular branco.
Os [PNGs de 24 px](tmodernswitch.png), [36 px](tmodernswitch_150.png) e
[48 px](tmodernswitch_200.png) têm fundo transparente. O
[RC](modernswitch_palette.rc) descreve os três recursos RCDATA do
[RES](modernswitch_palette.res), incluído por `moderncontrolsreg.pp`.


## TModernTabs

O glifo com duas abas e uma área de conteúdo foi desenhado para a paleta usando as cores do catálogo. O recurso [moderntabs_palette.res](moderntabs_palette.res) incorpora [24 px](tmoderntabs.png), [36 px](tmoderntabs_150.png) e [48 px](tmoderntabs_200.png) em PNG transparente e é carregado por `moderncontrolsreg.pp`. Para regerar o recurso na pasta `icons`, use:

```sh
fpcres -of res -o moderntabs_palette.res moderntabs_palette.rc
```

## TModernHyperlink

Ícone de corrente azul com fundo transparente em [24 px](tmodernhyperlink.png), [36 px](tmodernhyperlink_150.png) e [48 px](tmodernhyperlink_200.png). O registro de ModernControls inclui [modernhyperlink_palette.res](modernhyperlink_palette.res). Para regenerar o recurso na pasta `icons`, execute:

```sh
fpcres -of res -o modernhyperlink_palette.res modernhyperlink_palette.rc
```

## TModernThemeManager

O ícone representa os temas claro e escuro com um sol e uma lua. O recurso [modernthememanager_palette.res](modernthememanager_palette.res) incorpora as variantes transparentes de [24 px](tmodernthememanager.png), [36 px](tmodernthememanager_150.png) e [48 px](tmodernthememanager_200.png). O registro em `moderncontrolsreg.pp` carrega o recurso na paleta ModernControls. Para regenerar o recurso, execute na pasta `icons`:

```sh
fpcres -of res -o modernthememanager_palette.res modernthememanager_palette.rc
```

## TModernProgressBar

O ícone desenhado para a paleta ModernControls mostra uma trilha arredondada
parcialmente preenchida. Os PNGs transparentes têm 24, 36 e 48 px. O recurso
[modernprogressbar_palette.res](modernprogressbar_palette.res) é incluído em
`moderncontrolsreg.pp`. Para atualizar a paleta, recompile o pacote e reconstrua o IDE.
Para regenerar o recurso a partir dos PNGs, execute na pasta `icons`:

```sh
fpcres -of res -o modernprogressbar_palette.res modernprogressbar_palette.rc
```

## TModernSlider

Trilha com dois puxadores em [24 px](tmodernslider.png),
[36 px](tmodernslider_150.png) e [48 px](tmodernslider_200.png).
O registro inclui `modernslider_palette.res`, gerado nesta pasta com
`fpcres -of res -o modernslider_palette.res modernslider_palette.rc`.

## Painel e card

O ícone do painel mostra um contêiner com três áreas para controles filhos.
O do card mostra prévia, linhas de texto e uma ação no rodapé.

| Componente | 100% | 150% | 200% | Recurso Lazarus |
| --- | --- | --- | --- | --- |
| `TModernPanel` | [24 px](tmodernpanel.png) | [36 px](tmodernpanel_150.png) | [48 px](tmodernpanel_200.png) | [RC](modernpanel_palette.rc) · [RES](modernpanel_palette.res) |
| `TModernCard` | [24 px](tmoderncard.png) | [36 px](tmoderncard_150.png) | [48 px](tmoderncard_200.png) | [RC](moderncard_palette.rc) · [RES](moderncard_palette.res) |

## Chips

| Componente | PNGs da paleta | Recurso |
| --- | --- | --- |
| TModernChip | [24 px](tmodernchip.png), [36 px](tmodernchip_150.png), [48 px](tmodernchip_200.png) | [modernchip_palette.res](modernchip_palette.res) |
| TModernChipsEdit | [24 px](tmodernchipsedit.png), [36 px](tmodernchipsedit_150.png), [48 px](tmodernchipsedit_200.png) | [modernchipsedit_palette.res](modernchipsedit_palette.res) |
| TModernChipsPanel | [24 px](tmodernchipspanel.png), [36 px](tmodernchipspanel_150.png), [48 px](tmodernchipspanel_200.png) | [modernchipspanel_palette.res](modernchipspanel_palette.res) |

A unidade de registro inclui os três recursos. Na pasta `icons`, use
`fpcres -of res -o <nome>_palette.res <nome>_palette.rc` para regenerar cada um.

## TModernAvatar

Silhueta sobre fundo azul com indicador verde em PNG transparente de
[24 px](tmodernavatar.png), [36 px](tmodernavatar_150.png) e
[48 px](tmodernavatar_200.png). O registro inclui
[modernavatar_palette.res](modernavatar_palette.res). Para regenerar o recurso
na pasta `icons`, execute:

```sh
fpcres -of res -o modernavatar_palette.res modernavatar_palette.rc
```

## TModernProgressRing

Anel azul parcialmente preenchido sobre fundo transparente em
[24 px](tmodernprogressring.png), [36 px](tmodernprogressring_150.png) e
[48 px](tmodernprogressring_200.png). O recurso
[modernprogressring_palette.res](modernprogressring_palette.res) é incluído
por `moderncontrolsreg.pp`. Para regenerá-lo a partir dos PNGs, execute na
pasta `icons`:

```sh
fpcres -of res -o modernprogressring_palette.res modernprogressring_palette.rc
```

## TModernStatBox

Gráfico de barras em PNG com cantos transparentes a
[24 px](tmodernstatbox.png), [36 px](tmodernstatbox_150.png) e
[48 px](tmodernstatbox_200.png). O registro inclui
[modernstatbox_palette.res](modernstatbox_palette.res). Para regenerar o recurso
na pasta `icons`, execute:

```sh
fpcres -of res -o modernstatbox_palette.res modernstatbox_palette.rc
```

## TModernBreadcrumb

Ícone de trilha com ponto de origem, dois chevrons e destino destacado.
Variantes de [24 px](tmodernbreadcrumb.png), [36 px](tmodernbreadcrumb_150.png)
e [48 px](tmodernbreadcrumb_200.png). Regenere o recurso no diretório `icons`
quando alterar os PNGs.

```sh
fpcres -of res -o modernbreadcrumb_palette.res modernbreadcrumb_palette.rc
```

## TModernLabel

Ícone com a letra A azul e linhas de texto. As variantes transparentes de
[24 px](tmodernlabel.png), [36 px](tmodernlabel_150.png) e
[48 px](tmodernlabel_200.png) são incorporadas por
[modernlabel_palette.rc](modernlabel_palette.rc) e carregadas pela unidade de
registro do ModernControls. Para regenerar o recurso no diretório `icons`:

```sh
fpcres -of res -o modernlabel_palette.res modernlabel_palette.rc
```

## TModernTDINotebook

Duas janelas sobrepostas destacam a página ativa. O ícone tem fundo
transparente em [24 px](tmoderntdinotebook.png),
[36 px](tmoderntdinotebook_150.png) e [48 px](tmoderntdinotebook_200.png).
O registro do ModernControls incorpora as três variantes da paleta.
Para regenerar o recurso, execute na pasta `icons`.

```sh
fpcres -of res -o moderntdinotebook_palette.res moderntdinotebook_palette.rc
```

## TModernStatusBar

O ícone mostra uma janela com dois painéis no rodapé azul. As variantes
transparentes de [24 px](tmodernstatusbar.png), [36 px](tmodernstatusbar_150.png)
e [48 px](tmodernstatusbar_200.png) são empacotadas em
`modernstatusbar_palette.res` e carregadas pela unidade de registro.
Recompile o pacote e reconstrua a IDE para atualizar a paleta.

```sh
fpcres -of res -o modernstatusbar_palette.res modernstatusbar_palette.rc
```

## TModernDivider

O ícone tem uma linha azul entre duas faixas neutras. Os PNGs transparentes
de 24, 36 e 48 px são incorporados por
[moderndivider_palette.rc](moderndivider_palette.rc) e registrados na paleta
ModernControls.

## TModernNavDrawer

O ícone representa uma gaveta lateral azul com um destino selecionado.
Os PNGs transparentes de 24, 36 e 48 px são incluídos como RCDATA em
`modernnavdrawer_palette.res`, carregado por `moderncontrolsreg.pp`.
Recompile o pacote moderncontrols e reconstrua a IDE para atualizar a paleta.

Para regenerar o recurso na pasta `icons`:

```sh
fpcres -of res -o modernnavdrawer_palette.res modernnavdrawer_palette.rc
```

## TModernTimeline

Três marcos conectados com linhas de texto, em PNG transparente a 24, 36 e
48 px. [moderntimeline_palette.rc](moderntimeline_palette.rc) reúne os
recursos publicados por `moderncontrolsreg.pp`. Para recompilar o recurso,
execute na pasta `icons`:

```sh
fpcres -of res -o moderntimeline_palette.res moderntimeline_palette.rc
```

## TModernStepper

Três círculos conectados, com preenchimento, contorno destacado e contorno
neutro. PNGs de [24 px](tmodernstepper.png), [36 px](tmodernstepper_150.png)
e [48 px](tmodernstepper_200.png). Para reconstruir o recurso nesta pasta:

```sh
fpcres -of res -o modernstepper_palette.res modernstepper_palette.rc
```

## TModernButtonGroup

O ícone mostra uma faixa de três segmentos com o central destacado. Os PNGs
transparentes de 24, 36 e 48 px são compilados no recurso de paleta incluído
por `moderncontrolsreg.pp`. Para regenerar o recurso na pasta `icons`:

```sh
fpcres -of res -o modernbuttongroup_palette.res modernbuttongroup_palette.rc
```

## TModernSplitButton

O ícone representa a ação principal em azul e o segmento de menu com
chevron. Os PNGs transparentes de [24 px](tmodernsplitbutton.png),
[36 px](tmodernsplitbutton_150.png) e [48 px](tmodernsplitbutton_200.png)
são incorporados à paleta pelo recurso `modernsplitbutton_palette.res`.
Para regenerar o recurso na pasta `icons`, execute:

```sh
fpcres -of res -o modernsplitbutton_palette.res modernsplitbutton_palette.rc
```


## TModernPopupMenu

O ícone mostra uma faixa de comandos sobre as linhas de um menu. Os PNGs em
24, 36 e 48 px têm transparência e são registrados em `moderncontrolsreg.pp`.
Para regenerar o recurso a partir dos PNGs, execute na pasta `icons`:

```sh
fpcres -of res -o modernpopupmenu_palette.res modernpopupmenu_palette.rc
```

## TModernScrollBox

O ícone representa uma área de conteúdo com barras azuis à direita e na parte inferior. Os PNGs
transparentes de 24, 36 e 48 px são incluídos como RCDATA em
`modernscrollbox_palette.res`, carregado por `moderncontrolsreg.pp`.

Para regenerar o recurso na pasta `icons`:

```sh
fpcres -of res -o modernscrollbox_palette.res modernscrollbox_palette.rc
```

## TModernScrollBar

O glifo mostra uma trilha vertical, duas setas e um puxador azul. A unidade
de registro inclui o recurso [modernscrollbar_palette.res](modernscrollbar_palette.res)
com PNGs transparentes de [24 px](tmodernscrollbar.png),
[36 px](tmodernscrollbar_150.png) e [48 px](tmodernscrollbar_200.png).
Para regenerar o recurso após alterar os PNGs, execute na pasta `icons`:

```sh
fpcres -of res -o modernscrollbar_palette.res modernscrollbar_palette.rc
```

## TModernSegmentedGauge

O ícone mostra uma barra arredondada dividida em segmentos coloridos com três
marcadores de legenda abaixo. A unidade de registro inclui o recurso
[modernsegmentedgauge_palette.res](modernsegmentedgauge_palette.res) com PNGs
transparentes de [24 px](tmodernsegmentedgauge.png),
[36 px](tmodernsegmentedgauge_150.png) e [48 px](tmodernsegmentedgauge_200.png).
Para regenerar o recurso após alterar os PNGs, execute na pasta `icons`:

```sh
fpcres -of res -o modernsegmentedgauge_palette.res modernsegmentedgauge_palette.rc
```

## TModernAlert

O ícone mostra uma barra de alerta arredondada em azul suave com contorno escuro,
círculo informativo à esquerda e duas linhas de texto à direita. A unidade de
registro inclui o recurso [modernalert_palette.res](modernalert_palette.res) com
PNGs transparentes de [24 px](tmodernalert.png), [36 px](tmodernalert_150.png) e
[48 px](tmodernalert_200.png). Para regenerar o recurso após alterar os PNGs,
execute na pasta `icons`:

```sh
fpcres -of res -o modernalert_palette.res modernalert_palette.rc
```

## TModernRating

O ícone mostra duas estrelas lado a lado, a esquerda preenchida em âmbar e a direita preenchida pela metade em âmbar e prata suave, representando a avaliação com suporte a meio ponto. A unidade de registro inclui o recurso [modernrating_palette.res](modernrating_palette.res) com PNGs transparentes de [24 px](tmodernrating.png), [36 px](tmodernrating_150.png) e [48 px](tmodernrating_200.png). Para regenerar o recurso após alterar os PNGs, execute na pasta `icons`:

```sh
fpcres -of res -o modernrating_palette.res modernrating_palette.rc
```

## TModernCheckList

O ícone mostra uma moldura de lista com três linhas, sendo a primeira e a terceira com caixas azuis marcadas com visto branco e a central desmarcada. A unidade de registro inclui o recurso [modernchecklist_palette.res](modernchecklist_palette.res) com PNGs transparentes de [24 px](tmodernchecklist.png), [36 px](tmodernchecklist_150.png) e [48 px](tmodernchecklist_200.png). Para regenerar o recurso após alterar os PNGs, execute na pasta `icons`:

```sh
fpcres -of res -o modernchecklist_palette.res modernchecklist_palette.rc
```

## TModernButtonPanel

A divisória separa o conteúdo da faixa de ações. O botão à esquerda
representa Help, e o botão azul do grupo à direita representa a ação
padrão. O recurso [modernbuttonpanel_palette.res](modernbuttonpanel_palette.res)
inclui PNGs transparentes de [24 px](tmodernbuttonpanel.png),
[36 px](tmodernbuttonpanel_150.png) e [48 px](tmodernbuttonpanel_200.png).
Para recompilar o recurso, execute na pasta `icons`:

```sh
fpcres -of res -o modernbuttonpanel_palette.res modernbuttonpanel_palette.rc
```

## TModernBitButton

O ícone mostra um botão arredondado azul com contorno externo de foco, visto branco à esquerda e barra de legenda à direita. A unidade de registro inclui o recurso [modernbitbutton_palette.res](modernbitbutton_palette.res) com PNGs transparentes de [24 px](tmodernbitbutton.png), [36 px](tmodernbitbutton_150.png) e [48 px](tmodernbitbutton_200.png). Para regenerar o recurso após alterar os PNGs, execute na pasta `icons`:

```sh
fpcres -of res -o modernbitbutton_palette.res modernbitbutton_palette.rc
```

## TModernParchmentEdit e TModernParchmentToolbar

O editor usa um símbolo de texto sobre linhas e a toolbar, um símbolo de
formatação e alinhamento. Os PNGs transparentes em 24, 36 e 48 px são
registrados como RCDATA na unidade de design-time `moderncontrolsreg.pp`.
Para regenerar os recursos após atualizar os PNGs, execute na pasta `icons`.

```sh
fpcres -of res -o modernparchmentedit_palette.res modernparchmentedit_palette.rc
fpcres -of res -o modernparchmenttoolbar_palette.res modernparchmenttoolbar_palette.rc
```

## TModernDBEdit

O ícone sobrepõe um símbolo de banco de dados à moldura do editor.
As variantes PNG com transparência têm 24, 36 e 48 px. O recurso
`moderndbedit_palette.res` é incluído em `moderncontrolsreg.pp` e usa
os nomes `TMODERNDBEDIT`, `TMODERNDBEDIT_150` e `TMODERNDBEDIT_200`.

Para montar o recurso após alterar os PNGs, execute na pasta `icons`.

```sh
fpcres -of res -o moderndbedit_palette.res moderndbedit_palette.rc
```

## Controles data-aware

Os dezoito ícones adicionais usam o glifo do respectivo controle base e um
símbolo de banco de dados. O lookup usa o símbolo azul à esquerda. Cada
classe tem PNGs transparentes de 24, 36 e 48 px, um manifesto
`moderndb*_palette.rc` e um recurso com o nome da classe em
`moderncontrolsreg.pp`.

Para regenerar, execute na pasta `icons`.

```sh
for name in editbutton numberbox dateedit timeedit memo combobox text checkbox lookupcombobox \
  datetimeedit listbox rating calendar switch chipsedit chipspanel slideredit radiogroup; do
  fpcres -of res -o "moderndb${name}_palette.res" "moderndb${name}_palette.rc"
done
```

## Controles compostos

Os recursos de paleta incluem um PNG de 24, 36 e 48 px para cada classe.
Gere cada `.res` com `fpcres -of res -o <arquivo>.res <arquivo>.rc` nesta pasta.

| Classe | 24 px | 36 px | 48 px |
| --- | --- | --- | --- |
| TModernColorButton | [PNG](tmoderncolorbutton.png) | [PNG](tmoderncolorbutton_150.png) | [PNG](tmoderncolorbutton_200.png) |
| TModernSliderEdit | [PNG](tmodernslideredit.png) | [PNG](tmodernslideredit_150.png) | [PNG](tmodernslideredit_200.png) |
| TModernToggleButton | [PNG](tmoderntogglebutton.png) | [PNG](tmoderntogglebutton_150.png) | [PNG](tmoderntogglebutton_200.png) |
| TModernFileNameEdit | [PNG](tmodernfilenameedit.png) | [PNG](tmodernfilenameedit_150.png) | [PNG](tmodernfilenameedit_200.png) |
| TModernDirectoryEdit | [PNG](tmoderndirectoryedit.png) | [PNG](tmoderndirectoryedit_150.png) | [PNG](tmoderndirectoryedit_200.png) |
| TModernGroupBox | [PNG](tmoderngroupbox.png) | [PNG](tmoderngroupbox_150.png) | [PNG](tmoderngroupbox_200.png) |
| TModernDateTimeEdit | [PNG](tmoderndatetimeedit.png) | [PNG](tmoderndatetimeedit_150.png) | [PNG](tmoderndatetimeedit_200.png) |
| TModernExpandPanel | [PNG](tmodernexpandpanel.png) | [PNG](tmodernexpandpanel_150.png) | [PNG](tmodernexpandpanel_200.png) |

## TModernSplitter

O ícone mostra dois painéis e um puxador azul no centro. Os PNGs transparentes
de [24 px](tmodernsplitter.png), [36 px](tmodernsplitter_150.png) e
[48 px](tmodernsplitter_200.png) são incorporados ao registro de design-time.
Para regenerar o recurso, execute na pasta `icons`:

```sh
fpcres -of res -o modernsplitter_palette.res modernsplitter_palette.rc
```

Reconstrua a IDE com o pacote atualizado para carregar o novo ícone na paleta.

## TModernPageControl

Ícone de painel com abas em [24 px](tmodernpagecontrol.png),
[36 px](tmodernpagecontrol_150.png) e [48 px](tmodernpagecontrol_200.png).
Gere o recurso da paleta nesta pasta.

```sh
fpcres -of res -o modernpagecontrol_palette.res modernpagecontrol_palette.rc
```

## TModernRadioGroup

O ícone mostra duas opções, uma selecionada, dentro de uma moldura com
cabeçalho. Os PNGs RGBA de 24, 36 e 48 px estão em
`modernradiogroup_palette.res`, incluído em `moderncontrolsreg.pp` para a
paleta **ModernControls Choices**. Para reempacotar os PNGs na pasta
`icons`, execute:

```sh
fpcres -of res -o modernradiogroup_palette.res modernradiogroup_palette.rc
```

## TModernCheckGroup

O ícone mostra duas caixas marcadas dentro de uma moldura com cabeçalho.
Os PNGs RGBA de 24, 36 e 48 px estão em `moderncheckgroup_palette.res`,
incluído em `moderncontrolsreg.pp` para a paleta **ModernControls Choices**.
Para reempacotar os PNGs na pasta `icons`, execute:

```sh
fpcres -of res -o moderncheckgroup_palette.res moderncheckgroup_palette.rc
```

## TModernToast

Ícone gerado com imagegen, exportado com alpha em 24, 36 e 48 px. Para recriar o recurso de design-time em `icons`, execute `fpcres -of res -o moderntoast_palette.res moderntoast_palette.rc`. Recompile o pacote e reconstrua a IDE para atualizar **ModernControls Misc**.
