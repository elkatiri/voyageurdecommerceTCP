#!/bin/bash
set -e

echo "=== Running Python Unit Tests (pytest) ==/bin/bash"
pytest test_python.py

echo "=== Running R UI & Component Tests ==="
Rscript test_shiny.R

echo "=== All Tests Passed Successfully! ==="
