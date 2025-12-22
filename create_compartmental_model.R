# List of required packages
required_packages <- c("readr", "stringr", "deSolve")

# Function to check and install packages
install_and_load <- function(packages) {
  for (pkg in packages) {
    if (!require(pkg, character.only = TRUE)) {
      # Install the package if it's not already installed
      install.packages(pkg, dependencies = TRUE)
      # Load the package
      library(pkg, character.only = TRUE)
    }
  }
}

# Call the function to install and load packages
install_and_load(required_packages)

# Define the S3 class for the compartmental model
CompartmentalModel <- function(file_path) {
  # Read the entire content of the file into a single string
  model_raw <- read_file(file_path)
  
  # Extract compartments
  compartments <- str_extract(model_raw, "\\{([^}]+)\\}")
  compartments <- str_replace_all(compartments, "[{}]", "") # Remove curly braces
  compartments <- str_split(compartments, ",")[[1]] # Split by comma and convert to a vector
  
  # Normalize line endings (replace \r\n with \n)
  model_raw <- str_replace_all(model_raw, "\r\n", "\n")
  
  # Extract initial conditions
  initial_conditions <- str_split(model_raw, "Initial conditions:\n")[[1]][2]
  initial_conditions <- str_split(initial_conditions, "\nEquations:")[[1]][1]
  
  if (is.na(initial_conditions)) {
    stop("Initial conditions section could not be found. Please check the text format.")
  }
  
  # Split the lines and remove empty lines
  initial_conditions <- str_split(initial_conditions, "\n")[[1]]
  initial_conditions <- initial_conditions[initial_conditions != ""]
  
  # Create an empty vector to store the initial values and name it "state"
  state <- numeric(length(compartments))
  names(state) <- compartments
  
  # Loop through each compartment and find its initial value
  for (i in seq_along(compartments)) {
    compartment <- compartments[i]
    pattern <- paste0("^", compartment, "\\(0\\)=\\s*(\\d+)")  # Regex pattern to match S(0)=90, E(0)=0, etc.
    match <- str_subset(initial_conditions, pattern)
    
    if (length(match) == 0) {
      warning(paste("No initial values is provided for Compartment", compartment))
      next  # Skip to the next compartment
    }
    
    if (length(match) > 1) {
      warning(paste("Multiple initial values found for Compartment", compartment, ". Using the first one."))
      match <- match[1]  # Use only the first match
    }
    
    # Extract the numeric value after the equals sign
    value <- as.numeric(str_extract(match, "(?<==)\\s*\\d+"))
    
    if (is.na(value)) {
      warning(paste("Invalid initial value for Compartment", compartment, ":", match))
      next  # Skip to the next compartment
    }
    
    state[compartment] <- value
  }
  
  # Check for undefined compartments in initial conditions
  for (condition in initial_conditions) {
    compartment <- str_extract(condition, "^[A-Za-z]+")  # Extract the compartment name (e.g., "K" from "K(0)=10")
    
    if (!is.na(compartment) && !(compartment %in% compartments)) {
      warning(paste("Warning: Compartment '", compartment, "' is used in initial conditions but is not defined in the model compartments.", sep = ""))
    }
  }
  
  # Extract equations
  equations <- str_split(model_raw, "Equations:\n")[[1]][2]
  equations <- str_split(equations, "\nhorizon:")[[1]][1]  # Stop at "horizon:"
  equations <- str_split(equations, "\n")[[1]]
  equations <- equations[equations != ""]
  equations <- str_trim(equations)
  
  # Extract the LHS (left-hand side) of each equation
  lhs <- str_extract(equations, "^[^<-]+")  # Extract everything before the "<-" symbol
  lhs <- str_trim(lhs)  # Remove any leading/trailing whitespace
  print(lhs)  # Debugging: Print the LHS vector
  
  # Extract horizon
  horizon <- str_extract(model_raw, "horizon:\\s*(\\d+)")
  horizon <- as.numeric(str_extract(horizon, "\\d+"))
  
  # Extract time step
  time_step <- str_extract(model_raw, "time step:\\s*([0-9.]+)")
  time_step <- as.numeric(str_extract(time_step, "[0-9.]+"))
  
  # Create the model object
  model <- list(
    compartments = compartments,
    state = state,
    equations = equations,
    lhs = lhs,  # Store the LHS of the equations
    horizon = horizon,
    time_step = time_step
  )
  
  # Set the class of the object
  class(model) <- "CompartmentalModel"
  return(model)
}

# Method to solve the model
solve_model <- function(model) {
  # Define the differential equations function
  func <- function(t, state, parameters) {
    with(as.list(state), {
      # Evaluate each equation
      for (eq in model$equations) {
        eval(parse(text = eq))
      }
      
      # Dynamically create the list of derivatives
      derivatives <- lapply(model$lhs, function(x) eval(parse(text = x)))
      
      # Convert the list to a numeric vector
      derivatives <- unlist(derivatives)
      
      # Return the derivatives as a list
      return(list(derivatives))
    })
  }
  
  # Define the time steps
  times <- seq(0, model$horizon, by = model$time_step)
  
  # Solve the differential equations
  out <- ode(y = model$state, times = times, func = func)
  return(out)
}

# Method to plot the results
plot_model <- function(out) {
  plot(out)
}

# Example usage
model <- CompartmentalModel("model.txt")  # Load the model from a file
out <- solve_model(model)  # Solve the model
plot_model(out)  # Plot the results