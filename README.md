# Compartmental Model Builder

Small tools for building and solving compartmental (ODE) epidemic models without hand-writing every equation.

- **`create_compartmental_model.R`:** reads a plain-text model description (compartments, initial conditions, equations, horizon and time step; see `model.txt`), builds the ODE system and solves it with `deSolve`.
- **`differential_equation_builder.py`:** generates the full equation set for a stratified SEIR model (any combination of strata such as age group, sex and socioeconomic status) and writes it to `compartmental_model_equations.csv`. Adding a stratum is a one-line change.
- **`literature summary/`:** a prompt and a template for using an LLM to extract state-flow diagrams and parameters from published modeling papers, as a first step of model parameterization.

Example model (`model.txt`):
```
Compartments: {S,E,I,R}
Initial conditions:
S(0)=99
E(0)=0
I(0)=1
R(0)=0
Equations:
dS <- -0.001*S*I + 0.2*R
dE <- -0.2*E + 0.001*S*I
dI <- -0.04*I + 0.2*E
dR <- -0.2*R + 0.04*I
horizon: 1000
time step: 0.1
```

**Tech:** R (deSolve, readr, stringr), Python (pandas)
