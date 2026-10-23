# Time-dilation game: design and calculation foundations

- [First playable design](PROTOTYPE-BRIEF.md)
- [Expanded vision: retreats, future histories and orbital workbench](EXPANDED-GAME-DESIGN.md)

No playable interface yet. The reference calculators use Python's standard library, with no installation dependencies beyond Python itself.

From this folder:

```powershell
python physics.py
python orbital_calculator.py --target Mars
python orbital_calculator.py --target Saturn
python orbital_calculator.py --flyby-demo
python -m unittest -v
```

The orbital calculator supplies idealised transfer times and relative alignment, not calendar launch dates. Its flyby example is not a complete outer-planet route. Horizons ephemerides, a Lambert solver, date-grid optimisation and encounter feasibility checks remain to be built. The expanded design describes these steps and defines the optimisation objective.

Verification on 19 October 2026: all ten automated checks passed. They cover travel-clock comparisons, signal interception across turns, Earth–Mars reference estimates, transfer reversal, flyby speed conservation, energy gain/loss and invalid inputs. Independent physics review remains appropriate before educational release.
