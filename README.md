# brasileirao-relegation-sim

**How wrong does it have to go for Corinthians to be relegated?** A small R project that fits a Poisson model to the 2026 Brazilian Série A and simulates the final round 2 million times, to put a number on "it can still happen".

It was run on 2 December 2026, a few hours before the last round, and written up as a thread on [X](https://x.com/FelipeAchnitz).

![Relegation risk by team, my model vs UFMG](output/risk-by-team.png)

## The answer

Before the final round, Corinthians had 44 points and needed only a draw away at Remo, who were already relegated. Two relegation spots were left for five clubs.

| Club | Relegation risk, this model | UFMG model |
|---|---:|---:|
| Internacional | 83.3% | 88.8% |
| Grêmio | 65.9% | 66.4% |
| Botafogo | 42.7% | 35.2% |
| Mirassol | 15.8% | 9.5% |
| Corinthians | 0.007% (1 in 15,000) | 0.028% |

For Corinthians to go down, everything below had to happen at once:

| Condition (cumulative) | Probability |
|---|---:|
| Corinthians lose to Remo | 1 in 3 |
| ...and Botafogo beat Santos | 1 in 14 |
| ...and Internacional beat Cruzeiro | 1 in 72 |
| ...with the two winning margins adding up to more than 7 goals | 1 in 11,000 |
| ...and Mirassol or Grêmio also overtake Corinthians | 1 in 15,000 |

The wall is goal difference: Internacional started 7 goals behind, so the Remo and Inter wins had to be routs.

<p align="center">
  <img src="output/funnel.png" width="49%" alt="The relegation funnel">
  <img src="output/remo-inter-map.png" width="41%" alt="Score map for Remo and Internacional">
</p>

## Method

1. **Standings.** Rebuilt from the 370 matches played up to round 37 and checked against the official table.
2. **Model.** A Poisson GLM, `goals ~ home + team + opponent`, which gives each club an attack and a defence strength plus a common home advantage. Expected goals for the four decisive fixtures come from it.
3. **Simulation.** 2 million draws of the final round. The standings are updated in each draw and ranked with the league's tie-breakers: points, wins, goal difference, goals scored.

**Caveats.** An independent Poisson model is the textbook baseline. It understates draws and blowouts and ignores head-to-head and disciplinary tie-breakers, which is why it lands below the UFMG figure for Corinthians. Treat it as an order of magnitude, not a forecast.

## Run it

```bash
Rscript R/model.R    # fits the model, simulates, writes output/funnel.csv and output/result.rds
Rscript R/charts.R   # draws the three charts in output/ (needs ggplot2 and the Inter font)
```

Base R only for the model; `ggplot2` for the charts. The seed is fixed, so the numbers above reproduce exactly. Chart labels are in Portuguese, as published, so run R under a UTF-8 locale to keep the accents.

## Data

Match results from [football-data.co.uk](https://www.football-data.co.uk/brazil.php) (`BRA.csv`), filtered to Série A 2026 in `data/br2026.csv`. UFMG figures as reported by CNN Brasil on the day.

---

Felipe Achnitz · [Substack](https://achnitz.substack.com) (in Portuguese) · MIT License
