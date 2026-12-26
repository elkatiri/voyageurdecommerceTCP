#!/bin/bash
set -e

echo "=== Running Python Unit Tests (pytest) ==/bin/bash"
/opt/venv/bin/pytest test_python.py

echo "=== Running R UI & Component Tests ==="
Rscript test_shiny.R

echo "=== All Tests Passed Successfully! ==="

echo "=== Running R UI & Component Tests ==="
Rscript test_shiny.R

echo "=== All Tests Passed Successfully! ==="
