# Owner acceptance: tuning curve

* Date: 2026-12-25
* Accepted by: esalohs (esalohs@gmail.com)

## Asymptote output accepted

`benchmark.asymptote` over docs/tuning/accuracy_history.json (6 entries):

```json
{"reached": false, "reason": "tuning accuracy still improving: last 2 deltas [-1.7857, 6.25] pp (each must be < 4.57, max(1.0 pp, 1 SE = 4.57 pp))", "fix_iterations": 5, "last_deltas_pp": [-1.7857, 6.25], "holdout_gap_pp": 2.8572, "holdout_tolerance_pp": 2.86, "exhausted": false, "threshold_pp": 4.57, "noise_pp": 4.57}
```

## Curve accepted

| Iteration | Tuning | Holdout |
|---|---|---|
| 0 baseline | 70/112 = 62.5% | 23/35 = 65.7% |
| 1 iteration_1 | 74/112 = 66.1% | 21/35 = 60.0% |
| 2 iteration_2 | 73/112 = 65.2% | 25/35 = 71.4% |
| 3 iteration_3 | 65/112 = 58.0% | 23/35 = 65.7% |
| 4 iteration_4 | 63/112 = 56.2% | 22/35 = 62.9% |
| 5 iteration_5 | 70/112 = 62.5% | 24/35 = 68.6% |

## Why I accept it

* test accepting
