
# ==========================================
# Base image
# ==========================================
FROM rocker/shiny:4.3.3

# ==========================================
# 1. Install system dependencies and Python
# ==========================================
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    python3-venv \
    python3-dev \
    build-essential \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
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
    ), dependencies = TRUE)"

# ==========================================
# 3. Verify R packages installation
# ==========================================
RUN R -e "packages <- c('shiny', 'leaflet', 'DT', 'bslib', 'reticulate', 'ggplot2', 'shinyjs'); \
    missing <- packages[!packages %in% rownames(installed.packages())]; \
    if (length(missing) > 0) stop(paste('Missing packages:', paste(missing, collapse=', '))); \
    print('All R packages installed successfully')"

# ==========================================
# 4. Set working directory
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

# ==========================================
# 6. Create Python virtual environment
# ==========================================
RUN python3 -m venv /opt/venv

ENV PATH="/opt/venv/bin:$PATH"
ENV RETICULATE_PYTHON="/opt/venv/bin/python3"

# ==========================================
# 7. Install Python dependencies
# ==========================================
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# ==========================================
# 8. Verify Python installation
# ==========================================
RUN python -c "import sys; print('Python executable:', sys.executable)"

# ==========================================
# 9. Configure permissions
# ==========================================
RUN mkdir -p results && \
    chown -R shiny:shiny /srv/shiny-server/delivery-optimization

# ==========================================
# 10. Expose Shiny port
# ==========================================
EXPOSE 3838

# ==========================================
# 11. Start Shiny application
# ==========================================
CMD ["R", "-e", "shiny::runApp('/srv/shiny-server/delivery-optimization', host='0.0.0.0', port=3838)"]

