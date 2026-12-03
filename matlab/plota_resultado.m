function plota_resultado(res, p)
% PLOTA_RESULTADO  Regiao + antenas + coberturas, e evolucao por geracao.

figure('Name', 'Resultado do AG', 'Position', [100 100 1200 800]);

%% (1) Regiao, antenas e areas de cobertura
subplot(2, 2, [1 3]);
G = size(res.mask, 1);
c = ((1:G) - 0.5) * (p.L / G);
imagesc(c, c, res.mask); set(gca, 'YDir', 'normal');
colormap(gca, [1 1 1; 0.78 0.90 1.0]);
caxis([0 1]);   % fixa a escala: 0 = descoberto (branco), 1 = coberto (azul)
hold on;
t = linspace(0, 2*pi, 200);
for i = 1:res.nAntenas
    plot(res.x(i) + p.R*cos(t), res.y(i) + p.R*sin(t), 'b-', 'LineWidth', 1.2);
    plot(res.x(i), res.y(i), 'r^', 'MarkerFaceColor', 'r', 'MarkerSize', 9);
    text(res.x(i) + 0.2, res.y(i) + 0.3, sprintf('A%d', i), 'FontWeight', 'bold');
end
rectangle('Position', [0 0 p.L p.L], 'EdgeColor', 'k', 'LineWidth', 2);
axis equal; xlim([-p.R - 1, p.L + p.R + 1]); ylim([-p.R - 1, p.L + p.R + 1]);
xlabel('x (km)'); ylabel('y (km)');
title(sprintf('Melhor solucao: %d antena(s), cobertura %.2f%%', res.nAntenas, res.pct));
grid on;

%% (2) Evolucao do fitness
subplot(2, 2, 2);
plot(res.histMelhorFit, 'b-', 'LineWidth', 1.8); hold on;
plot(res.histMediaFit, 'r--', 'LineWidth', 1.2);
xlabel('Geracao'); ylabel('Fitness'); grid on;
legend('Melhor', 'Media', 'Location', 'southeast');
title('Evolucao do fitness');

%% (3) Evolucao da area coberta
subplot(2, 2, 4);
yyaxis left;
plot(res.histPct * p.areaTotal / 100, 'b-', 'LineWidth', 1.8);
ylabel('Area coberta (km^2)');
yyaxis right;
stairs(res.histN, 'r-', 'LineWidth', 1.2);
ylabel('Numero de antenas'); ylim([0 p.nMax + 1]);
xlabel('Geracao'); grid on;
title('Area coberta e antenas do melhor individuo');
end
