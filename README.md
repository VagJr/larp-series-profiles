# LARP Series Profiles

Perfis de vídeo para Windows x64 e LARP v1.1.6. Cada CMD usa o mesmo executável do LARP em modo Series S. O pacote distribui os scripts e a documentação. Cada pessoa usa os próprios arquivos do jogo e instala as dependências oficiais do LARP.

## Como instalar

1. Baixe o ZIP, extraia e **copie o conteúdo da pasta extraída para a pasta do jogo**. Os CMDs devem ficar ao lado do executável do jogo. Se você já usa uma pasta separada para o LARP, copie o conteúdo para lá.
2. Abra um CMD. Em uma RTX, comece com `series-s-desempenho-estavel-v116.cmd`. Em uma Radeon, comece com `series-s-fsr-equilibrado-fg.cmd`. Na primeira abertura, se faltar o LARP, escolhe-se **Nvidia** ou **AMD** e o instalador baixa o ZIP FULL da v1.1.6, verifica o SHA-256 e instala o runtime. Se o jogo estiver em outra pasta, o instalador pede o caminho. O CMD `configurar-larp.cmd` abre esse mesmo passo separadamente. [LARP v1.1.6 NVIDIA](https://github.com/gamingwithhomie/larp/releases/tag/v1.1.6) · [LARP v1.1.6 AMD, experimental](https://github.com/gamingwithhomie/larp/releases/tag/v1.1.6-amd)
3. **Só em NVIDIA**, rode `nvidia-shader-heap-auto.cmd` uma vez e confirme o aviso do Windows. Se você já abriu o jogo, feche-o antes. Depois, feche o jogo a cada troca de perfil e abra o CMD que quiser testar.

Se a opção automática de download falhar, baixe o ZIP **FULL** na página da versão e use:

```powershell
.\configurar-larp.cmd -Vendor Nvidia -Archive "C:\Downloads\larp-v1.1.6-windows-nvidia-FULL.zip" -GameDir "D:\Minha pasta de jogo"
```

### CMDs de estabilidade para NVIDIA

| CMD | Valor do heap |
| --- | --- |
| [`nvidia-shader-heap-auto.cmd`](nvidia-shader-heap-auto.cmd) | Lê a VRAM com `nvidia-smi`. Em uma placa de 8 GB escolhe 1024 MiB. Em uma de 12 GB ou mais escolhe 2048 MiB. Em um PC com várias placas NVIDIA, considera a menor. |
| [`nvidia-shader-heap-1024.cmd`](nvidia-shader-heap-1024.cmd) | Aplica 1024 MiB. É a indicação do LARP para 8 GB. |
| [`nvidia-shader-heap-2048.cmd`](nvidia-shader-heap-2048.cmd) | Aplica 2048 MiB. É o valor usado no teste em uma RTX 3060 de 12 GB. |

Os três CMDs aplicam e conferem a configuração `0x001ABC0F` para o `larp.exe` e o executável do jogo. O automático usa o comando do próprio LARP para gravar no driver. Use `-Check` para ler os valores atuais e `-Plan` para ver o comando antes de aplicar. Este é um ajuste do driver que vale para todos os perfis. Pode ser preciso reaplicar se o perfil for redefinido. [Notas do LARP v1.1.6](https://github.com/gamingwithhomie/larp/releases/tag/v1.1.6)

O ZIP do [NVIDIA Profile Inspector](third-party/nvidia-profile-inspector/nvidiaProfileInspector.zip) está disponível para consulta e ajuste manual. É a versão oficial v3.0.2.3 do Orbmu2k, com SHA-256 `E2D12F0956377EFD0021BF5B1F63E5B05ECD6732A311274DB679DBE598AD4E61`. Os CMDs automáticos funcionam usando apenas o LARP e o driver NVIDIA. [Release original](https://github.com/Orbmu2k/nvidiaProfileInspector/releases/tag/v3.0.2.3) · [Licença MIT do utilitário](third-party/nvidia-profile-inspector/LICENSE)

## Perfis

| CMD | Reconstrução da imagem | Geração de quadros | Quando usar |
| --- | --- | --- | --- |
| [`series-s-desempenho-estavel-v116.cmd`](series-s-desempenho-estavel-v116.cmd) | DLSS Balanced | MVFG 2× | O perfil Estável aprovado na RTX 3060 |
| [`series-s-dlss-desempenho-mvfg.cmd`](series-s-dlss-desempenho-mvfg.cmd) | DLSS Performance | MVFG 2× | Prioriza desempenho com interpolação |
| [`series-s-dlss-desempenho-sem-fg.cmd`](series-s-dlss-desempenho-sem-fg.cmd) | DLSS Performance | Desligada | Desempenho com quadros renderizados |
| [`series-s-dlss-pouca-vram.cmd`](series-s-dlss-pouca-vram.cmd) | DLSS Performance | Desligada | Streaming de 2.200 MB e texturas um nível abaixo |
| [`series-s-dlss-qualidade-mvfg.cmd`](series-s-dlss-qualidade-mvfg.cmd) | DLSS Quality | MVFG 2× | Mais detalhe com interpolação do LARP |
| [`series-s-dlss-qualidade-sem-fg.cmd`](series-s-dlss-qualidade-sem-fg.cmd) | DLSS Quality | Desligada | Mais detalhe com quadros renderizados |
| [`series-s-dlss-equilibrado-fsr-fg.cmd`](series-s-dlss-equilibrado-fsr-fg.cmd) | DLSS Balanced | FSR 2× | Compara FSR FG com o MVFG do Estável |
| [`series-s-dlss-qualidade-fsr-fg.cmd`](series-s-dlss-qualidade-fsr-fg.cmd) | DLSS Quality | FSR 2× | Combina reconstrução detalhada e FSR FG |
| [`series-s-dlss-ultra-qualidade.cmd`](series-s-dlss-ultra-qualidade.cmd) | DLSS Ultra Quality | Desligada | Escala interna de 77% |
| [`series-s-dlss-dlaa.cmd`](series-s-dlss-dlaa.cmd) | DLAA | Desligada | Escala de 100%. Opção DLSS de maior custo |
| [`series-s-fsr-desempenho-fg.cmd`](series-s-fsr-desempenho-fg.cmd) | FSR Performance | FSR 2× | Opção FSR voltada a desempenho |
| [`series-s-fsr-equilibrado-fg.cmd`](series-s-fsr-equilibrado-fg.cmd) | FSR Balanced | FSR 2× | Ponto de partida para Radeon |
| [`series-s-fsr-qualidade-fg.cmd`](series-s-fsr-qualidade-fg.cmd) | FSR Quality | FSR 2× | Mais detalhe com FSR FG |
| [`series-s-fsr-qualidade-sem-fg.cmd`](series-s-fsr-qualidade-sem-fg.cmd) | FSR Quality | Desligada | Compara a saída FSR sem interpolação |
| [`series-s-render-original.cmd`](series-s-render-original.cmd) | Render do título | Desligada | Usa o redimensionamento original do Series S |
| [`series-s-referencia-v116.cmd`](series-s-referencia-v116.cmd) | DLSS Balanced | MVFG 2× | Compara o Estável com a espera de pipeline padrão |

**FSR 2×** é a geração de um quadro intermediário para cada quadro real. A reconstrução da imagem pode vir do DLSS ou do FSR, conforme o CMD. **MVFG** é o gerador do próprio LARP. **DLAA** reconstrói a imagem com escala interna de 100%. **Render Original** usa o redimensionamento do título, que no Series S pode renderizar abaixo da resolução de saída.

### DLSS com mais definição

| CMD | Escala interna por eixo | Nitidez NVIDIA Image Scaling | Perfil para comparação |
| --- | --- | --- | --- |
| [Desempenho](series-s-dlss-desempenho-definicao.cmd) | 50% | 0,30 | [DLSS Performance + MVFG](series-s-dlss-desempenho-mvfg.cmd) |
| [Equilibrado](series-s-dlss-equilibrado-definicao.cmd) | 58% | 0,25 | [Estável](series-s-desempenho-estavel-v116.cmd) |
| [Qualidade](series-s-dlss-qualidade-definicao.cmd) | 66,7% | 0,20 | [DLSS Quality + MVFG](series-s-dlss-qualidade-mvfg.cmd) |

Os três CMDs reforçam os contornos após a reconstrução do DLSS. Os perfis de comparação usam nitidez 0,15 e já executam o mesmo filtro. Cada par usa a mesma escala, texturas completas, preset K, Reflex, MVFG 2× e a mesma espera de pipeline. Qualidade renderiza mais pixels e pode custar mais FPS que Equilibrado. [Guia da NVIDIA sobre o filtro NIS](https://github.com/NVIDIA-RTX/Streamline/blob/main/docs/ProgrammingGuideNIS.md)

Comece pelo **Equilibrado**. Compare com o **Estável** no mesmo save, principalmente ao virar a câmera perto de cercas, vegetação e asfalto distante. Confira **Upscaler sharpening** em F10 e observe os FPS reais e a regularidade dos quadros em F9.

### Geração de quadros 3× e 4×

| Reconstrução e gerador | 3× | 4× |
| --- | --- | --- |
| DLSS Balanced + MVFG | [CMD](series-s-dlss-equilibrado-mvfg-3x.cmd) | [CMD](series-s-dlss-equilibrado-mvfg-4x.cmd) |
| DLSS Performance + MVFG | [CMD](series-s-dlss-desempenho-mvfg-3x.cmd) | [CMD](series-s-dlss-desempenho-mvfg-4x.cmd) |
| DLSS Quality + MVFG | [CMD](series-s-dlss-qualidade-mvfg-3x.cmd) | [CMD](series-s-dlss-qualidade-mvfg-4x.cmd) |
| FSR Balanced + MVFG | [CMD](series-s-fsr-equilibrado-mvfg-3x.cmd) | [CMD](series-s-fsr-equilibrado-mvfg-4x.cmd) |
| DLSS Balanced + DLSS Multi Frame Generation | [CMD](series-s-dlss-equilibrado-mfg-3x.cmd) | [CMD](series-s-dlss-equilibrado-mfg-4x.cmd) |

- **MVFG 3×/4×** usa o gerador do LARP. Ele aceita os dados de movimento do DLSS ou do FSR. Na RTX 3060, comece pelo **DLSS Balanced + MVFG 3×** para comparar com o Estável mudando só o multiplicador.
- **DLSS MFG 3×/4×** usa o gerador nativo da NVIDIA. A NVIDIA oferece esse recurso em GeForce RTX 50 Series e RTX PRO Blackwell compatíveis. O LARP consulta o driver e pode limitar o multiplicador ou manter a geração desativada. Verifique o modo efetivo em **F10** e no log. [NVIDIA DLSS](https://developer.nvidia.com/rtx/dlss) · [Detecção de suporte no LARP v1.1.6](https://github.com/gamingwithhomie/larp/blob/v1.1.6/crates/larp-gpu/src/dlssfg.rs)
- **FSR Frame Generation** no LARP v1.1.6 gera até um quadro intermediário por quadro real. A linha FSR Balanced + MVFG da tabela usa FSR para reconstrução e MVFG para geração. [Código do LARP v1.1.6](https://github.com/gamingwithhomie/larp/blob/v1.1.6/crates/larp-gpu/src/dlssfg.rs)

## Como comparar

- Aguarde a fila de pipelines na primeira entrada. Todos os CMDs reutilizam a pasta local `cache` e compartilham os saves em `data`. Se estiver migrando de outra instalação, mantenha as pastas do seu LARP juntas. O cache de texturas DirectStorage usa um limite de 1 GiB para novos dados. Mudanças no driver, na GPU ou na versão do LARP podem exigir recompilação.
- Carregue o mesmo save, ande pelo mesmo trecho e gire a câmera. Compare os FPS reais e as pausas ao mover a visão. Os quadros gerados aumentam a taxa exibida, sem acelerar a simulação. A AMD documenta que a interpolação pode apresentar mais artefatos quando a taxa real está baixa. [AMD GPUOpen](https://gpuopen.com/fidelityfx-super-resolution-3/)
- Use **F9** para o painel de desempenho e **F10** para as opções do LARP. Resolução de saída e configurações fora do perfil seguem as opções locais. Se um CMD de qualidade ficar pesado, compare com o equivalente sem geração ou com o de desempenho.

## Base validada

O **Estável** replica o perfil aprovado em um i5-13400F com RTX 3060 12 GB, no executável NVIDIA oficial. A escala DLSS é 0,58, com preset K, MVFG 2×, Reflex, nitidez 0,15 e texturas completas. Os perfis usam a espera de 8 ms para os pipelines elegíveis, exceto o CMD Referência. O LARP v1.1.6 preserva a espera de passes críticos conhecidos. Alguns desenhos podem demorar a aparecer no primeiro uso. Os demais perfis são combinações para testar. Os resultados variam com GPU, driver, cena e cache. [Notas do LARP v1.1.6](https://github.com/gamingwithhomie/larp/releases/tag/v1.1.6)

O `series-s-dlss-desempenho-mvfg.cmd` muda só a escala interna do Estável, de **58% para 50% de cada lado da imagem**. Os dois usam MVFG **2×**, o mesmo preset DLSS K, Reflex, nitidez, texturas e limite de espera dos pipelines.

## Se algo falhar

- Rode o CMD com `-Check` para conferir o runtime, as bibliotecas e o caminho do jogo. Para ver o que o perfil aplica, rode com `-Plan`.
- O log de cada perfil fica em `logs\larp-perfis`. Para comparar travadas ou artefatos, use primeiro o CMD equivalente sem geração de quadros. O CMD Referência isola a espera padrão de pipelines.
- Em notebooks, selecione a GPU dedicada para `bin\larp.exe` nas configurações gráficas do Windows. DLSS requer uma GeForce RTX. O LARP oficial requer suporte a DirectX 12, DXR e Shader Model 6.6. [Guia de configuração do LARP](https://github.com/gamingwithhomie/larp/blob/v1.1.6/docs/setup-and-quickstart.md)

Os scripts deste pacote são GPL-3.0-or-later. Créditos ao projeto e aos contribuidores do LARP pela camada de compatibilidade. [Código-fonte do LARP](https://github.com/gamingwithhomie/larp/tree/v1.1.6)
