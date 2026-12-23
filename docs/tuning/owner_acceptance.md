# Owner acceptance: tuning curve

* Date: 2026-12-23
* Accepted by: esalohs (esalohs@gmail.com)
* Build run: 805753520535037

## Asymptote output accepted

`benchmark.asymptote` over docs/tuning/accuracy_history.json (7 entries):

```json
{"reached": false, "reason": "holdout accuracy is 2.3256 pp below its best (tolerance 2.0); 6 tuning plans applied without reaching the asymptote", "fix_iterations": 6, "last_deltas_pp": [1.5626, 0.0], "holdout_gap_pp": 2.3256, "exhausted": true, "threshold_pp": 1.71, "noise_pp": 1.71}
```

## Curve accepted

| Iteration | Tuning | Holdout |
|---|---|---|
| 0 baseline | 94/128 = 73.4% | 34/43 = 79.1% |
| 1 tuning_plan_01 | 112/128 = 87.5% | 34/43 = 79.1% |
| 2 tuning_plan_02 | 110/128 = 85.9% | 34/43 = 79.1% |
| 3 tuning_plan_03 | 118/128 = 92.2% | 34/43 = 79.1% |
| 4 tuning_plan_04 | 121/128 = 94.5% | 34/43 = 79.1% |
| 5 tuning_plan_05 | 123/128 = 96.1% | 33/43 = 76.7% |
| 6 tuning_plan_06 | 123/128 = 96.1% | 33/43 = 76.7% |

## Why I accept it

* Tuning accuracy plateaued at 96.1% (123/128); last two deltas 1.56 and 0.0 pp, below the 1.71 pp threshold.
* Holdout fell 1 question (34/43 to 33/43, 2.33 pp); one holdout question is 2.33 pp, so this is within run-to-run noise (1 SE about 6 pp).
* 4 of 5 remaining tuning failures are benchmark defects (a-050, b-112, b-121, x-035), not agent errors; x-020 is intermittent.
