from itertools import product
import pandas as pd

# Define compartments
compartments = ["S", "E", "I", "R"]

# Define indices (can be extended with more categories)
indices = {
    "age_groups": [1, 2, 3, 4, 5],
    "sexes": ["male", "female"],
    'eco_status':['low','mid', 'high']
}

# Define parameters
beta = "β"  # Transmission rate
sigma = "σ"  # Incubation rate (E -> I)
gamma = "γ"  # Recovery rate (I -> R)

# Generate all combinations of indices
index_combinations = list(product(*indices.values()))

# Generate differential equations for each compartment and index
equations = {}
for comp, idx_vals in product(compartments, index_combinations):
    index = f"{comp}_" + "_".join(map(str, idx_vals))
    
    infection_sum = " + ".join([f"I_" + "_".join(map(str, vals)) for vals in index_combinations])
    
    if comp == "S":
        eq = f"d{index}/dt = -{beta} * {index} * ({infection_sum})"
    elif comp == "E":
        eq = f"d{index}/dt = {beta} * S_" + "_".join(map(str, idx_vals)) + f" * ({infection_sum}) - {sigma} * {index}"
    elif comp == "I":
        eq = f"d{index}/dt = {sigma} * E_" + "_".join(map(str, idx_vals)) + f" - {gamma} * {index}"
    elif comp == "R":
        eq = f"d{index}/dt = {gamma} * I_" + "_".join(map(str, idx_vals))
    
    equations[index] = eq

# Convert to DataFrame for better readability
equations_df = pd.DataFrame(list(equations.items()), columns=["Compartment", "Equation"])

# Save equations to a CSV file
equations_df.to_csv("compartmental_model_equations.csv", index=False)

# Display equations
def print_equations():
    for comp, eq in equations.items():
        print(eq)

print_equations()