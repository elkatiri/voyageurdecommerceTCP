import os
import pytest
import math
from python.data_loader import parse_tsp_file, build_distance_matrix, calculate_euc_2d_distance
from python.evaluation import execute_algorithm
from python.greedy import solve_greedy

@pytest.fixture
def mock_tsp_file(tmp_path):
    """Creates a temporary TSP file for testing."""
    content = """NAME : test5
TYPE : TSP
DIMENSION : 5
EDGE_WEIGHT_TYPE : EUC_2D
NODE_COORD_SECTION
1 0 0
2 0 10
3 10 10
4 10 0
5 5 5
EOF"""
    d = tmp_path / "datasets"
    d.mkdir()
    f = d / "test5.tsp"
    f.write_text(content)
    return str(f)

class TestDataLoader:
    def test_parse_tsp_file(self, mock_tsp_file):
        data = parse_tsp_file(mock_tsp_file)
        assert data['name'] == "test5"
        assert data['dimension'] == 5
        assert len(data['node_coord_section']) == 5
        assert data['node_coord_section'][1] == (0.0, 0.0)

    def test_calculate_euc_2d_distance(self):
        # Distance between (0,0) and (3,4) is 5
        assert calculate_euc_2d_distance(0, 0, 3, 4) == 5
        # Distance between (0,0) and (1,1) is sqrt(2) ≈ 1.414 -> rounded to 1
        assert calculate_euc_2d_distance(0, 0, 1, 1) == 1
        # Distance between (0,0) and (1,0.5) is sqrt(1.25) ≈ 1.118 -> rounded to 1
        assert calculate_euc_2d_distance(0, 0, 1, 0.5) == 1

    def test_build_distance_matrix(self):
        coords = {1: (0, 0), 2: (0, 10), 3: (10, 10)}
        matrix = build_distance_matrix(coords)
        assert len(matrix) == 3
        assert matrix[0][1] == 10  # (0,0) to (0,10)
        assert matrix[1][2] == 10  # (0,10) to (10,10)
        assert matrix[0][2] == 14  # (0,0) to (10,10) is sqrt(200) ≈ 14.14 -> 14

class TestAlgorithms:
    def test_greedy(self, mock_tsp_file):
        res = execute_algorithm('greedy', mock_tsp_file)
        assert res['completion_status'] == 'completed'
        assert len(res['route']) == 5
        assert res['total_distance'] > 0
        assert res['algorithm'] == 'greedy'

    def test_genetic(self, mock_tsp_file):
        res = execute_algorithm('genetic', mock_tsp_file, {'pop_size': 10, 'n_generations': 10})
        assert res['completion_status'] == 'completed'
        assert len(res['route']) == 5
        assert res['total_distance'] > 0

    def test_branch_bound(self, mock_tsp_file):
        res = execute_algorithm('branch_bound', mock_tsp_file, {'time_limit': 2})
        assert res['completion_status'] == 'completed'
        assert len(res['route']) == 5
        assert res['total_distance'] > 0

    def test_invalid_algorithm(self, mock_tsp_file):
        with pytest.raises(ValueError, match="Unknown algorithm"):
            execute_algorithm('invalid_alg', mock_tsp_file)

class TestGreedyDetails:
    def test_solve_greedy_logic(self):
        # Manual matrix for a square (0,0), (0,1), (1,1), (1,0)
        # Indices: 0, 1, 2, 3
        matrix = [
            [0, 10, 14, 10],
            [10, 0, 10, 14],
            [14, 10, 0, 10],
            [10, 14, 10, 0]
        ]
        # Starting at 0, nearest is 1 (dist 10) or 3 (dist 10).
        # In our implementation it picks the first one it finds.
        res = solve_greedy(matrix, depot_index=0)
        assert res['route'][0] == 1
        assert len(res['route']) == 4
        assert set(res['route']) == {1, 2, 3, 4}
