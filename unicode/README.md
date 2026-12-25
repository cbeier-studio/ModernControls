# Grafemas Unicode do TModernEdit

`ModernEditUnicode.pas` implementa fronteiras de grafemas estendidos padrão do Unicode **17.0.0**, UAX #29 revisão 47 (GB3–GB13 e GB999). A versão é fixada para reprodução; não significa acompanhar automaticamente a versão Unicode mais recente. Não faz normalização, segmentação de palavras, shaping, BiDi nem composição IME.

- [Especificação da versão implementada](https://www.unicode.org/reports/tr29/tr29-47.html).
- [GraphemeBreakProperty.txt](https://www.unicode.org/Public/17.0.0/ucd/auxiliary/GraphemeBreakProperty.txt).
- [DerivedCoreProperties.txt](https://www.unicode.org/Public/17.0.0/ucd/DerivedCoreProperties.txt), propriedade InCB.
- [emoji-data.txt](https://www.unicode.org/Public/17.0.0/ucd/emoji/emoji-data.txt), Extended_Pictographic.
- [GraphemeBreakTest.txt](https://www.unicode.org/Public/17.0.0/ucd/auxiliary/GraphemeBreakTest.txt), cópia em [tests](../tests/unicode/GraphemeBreakTest-17.0.0.txt).

As tabelas derivadas e o teste Unicode são distribuídos sob a [Unicode License V3](LICENSE.txt). Essa licença dos dados não define a licença do restante do projeto. Os hashes SHA-256 dos três arquivos de entrada estão no cabeçalho de [grapheme_tables.inc](grapheme_tables.inc).

## Regeneração

Baixe os três arquivos de propriedades da versão acima para a mesma pasta. Execute a partir da raiz do projeto (Python 3, só biblioteca padrão):

```text
python3 tools/generate_grapheme_tables.py --data-dir /caminho/dados-unicode-17
```

O gerador não usa rede. Mescla faixas adjacentes de mesma propriedade e trata sílabas Hangul aritmeticamente. Runtime/compilação não requerem Python nem download: basta manter a unidade Pascal e o include na árvore de fontes.

## Verificação

Compile `tests/modernedit_grapheme_test.lpr` com o caminho de unidades LazUtils e do projeto, e execute a partir da raiz. Um primeiro argumento opcional informa o arquivo de teste. O runner compara todos os offsets em pontos de código com os resultados oficiais: 766 casos na versão vendorizada, incluindo marcas combinantes, Hangul, pares regionais, ZWJ/pictogramas e conjunturas índicas. A suíte de modelo do editor verifica a integração por teclado, seleção, histórico, limite, máscara e hit-test com métricas simuladas.

Resultados deste incremento: conformidade dos 766 casos, modelo do editor e regressão da grade passaram em FPC 3.2.4/LCL 4.8, macOS aarch64. Demo Cocoa compilado com recursos e sem link. Isso não valida desenho ou entrada em janela; FPC 3.2.2 e Win32 não foram executados neste incremento.
