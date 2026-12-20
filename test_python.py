
import sys
import os

# Add the project root to sys.path so we can import our modules
sys.path.append(os.getcwd())

from python.data_loader import parse_tsp_file
from python.evaluation import execute_algorithm

def test_data_loader():
    print("Testing Data Loader...")
    data = parse_tsp_file("datasets/eil51.tsp")
    print(f"Loaded {data['name']} with {data['dimension']} points.")
    assert data['dimension'] == 51
    print("Data Loader: OK")

def test_algorithms():
    print("\nTesting Algorithms on small subset (first 10 points)...")
    # For testing, we'll use a mock TSP file with just 5 points
    mock_tsp = """NAME : test5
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
    with open("datasets/test5.tsp", "w") as f:
        f.write(mock_tsp)

    # Test Greedy
    print("Running Greedy...")
    res_greedy = execute_algorithm('greedy', 'datasets/test5.tsp')
    print(f"Greedy Distance: {res_greedy['total_distance']}")

    # Test Genetic
    print("Running Genetic...")
    res_ga = execute_algorithm('genetic', 'datasets/test5.tsp', {'pop_size': 20, 'n_generations': 50})
    print(f"Genetic Distance: {res_ga['total_distance']}")

    # Test B&B
    print("Running Branch and Bound...")
    res_bb = execute_algorithm('branch_bound', 'datasets/test5.tsp', {'time_limit': 5})
    print(f"B&B Distance: {res_bb['total_distance']}")
    print(f"B&B Optimality: {res_bb['optimality_status']}")

    # Cleanup
    os.remove("datasets/test5.tsp")

if __name__ == "__main__":
    try:
        test_data_loader()
        test_algorithms()
        print("\nAll Python tests PASSED!")
    except Exception as e:
        print(f"\nTests FAILED: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)
