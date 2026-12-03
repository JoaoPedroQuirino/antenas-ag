function res = ag_antenas(p)
% AG_ANTENAS  Algoritmo Genetico para posicionamento de antenas.
%
%   res = ag_antenas(p)   (p = parametros_padrao() se omitido)
%
% Campos de res: melhorInd, fit, pct, area, nAntenas, x, y, mask,
%                histMelhorFit, histMediaFit, histPct, histN, gerConv

if nargin < 1, p = parametros_padrao(); end
if ~isempty(p.semente), rng(p.semente); end

N  = p.tamPop;   nG = p.nGer;   nA = p.nMax;   L = p.L;
nGenes = 3 * nA;

%% Populacao inicial: posicoes uniformes em [0,L]^2, bits de ativacao 50%
pop = zeros(N, nGenes);
pop(:, 1:2*nA)      = L * rand(N, 2*nA);
pop(:, 2*nA+1:end)  = double(rand(N, nA) < 0.5);
pop = repara(pop, nA);

histMelhorFit = zeros(nG, 1);  histMediaFit = zeros(nG, 1);
histPct       = zeros(nG, 1);  histN        = zeros(nG, 1);
melhorFit = -inf;  melhorInd = [];

fit = zeros(N, 1);  pctv = zeros(N, 1);  nv = zeros(N, 1);

for g = 1:nG
    %% Avaliacao
    for i = 1:N
        [fit(i), pctv(i), nv(i)] = calcula_fitness(pop(i, :), p);
    end
    [fb, ib] = max(fit);
    if fb > melhorFit
        melhorFit = fb;  melhorInd = pop(ib, :);
    end
    histMelhorFit(g) = melhorFit;
    histMediaFit(g)  = mean(fit);
    histPct(g)       = pctv(ib);
    histN(g)         = nv(ib);

    if g == nG, break; end

    %% Elitismo
    [~, ord] = sort(fit, 'descend');
    elite = pop(ord(1:p.nElite), :);

    %% Selecao (torneio) + cruzamento + mutacao
    nFilhos = N - p.nElite;
    filhos  = zeros(nFilhos, nGenes);
    k = 1;
    while k <= nFilhos
        pai1 = pop(torneio(fit, p.kTorneio), :);
        pai2 = pop(torneio(fit, p.kTorneio), :);
        if rand < p.taxaCruz
            [f1, f2] = cruzamento(pai1, pai2, nA);
        else
            f1 = pai1;  f2 = pai2;
        end
        filhos(k, :) = mutacao(f1, p);  k = k + 1;
        if k <= nFilhos
            filhos(k, :) = mutacao(f2, p);  k = k + 1;
        end
    end

    pop = repara([elite; filhos], nA);
end

%% Resultado
ativos = melhorInd(2*nA+1:3*nA) > 0.5;
x = melhorInd(1:nA);  y = melhorInd(nA+1:2*nA);
[area, pct, mask] = cobertura_area(x(ativos), y(ativos), p);

res.melhorInd     = melhorInd;
res.fit           = melhorFit;
res.pct           = pct;
res.area          = area;
res.nAntenas      = sum(ativos);
res.x             = x(ativos);
res.y             = y(ativos);
res.mask          = mask;
res.histMelhorFit = histMelhorFit;
res.histMediaFit  = histMediaFit;
res.histPct       = histPct;
res.histN         = histN;
res.gerConv       = find(histMelhorFit >= melhorFit - 1e-9, 1, 'first');
end

%% ------------------------------------------------------------------------
function i = torneio(fit, k)
% Selecao por torneio: sorteia k candidatos e devolve o melhor.
cand = randi(numel(fit), k, 1);
[~, m] = max(fit(cand));
i = cand(m);
end

function [f1, f2] = cruzamento(pai1, pai2, nA)
% Cruzamento por antena (bloco x_j, y_j, a_j):
%   50%: troca o bloco inteiro entre os pais
%   50%: cruzamento aritmetico das coordenadas (combinacao convexa)
f1 = pai1;  f2 = pai2;
for j = 1:nA
    idx = [j, nA + j, 2*nA + j];
    if rand < 0.5
        f1(idx) = pai2(idx);
        f2(idx) = pai1(idx);
    else
        b  = rand;
        xy = [j, nA + j];
        f1(xy) = b * pai1(xy) + (1 - b) * pai2(xy);
        f2(xy) = (1 - b) * pai1(xy) + b * pai2(xy);
    end
end
end

function ind = mutacao(ind, p)
% Mutacao gene a gene:
%   coordenadas: perturbacao gaussiana (sigma = sigmaMut * L)
%   ativacao   : inversao do bit
nA = p.nMax;
for j = 1:nA
    if rand < p.taxaMut, ind(j)      = ind(j)      + p.sigmaMut * p.L * randn; end
    if rand < p.taxaMut, ind(nA + j) = ind(nA + j) + p.sigmaMut * p.L * randn; end
    if rand < p.taxaMut, ind(2*nA + j) = 1 - ind(2*nA + j); end
end
ind(1:2*nA) = min(max(ind(1:2*nA), 0), p.L);   % mantem antenas dentro da regiao
end

function pop = repara(pop, nA)
% Garante pelo menos uma antena ativa em cada individuo.
sem = find(sum(pop(:, 2*nA+1:end), 2) == 0);
for k = 1:numel(sem)
    pop(sem(k), 2*nA + randi(nA)) = 1;
end
end
