
# ==========================================
# Base image
# ==========================================
FROM --platform=linux/amd64 rocker/shiny:latest

# ==========================================
# 1. System dependencies and Python
# ==========================================
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    python3-venv \
    python3-dev \
    build-essential \
    cmake \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    libsqlite3-dev \
    libgdal-dev \
    libudunits2-dev \
    libgeos-dev \
    libproj-dev \
    && rm -rf /var/lib/apt/lists/*

# ==========================================
# 2. Install required R packages
# ==========================================
RUN R -e "options(repos = c(CRAN = 'https://cloud.r-project.org')); \
    install.packages(c( \
      'shiny', \
      'leaflet', \
      'DT', \
      'bslib', \
      'reticulate', \
      'ggplot2', \
      'shinyjs' \
    ))"

# ==========================================
# 3. Verify R packages
# ==========================================
RUN R -e "packages <- c('shiny', 'leaflet', 'DT', 'bslib', 'reticulate', 'ggplot2', 'shinyjs'); \
    missing <- packages[!packages %in% rownames(installed.packages())]; \
    if (length(missing) > 0) stop(paste('Missing packages:', paste(missing, collapse=', '))); \
    print('All R packages installed successfully')"

# ==========================================
# 4. Working directory
# ==========================================
WORKDIR /srv/shiny-server/delivery-optimization

# ==========================================
# 5. Copy project files
# ==========================================
COPY R/ ./R/
COPY python/ ./python/
COPY datasets/ ./datasets/
COPY results/ ./results/
COPY app.R ./
COPY requirements.txt ./
COPY test_python.py test_shiny.R run_all_tests.sh ./

# ==========================================
# 6. Python virtual environment
# ==========================================
RUN python3 -m venv /opt/venv

ENV PATH="/opt/venv/bin:$PATH"
ENV RETICULATE_PYTHON="/opt/venv/bin/python3"

# ==========================================
# 7. Install Python dependencies
# ==========================================
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt && \
    pip install --no-cache-dir pytest

# ==========================================
# 8. Verify Python
# ==========================================
RUN python -c "import sys; print('Python executable:', sys.executable)"

# Tests can be run locally with the shell script (requires R 'testthat'):
#   chmod +x run_all_tests.sh && ./run_all_tests.sh
# Python tests use the venv pytest: /opt/venv/bin/pytest
# Full R test suite needs testthat installed separately

# ==========================================
# 9. Permissions
# ==========================================
RUN mkdir -p results && \
    chown -R shiny:shiny /srv/shiny-server/delivery-optimization

# ==========================================
# 10. Expose Shiny port
# ==========================================
EXPOSE 3838

# ==========================================
# 11. Start application
# ==========================================
CMD ["R", "-e", "shiny::runApp('/srv/shiny-server/delivery-optimization', host='0.0.0.0', port=3838)"]

