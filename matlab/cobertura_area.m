function [area, pct, mask] = cobertura_area(x, y, p, G)
% COBERTURA_AREA  Area da regiao quadrada coberta pela UNIAO dos circulos.
%
%   x, y : vetores com as coordenadas (km) das antenas ATIVAS
%   p    : struct de parametros
%   G    : (opcional) resolucao da grade; padrao p.resGrade
%
% A regiao [0,L]x[0,L] e dividida em G x G celulas. Uma celula esta coberta
% se o seu centro estiver a no maximo R km de ALGUMA antena (operador OU).
% Assim, sobreposicoes entre antenas sao contadas uma unica vez e apenas a
% parte dentro da regiao e considerada.

if nargin < 4, G = p.resGrade; end
dx = p.L / G;
c  = ((1:G) - 0.5) * dx;          % centros das celulas
[X, Y] = meshgrid(c, c);
mask = false(G, G);
for i = 1:numel(x)
    mask = mask | ((X - x(i)).^2 + (Y - y(i)).^2 <= p.R^2 + 1e-9);
end
area = nnz(mask) * dx^2;          % km^2
pct  = 100 * area / p.areaTotal;  % %
end
