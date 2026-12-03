"""Porte em Python/NumPy do AG de posicionamento de antenas (mesma logica do MATLAB)."""
import json
from dataclasses import dataclass, replace

import numpy as np


@dataclass
class P:
    area_total: float = 200.0
    R: float = 10.0
    n_max: int = 5
    tam_pop: int = 60
    n_ger: int = 100
    taxa_cruz: float = 0.80
    taxa_mut: float = 0.10
    sigma_mut: float = 0.10
    n_elite: int = 2
    k_torneio: int = 3
    lam: float = 0.10
    res_grade: int = 100

    @property
    def L(self):
        return float(np.sqrt(self.area_total))


def grade(p, G=None):
    G = G or p.res_grade
    dx = p.L / G
    c = (np.arange(G) + 0.5) * dx
    X, Y = np.meshgrid(c, c)
    return X.ravel(), Y.ravel()


def cobertura_mask(x, y, p, G=None):
    G = G or p.res_grade
    X, Y = grade(p, G)
    m = np.zeros(X.size, bool)
    for xi, yi in zip(x, y):
        m |= (X - xi) ** 2 + (Y - yi) ** 2 <= p.R ** 2 + 1e-9
    return m.reshape(G, G)


def cobertura_area(x, y, p, G=None):
    m = cobertura_mask(x, y, p, G)
    pct = 100.0 * m.mean()
    return pct * p.area_total / 100.0, pct


def avalia_pop(pop, p, XY):
    X, Y = XY
    nA = p.n_max
    x, y, a = pop[:, :nA], pop[:, nA:2 * nA], pop[:, 2 * nA:] > 0.5
    cov = np.zeros((pop.shape[0], X.size), bool)
    for j in range(nA):
        d2 = (X[None, :] - x[:, j:j + 1]) ** 2 + (Y[None, :] - y[:, j:j + 1]) ** 2
        cov |= (d2 <= p.R ** 2 + 1e-9) & a[:, j:j + 1]
    pct = 100.0 * cov.mean(axis=1)
    n = a.sum(axis=1)
    fit = pct / 100.0 - p.lam * n / nA
    fit[n == 0] = -1.0
    return fit, pct, n


def repara(pop, nA, rng):
    sem = np.where(pop[:, 2 * nA:].sum(axis=1) == 0)[0]
    for i in sem:
        pop[i, 2 * nA + rng.integers(nA)] = 1.0
    return pop


def torneio(fit, k, rng):
    cand = rng.integers(len(fit), size=k)
    return cand[np.argmax(fit[cand])]


def cruzamento(p1, p2, nA, rng):
    f1, f2 = p1.copy(), p2.copy()
    for j in range(nA):
        idx = [j, nA + j, 2 * nA + j]
        if rng.random() < 0.5:
            f1[idx], f2[idx] = p2[idx], p1[idx]
        else:
            b = rng.random()
            xy = [j, nA + j]
            f1[xy] = b * p1[xy] + (1 - b) * p2[xy]
            f2[xy] = (1 - b) * p1[xy] + b * p2[xy]
    return f1, f2


def mutacao(ind, p, rng):
    nA = p.n_max
    m = rng.random(3 * nA) < p.taxa_mut
    ruido = p.sigma_mut * p.L * rng.standard_normal(2 * nA)
    ind[:2 * nA] += np.where(m[:2 * nA], ruido, 0.0)
    flip = m[2 * nA:]
    ind[2 * nA:][flip] = 1.0 - ind[2 * nA:][flip]
    ind[:2 * nA] = np.clip(ind[:2 * nA], 0.0, p.L)
    return ind


def ag(p: P, semente=None):
    rng = np.random.default_rng(semente)
    N, nG, nA, L = p.tam_pop, p.n_ger, p.n_max, p.L
    XY = grade(p)
    pop = np.zeros((N, 3 * nA))
    pop[:, :2 * nA] = L * rng.random((N, 2 * nA))
    pop[:, 2 * nA:] = (rng.random((N, nA)) < 0.5).astype(float)
    pop = repara(pop, nA, rng)

    h_best, h_mean, h_pct, h_n = [], [], [], []
    melhor_fit, melhor = -np.inf, None
    for g in range(nG):
        fit, pct, n = avalia_pop(pop, p, XY)
        ib = int(np.argmax(fit))
        if fit[ib] > melhor_fit:
            melhor_fit, melhor = fit[ib], pop[ib].copy()
        h_best.append(melhor_fit)
        h_mean.append(float(fit.mean()))
        h_pct.append(float(pct[ib]))
        h_n.append(int(n[ib]))
        if g == nG - 1:
            break
        ord_ = np.argsort(-fit)
        elite = pop[ord_[:p.n_elite]].copy()
        nf = N - p.n_elite
        filhos = np.zeros((nf, 3 * nA))
        k = 0
        while k < nf:
            a = pop[torneio(fit, p.k_torneio, rng)]
            b = pop[torneio(fit, p.k_torneio, rng)]
            if rng.random() < p.taxa_cruz:
                f1, f2 = cruzamento(a, b, nA, rng)
            else:
                f1, f2 = a.copy(), b.copy()
            filhos[k] = mutacao(f1, p, rng)
            k += 1
            if k < nf:
                filhos[k] = mutacao(f2, p, rng)
                k += 1
        pop = repara(np.vstack([elite, filhos]), nA, rng)

    at = melhor[2 * nA:] > 0.5
    x, y = melhor[:nA][at], melhor[nA:2 * nA][at]
    area, pct = cobertura_area(x, y, p)
    conv = int(np.argmax(np.array(h_best) >= melhor_fit - 1e-9)) + 1
    return dict(fit=float(melhor_fit), pct=pct, area=area, n=int(at.sum()),
                x=x.tolist(), y=y.tolist(), h_best=h_best, h_mean=h_mean,
                h_pct=h_pct, h_n=h_n, conv=conv)
