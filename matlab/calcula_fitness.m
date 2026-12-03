function [f, pct, n, area] = calcula_fitness(ind, p)
% CALCULA_FITNESS  Avalia um individuo.
%
% Cromossomo (1 x 3*nMax):  [x1..x5 | y1..y5 | a1..a5]
%   xj, yj : posicao da antena j em km, dentro de [0, L]
%   aj     : 1 se a antena j esta ativa, 0 caso contrario
%
% fitness = cobertura/100 - lambda * nAtivas / nMax
%   cobertura/100 pertence a [0,1]  (fracao da regiao coberta)
%   cada antena ativa custa lambda/nMax (padrao: 0,02 = 2 pontos percentuais)

nA = p.nMax;
ativos = ind(2*nA+1:3*nA) > 0.5;
n = sum(ativos);
if n == 0
    f = -1; pct = 0; area = 0;    % configuracao invalida
    return;
end
x = ind(1:nA);
y = ind(nA+1:2*nA);
[area, pct] = cobertura_area(x(ativos), y(ativos), p);
f = pct/100 - p.lambda * n / nA;
end
