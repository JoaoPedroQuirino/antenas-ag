%% EXPERIMENTOS_PARAMETROS  Efeito dos parametros do AG (10 execucoes por valor).
clear; clc;

base  = parametros_padrao();
nExec = 10;

exper(1).campo = 'tamPop';   exper(1).valores = [10 30 60 120];
exper(2).campo = 'taxaCruz'; exper(2).valores = [0.2 0.5 0.8 0.95];
exper(3).campo = 'taxaMut';  exper(3).valores = [0.01 0.05 0.10 0.30];
exper(4).campo = 'nElite';   exper(4).valores = [0 2 6];
exper(5).campo = 'nGer';     exper(5).valores = [20 50 100 200];

fprintf('Parametro | Valor | Fitness (media +- dp) | Cob.%% (media) | Antenas (media) | Ger. conv. (media)\n');
for k = 1:numel(exper)
    for v = exper(k).valores
        p = base;
        p.(exper(k).campo) = v;
        S = zeros(nExec, 4);
        for e = 1:nExec
            p.semente = e;
            r = ag_antenas(p);
            S(e, :) = [r.fit, r.pct, r.nAntenas, r.gerConv];
        end
        fprintf('%-9s | %5g | %.4f +- %.4f | %12.3f | %15.2f | %18.1f\n', ...
            exper(k).campo, v, mean(S(:,1)), std(S(:,1)), mean(S(:,2)), mean(S(:,3)), mean(S(:,4)));
    end
end
