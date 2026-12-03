# Roteiro do Pitch em Vídeo (3 a 5 minutos)

**Dica de gravação:** grave a tela do computador (OBS, Xbox Game Bar ou gravador do MATLAB/Zoom) com o MATLAB aberto
e narre por cima. Ensaie uma vez; o tempo total alvo é ~4 min.

| Tempo | Cena / o que mostrar | O que falar |
|---|---|---|
| 0:00–0:30 | Slide ou a figura `fig_geometria.png` | "Sou João Pedro Quirino. Nosso projeto usa um Algoritmo Genético para posicionar antenas em uma região quadrada de 200 km², com até 5 antenas de raio 10 km. Queremos cobrir o máximo de área com o mínimo de antenas." |
| 0:30–1:15 | Mostrar `ag_antenas.m` / `calcula_fitness.m` | "Cada indivíduo tem 15 genes: x, y e um bit de ativação para cada uma das 5 antenas. A área coberta é calculada numa grade 100×100, com a união dos círculos, então sobreposição não é contada duas vezes. O fitness é cobertura menos 0,1 vezes a fração de antenas usadas: cada antena extra custa 2 pontos percentuais de cobertura." |
| 1:15–1:50 | Mostrar as funções `torneio`, `cruzamento`, `mutacao` | "Usamos seleção por torneio com k=3, cruzamento por bloco ou aritmético, mutação gaussiana nas coordenadas e inversão de bit na ativação, elitismo de 2 indivíduos e um reparo que garante ao menos uma antena ativa." |
| 1:50–3:00 | **Rodar `main_antenas` ao vivo** | "Aqui o algoritmo rodando: as 10 execuções com sementes de 1 a 10. Na tela: a região, a antena, a área coberta, e a evolução do fitness e da área por geração. A população converge em poucas gerações." |
| 3:00–3:40 | Mostrar a tabela e a melhor solução no Command Window | "Todas as execuções chegaram a 1 antena, 100% de cobertura, fitness 0,98. Isso bate com a análise geométrica: a meia-diagonal do quadrado é exatamente 10 km, igual ao raio, então uma antena no centro cobre tudo." |
| 3:40–4:25 | Rodar/mostrar `experimentos_parametros` ou `fig_parametros.png` | "Variamos população, taxas de cruzamento e mutação, elitismo e gerações. O fitness final foi o mesmo, mas a velocidade de convergência muda: população pequena e mutação muito baixa ou muito alta atrasam a convergência." |
| 4:25–4:50 | Slide final com link do GitHub | "Código, relatório e resultados estão no GitHub. Obrigado!" |

## Checklist antes de gravar

- [ ] `main_antenas` roda sem erros no seu MATLAB
- [ ] Figuras abrem em tela cheia e legíveis
- [ ] Link do GitHub aparece no final
- [ ] Vídeo entre 3 e 5 minutos
