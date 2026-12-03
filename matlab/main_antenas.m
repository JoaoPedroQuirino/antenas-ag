%% MAIN_ANTENAS  Executa o AG 10 vezes, analisa e apresenta a melhor solucao.
clear; clc; close all;

p        = parametros_padrao();
nExec    = 10;
resultados = cell(nExec, 1);
T = zeros(nExec, 5);   % [antenas, area, cobertura%, fitness, geracao de convergencia]

fprintf('Exec | Antenas | Area (km2) | Cobertura (%%) |  Fitness | Ger. conv.\n');
fprintf('-----+---------+------------+---------------+----------+-----------\n');
for e = 1:nExec
    p.semente = e;                       % reprodutibilidade
    r = ag_antenas(p);
    resultados{e} = r;
    T(e, :) = [r.nAntenas, r.area, r.pct, r.fit, r.gerConv];
    fprintf('%4d | %7d | %10.3f | %13.3f | %8.4f | %9d\n', e, T(e, :));
end
fprintf('\nMedia  : antenas %.2f | area %.3f | cob. %.3f%% | fitness %.4f\n', mean(T(:,1:4)));
fprintf('Desvio : antenas %.2f | area %.3f | cob. %.3f%% | fitness %.4f\n', std(T(:,1:4)));

%% Melhor solucao
[~, ib] = max(T(:, 4));
rb = resultados{ib};
[areaF, pctF] = cobertura_area(rb.x, rb.y, p, 1000);   % verificacao em grade fina

fprintf('\n=== MELHOR SOLUCAO (execucao %d) ===\n', ib);
fprintf('Antenas utilizadas : %d\n', rb.nAntenas);
for i = 1:rb.nAntenas
    fprintf('  Antena %d: (x, y) = (%.3f km, %.3f km)\n', i, rb.x(i), rb.y(i));
end
fprintf('Area coberta       : %.3f km2 (grade %d x %d)\n', rb.area, p.resGrade, p.resGrade);
fprintf('Cobertura          : %.3f %%\n', rb.pct);
fprintf('Verificacao (1000x1000): %.3f km2 = %.3f %%\n', areaF, pctF);
fprintf('Fitness            : %.4f\n', rb.fit);

%% Graficos
plota_resultado(rb, p);

figure('Name', 'Convergencia das 10 execucoes');
subplot(1, 2, 1); hold on;
for e = 1:nExec, plot(resultados{e}.histMelhorFit); end
xlabel('Geracao'); ylabel('Melhor fitness'); grid on; title('Fitness (10 execucoes)');
subplot(1, 2, 2); hold on;
for e = 1:nExec, plot(resultados{e}.histPct * p.areaTotal / 100); end
xlabel('Geracao'); ylabel('Area coberta (km^2)'); grid on; title('Area coberta (10 execucoes)');

save('resultados_ag.mat', 'resultados', 'T', 'p');
