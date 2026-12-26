
library(shiny)
library(reticulate)
library(ggplot2)
library(DT)
library(leaflet)
library(bslib)
library(shinyjs)

# =====================================
# 1. Project configuration
# =====================================

project_dir <- normalizePath(
  getwd(),
  winslash = "/"
)

venv_path <- file.path(
  project_dir,
  ".venv",
  "bin",
  "python"
)

# =====================================
# 2. Configure Python
# =====================================

# Check for Docker environment variable or existing venv
if (Sys.getenv("RETICULATE_PYTHON") != "") {
  # Docker / Production environment
  use_python(Sys.getenv("RETICULATE_PYTHON"), required = TRUE)
} else if (file.exists(venv_path)) {
  # Local development environment
  use_python(venv_path, required = TRUE)
} else {
  stop(
    "Python environment not found. Please ensure .venv exists locally or RETICULATE_PYTHON is set."
  )
}

# =====================================
# 3. Configure Python path
# =====================================

py_run_string("
import sys
import os

project_dir = os.getcwd()

if project_dir not in sys.path:
    sys.path.insert(0, project_dir)
")

# =====================================
# 4. Import Python modules
# =====================================

data_loader <- import(
  "python.data_loader",
  convert = TRUE
)

evaluation <- import(
  "python.evaluation",
  convert = TRUE
)

# =====================================
# 5. Load UI and Server
# =====================================

source(
  file.path(project_dir, "R", "ui.R"),
  local = TRUE
)

source(
  file.path(project_dir, "R", "server.R"),
  local = TRUE
)

# Preserve the server implementation
server_impl <- server

# =====================================
# 6. Launch application
# =====================================

shinyApp(
  ui = ui,
  
  server = function(input, output, session) {
    
    server_impl(
      input,
      output,
      session,
      data_loader = data_loader,
      evaluation = evaluation
    )
    
  }
)
