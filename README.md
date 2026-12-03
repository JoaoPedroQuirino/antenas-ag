# Algoritmo Genético para Posicionamento de Antenas

Projeto final de semestre – Ciências de Dados e Inteligência Artificial (AED).

Algoritmo Genético (AG) em **MATLAB** que posiciona até 5 antenas (sinal circular de raio 10 km)
em uma região quadrada de 200 km² (lado ≈ 14,142 km, primeiro quadrante), **maximizando a área coberta**
e **minimizando o número de antenas**.

## Modelagem em resumo

- **Indivíduo:** vetor com 15 genes `[x1..x5 | y1..y5 | a1..a5]` (posições em km e bit de ativação de cada antena).
- **Área coberta:** região discretizada em grade 100×100; célula coberta se o centro está a ≤ 10 km de alguma antena ativa
  (união dos círculos → sobreposições contadas uma vez; só conta o que está dentro da região).
- **Fitness:** `f = cobertura − λ · nAntenas / nMax`, com `cobertura ∈ [0,1]` e `λ = 0,1`
  (cada antena extra custa 2 pontos percentuais de cobertura).
- **Operadores:** seleção por torneio (k = 3), cruzamento por bloco/aritmético, mutação gaussiana + inversão de bit, elitismo (2), reparo (mínimo de 1 antena ativa).

## Estrutura

```
matlab/
  main_antenas.m            % executa o AG 10 vezes, mostra a melhor solução e os gráficos
  experimentos_parametros.m % efeito dos parâmetros (10 execuções por valor)
  ag_antenas.m              % o Algoritmo Genético
  calcula_fitness.m         % função de fitness
  cobertura_area.m          % cálculo da área coberta (união dos círculos)
  plota_resultado.m         % região, antenas, coberturas e evolução por geração
  parametros_padrao.m       % parâmetros (população, gerações, taxas, etc.)
python/                     % porte equivalente em Python/NumPy (usado no vídeo de apresentação e em figuras auxiliares)
figuras/  resultados/       % figuras e resultados numéricos (JSON)
relatorio/                  % relatório (.docx) e roteiro do pitch
video/                      % vídeo de apresentação do algoritmo (pitch, sem narração)
```

## Como executar (MATLAB)

1. Abra a pasta `matlab/` no MATLAB (qualquer versão recente; não requer toolboxes).
2. Rode `main_antenas` → executa 10 vezes (sementes 1 a 10), imprime a tabela, a melhor solução e abre os gráficos.
3. Rode `experimentos_parametros` para a análise de sensibilidade.

Para mudar população, gerações, taxas etc., edite `parametros_padrao.m`.

## Como executar (Python, opcional)

```
cd python
python roda_experimentos.py
```

## Resultado (configuração padrão, 10 execuções)

Em todas as execuções o AG encontrou **1 antena** posicionada próxima ao centro da região
(≈ 7,07 km; 7,07 km), com **100 % de cobertura** (200 km²) e fitness **0,98**.
Isso coincide com a solução analítica: a meia-diagonal do quadrado é exatamente 10 km, igual ao raio da antena.

## Autor

- João Pedro Quirino
