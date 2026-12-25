# Instruções para agentes de IA — ModernControls

Estas instruções se aplicam a todo o conteúdo desta pasta, incluindo o componente Lazarus/FPC e o projeto de demonstração.

## Antes de alterar código

1. Leia `README.md`, `ROADMAP.md` e `changelog.md` para conhecer a API existente, as limitações reconhecidas e o trabalho recente.
2. Localize a implementação atual em `ModernControls.pas`, o registro de design-time em `ModernControlsReg.pas`, o pacote em `ModernControls.lpk` e o demo em `Demo/`.
3. Trate o código e o comportamento que o usuário confirmou como funcionando como referência. Não substitua arquivos inteiros por versões antigas nem reverta o formulário `.lfm` para criação dos controles em código.
4. Escolha um incremento pequeno do roadmap. Se o escopo precisar mudar, atualize o roadmap para registrar a decisão e o próximo passo.

Para alterações de aparência ou novos componentes, consulte o [catálogo de UI](../docs/ui-catalog.html) e o [guia de aplicação](../docs/ui-implementation.md). Os valores propostos orientam a implementação e os demos. Mudanças em defaults publicados devem preservar a compatibilidade de streaming.

## Regras de implementação

- Os componentes de ModernControls devem suportar HiDPI. Escale métricas lógicas pelo DPI do controle, use imagens na resolução adequada e considere a escala efetiva do canvas ao rasterizar. Mantenha pintura e hit-test alinhados e registre as escalas e widgetsets realmente verificados.

- Use inglês nos textos de interface, identificadores novos e comentários dos componentes e dos demos. Preserve APIs publicadas, dados Unicode de teste e localização provida pela aplicação ou pela LCL.

- Use Object Pascal compatível com FPC/Lazarus e mantenha `{$mode objfpc}{$H+}`. Prefira APIs LCL portáveis; não introduza dependência de Delphi, de um widgetset ou de biblioteca externa sem necessidade documentada.
- Preserve compatibilidade da API publicada sempre que possível. Propriedades publicadas, coleções e seus valores padrão precisam continuar seguras para streaming do Lazarus em design-time e runtime.
- Mantenha a divisão entre runtime (`ModernControls.pas`) e registro no IDE (`ModernControlsReg.pas`). Não coloque dependências de design-time na unidade runtime.
- As coleções de colunas, linhas e células devem notificar o controle. Agrupe alterações em lote com `BeginUpdate`/`EndUpdate`; garanta que o caminho de saída do lote restaure o estado mesmo em caso de exceção.
- Mudanças em propriedades devem acionar o trabalho apropriado: repintura para aparência, recálculo de layout/rolagem para métricas e notificação para mudanças de dados. Evite invalidar ou recalcular repetidamente durante uma operação em lote.
- Prefira alterações localizadas e nomes explícitos. Não adicione recursos que pertencem a fases posteriores (por exemplo, provider de dados, agrupamento ou exportação avançada) junto de um incremento básico sem atualizar o escopo e o roadmap.

## Demonstração e arquivos Lazarus

- Preserve o demo baseado em formulário projetado na IDE: `Demo/umain.lfm` e `Demo/umain.pp` fazem parte da entrega.
- Se alterar propriedades publicadas, verifique se o `.lfm` continua serializando valores válidos e se os eventos/métodos referenciados ainda existem.
- Acrescente ao demo um exemplo observável quando um recurso novo precisar de configuração ou interação para ser compreendido. Evite refazer o layout existente sem motivo.
- Não declare que o pacote, o demo ou um widgetset foi validado sem realmente executar a validação; registre exatamente o que foi verificado.

## Documentação obrigatória

Toda alteração funcional no código deve atualizar os documentos afetados no mesmo incremento:

- `README.md`: mantenha corretos o escopo implementado, a API pública, exemplos, limitações e comportamento que o usuário pode observar. Exemplos Pascal devem corresponder à API atual.
- `ROADMAP.md`: marque o estado real de cada item, atualize critérios de aceite e limitações, e indique o próximo incremento recomendado. Não marque uma fase completa só porque parte do código existe.
- `changelog.md`: registre mudanças funcionais destinadas ao usuário em `## [Unreleased]`, na categoria adequada do Keep a Changelog. Inclua correções e mudanças de API; não registre detalhes internos sem impacto observável.
- Atualize outros documentos de arquitetura, colunas ou editores caso existam ou sejam criados e se a alteração mudar os contratos que eles descrevem, em `../docs/`.
- Se for uma alteração estritamente documental, atualize o changelog quando ela mudar instruções, contratos ou planejamento relevante; correções tipográficas pequenas podem ser omitidas.

Antes de concluir, confira links e exemplos nos documentos, confirme que o changelog descreve o que realmente mudou e não prometa validações que não foram executadas.
