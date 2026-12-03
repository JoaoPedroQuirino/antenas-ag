function p = parametros_padrao()
% PARAMETROS_PADRAO  Parametros do problema e do Algoritmo Genetico.
%
% Problema
p.areaTotal = 200;            % area da regiao (km^2)
p.L         = sqrt(p.areaTotal); % lado do quadrado (km) ~ 14,142 km
p.R         = 10;             % raio de cobertura de cada antena (km)
p.nMax      = 5;              % numero maximo de antenas

% Algoritmo Genetico
p.tamPop    = 60;             % tamanho da populacao
p.nGer      = 100;            % numero de geracoes
p.taxaCruz  = 0.80;           % probabilidade de cruzamento
p.taxaMut   = 0.10;           % probabilidade de mutacao por gene
p.sigmaMut  = 0.10;           % desvio padrao da mutacao (fracao de L)
p.nElite    = 2;              % individuos preservados por elitismo
p.kTorneio  = 3;              % tamanho do torneio

% Funcao de fitness:  f = cobertura - lambda * (nAntenas / nMax)
p.lambda    = 0.10;           % peso da penalidade por antena

% Discretizacao usada para calcular a area coberta
p.resGrade  = 100;            % grade resGrade x resGrade (celulas)

p.semente   = [];             % semente do gerador aleatorio ([] = aleatoria)
end
