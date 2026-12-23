"""Statistics for the GLODAP comparison and Fig. S3."""

from pathlib import Path
import sys
import numpy as np
from scipy.io import loadmat, savemat


def evaluation(file, output):
    pairs = loadmat(file, simplify_cells=True)
    results = {"complete": True}
    for layer, label in enumerate(["surface", "bottom"]):
        sel = (pairs["layer"] == layer) & np.isfinite(pairs["model_theta"])
        obs = pairs["observed_theta"][sel].astype(float)
        model = pairs["model_theta"][sel].astype(float)
        err = model - obs
        cruises, idx = np.unique(pairs["cruise"][sel], return_inverse=True)
        assert np.isfinite(err).all() and len(cruises) > 1

        # Use the same NumPy draws as the paper, restarting for each layer.
        a = np.vstack([np.bincount(idx), np.bincount(idx, weights=err),
                       np.bincount(idx, weights=err**2)])
        rng = np.random.default_rng(20261006)
        draws = rng.integers(len(cruises), size=(2000, len(cruises)))
        n, s, ss = a[:, draws].sum(axis=2)
        eco = pairs["ecoregion_code"][sel].astype(int)
        stats = dict(n_pairs=len(err), n_ecoregions=len(np.unique(eco)),
                     n_cruises=len(cruises), bias=err.mean(), mae=abs(err).mean(),
                     rmse=np.sqrt(np.mean(err**2)), r=np.corrcoef(obs, model)[0, 1],
                     cruise_bootstrap_bias_95ci=np.percentile(s/n, [2.5, 97.5]),
                     cruise_bootstrap_rmse_95ci=np.percentile(np.sqrt(ss/n), [2.5, 97.5]))

        # Remove ecoregion by calendar month means from both series.
        month = pairs["date"][sel].astype(int) // 100 % 100
        _, group, count = np.unique(eco*100 + month, return_inverse=True, return_counts=True)
        use = count[group] > 1

        def centre(x):
            avg = np.bincount(group, weights=x) / count
            return (x - avg[group])[use]

        stats["centred_pairs"] = int(use.sum())
        stats["centred_r"] = np.corrcoef(centre(obs), centre(model))[0, 1]
        results[label] = dict(observed_theta=obs, model_theta=model)
        results[label + "_statistics"] = stats
        print(label, stats)
    savemat(output, results, oned_as="column", long_field_names=True)


if __name__ == "__main__":
    folder = Path(sys.argv[1] if len(sys.argv) > 1 else "outputs")
    evaluation(folder / "pairs.mat", folder / "evaluation.mat")
