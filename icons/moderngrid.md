# Ícone de paleta TModernGrid

Criado com image_gen integrado, com fundo transparente e linguagem visual azul-marinho/teal compatível com o ícone do TModernEdit. O [prompt utilizado](moderngrid-prompt.txt) e o original `tmoderngrid-source.png` acompanham a entrega. Os PNGs finais são `tmoderngrid.png` (24 px), `tmoderngrid_150.png` (36 px) e `tmoderngrid_200.png` (48 px), exportados mecanicamente com sips, preservando alpha.

`moderngrid_palette.res` contém TMODERNGRID, TMODERNGRID_150 e TMODERNGRID_200 como RCDATA. A unidade ModernGridReg.pas inclui `{$R icons/moderngrid_palette.res}`; a unidade runtime e os arquivos .lpk/.lpi/.lpr não foram alterados por esta entrega.

Recompile o pacote ModernGrids e reconstrua/reinstale a IDE pelo seu fluxo manual para atualizar a paleta. Mantenha a pasta icons ao lado da unidade de registro ao copiar os fontes; a .res já está pronta, sem exigir image_gen ou sips para compilar. Não inclua a mesma .res em outra unidade.

Para reconstruir o recurso após alterar os PNGs, na pasta icons:

```sh
fpcres -of res -o moderngrid_palette.res moderngrid_palette.rc
```

Verificado em FPC 3.2.4/LCL 4.8, macOS aarch64: alpha dos três arquivos, carregamento dos recursos e decodificação das dimensões 24/36/48 px em teste nogui. A imagem de 48 px foi inspecionada visualmente. Instalação/rebuild da IDE e seleção efetiva das variantes DPI na paleta não foram executados.
