
"""
Evaluation module for TSP algorithms.

Provides a unified interface to execute and evaluate
algorithms and save experiment results to CSV.
"""

import os
import csv
import time

from typing import Dict, List, Any, Optional

from python.data_loader import (
    parse_tsp_file,
    build_distance_matrix
)

from python.branch_bound import branch_and_bound_tsp
from python.greedy import solve_greedy
from python.genetic import genetic_algorithm


# CSV configuration
RESULTS_DIR = os.path.join(
    os.getcwd(),
    "results"
)

CSV_FILE = os.path.join(
    RESULTS_DIR,
    "tsp_experiments.csv"
)

CSV_FIELDS = [
    "algorithm",
    "dataset",
    "number_of_points",
    "total_distance",
    "execution_time",
    "optimality_status",
    "completion_status",
    "timestamp",
    "error_message"
]


def execute_algorithm(
    algorithm_name: str,
    dataset_path: str,
    params: Optional[Dict[str, Any]] = None
) -> Dict:
    """
    Execute a TSP algorithm and return standardized results.
    """

    if params is None:
        params = {}

    algorithm_name = algorithm_name.lower().strip()

    supported_algorithms = [
        "greedy",
        "genetic",
        "branch_bound"
    ]

    if algorithm_name not in supported_algorithms:
        raise ValueError(
            f"Unknown algorithm: {algorithm_name}. "
            f"Supported algorithms: {supported_algorithms}"
        )

    # Load dataset
    data = parse_tsp_file(dataset_path)

    distance_matrix = build_distance_matrix(
        data["node_coord_section"]
    )

    n_points = len(distance_matrix)

    if n_points != data["dimension"]:
        raise ValueError(
            "Dataset dimension does not match distance matrix."
        )

    # Standardized result
    result = {
        "algorithm": algorithm_name,
        "dataset": data["name"],
        "number_of_points": n_points,
        "route": [],
        "total_distance": None,
        "execution_time": 0.0,
        "optimality_status": "not_applicable",
        "completion_status": "completed",
        "error_message": None
    }

    start_time = time.perf_counter()

    try:

        # GREEDY
        if algorithm_name == "greedy":

            greedy_result = solve_greedy(
                distance_matrix,
                depot_index=0
            )

            result["route"] = greedy_result["route"]
            result["total_distance"] = greedy_result[
                "total_distance"
            ]

            result["optimality_status"] = "not_optimal"

        # GENETIC ALGORITHM
        elif algorithm_name == "genetic":

            pop_size = params.get("pop_size", 100)

            n_generations = params.get(
                "n_generations", 100
            )

            mutation_rate = params.get(
                "mutation_rate", 0.01
            )

            random_seed = params.get(
                "random_seed", None
            )

            if pop_size < 2:
                raise ValueError(
                    "Population size must be at least 2."
                )

            if n_generations < 1:
                raise ValueError(
                    "Number of generations must be positive."
                )

            if not 0 <= mutation_rate <= 1:
                raise ValueError(
                    "Mutation rate must be between 0 and 1."
                )

            ga_result = genetic_algorithm(
                distance_matrix,
                pop_size=pop_size,
                n_generations=n_generations,
                mutation_rate=mutation_rate,
                random_seed=random_seed
            )

            result["route"] = ga_result["best_route"]

            result["total_distance"] = ga_result[
                "best_distance"
            ]

            result["optimality_status"] = "not_optimal"

            result["fitness_history"] = ga_result.get(
                "fitness_history", []
            )

            result["n_generations"] = ga_result.get(
                "n_generations", n_generations
            )

        # BRANCH AND BOUND
        elif algorithm_name == "branch_bound":

            time_limit = params.get(
                "time_limit", 60
            )

            if time_limit <= 0:
                raise ValueError(
                    "Time limit must be positive."
                )

            bb_result = branch_and_bound_tsp(
                distance_matrix,
                time_limit=time_limit
            )

            result["route"] = bb_result["best_route"]

            result["total_distance"] = bb_result[
                "best_distance"
            ]

            result["optimality_status"] = bb_result.get(
                "optimality_status",
                "unknown"
            )

            result["completion_status"] = bb_result.get(
                "completion_status",
                "completed"
            )

        # Validate returned distance
        distance = result["total_distance"]

        if distance is None:
            raise ValueError(
                "Algorithm did not return a valid distance."
            )

        if distance < 0:
            raise ValueError(
                "Returned distance cannot be negative."
            )

    except Exception as error:

        result["completion_status"] = "failed"
        result["error_message"] = str(error)

        result["route"] = []
        result["total_distance"] = None

        result["optimality_status"] = "unknown"

    finally:

        result["execution_time"] = (
            time.perf_counter() - start_time
        )

    # Save experiment
    try:
        save_result_to_csv(result)

    except Exception as error:
        result["csv_error"] = str(error)

    return result


def save_result_to_csv(result: Dict) -> None:
    """
    Append an experiment result to the CSV file.
    """

    os.makedirs(RESULTS_DIR, exist_ok=True)

    file_exists = (
        os.path.isfile(CSV_FILE)
        and os.path.getsize(CSV_FILE) > 0
    )

    csv_row = {
        "algorithm": result.get("algorithm"),
        "dataset": result.get("dataset"),
        "number_of_points": result.get("number_of_points"),
        "total_distance": result.get("total_distance"),
        "execution_time": result.get("execution_time"),
        "optimality_status": result.get("optimality_status"),
        "completion_status": result.get("completion_status"),
        "timestamp": time.strftime(
            "%Y-%m-%d %H:%M:%S"
        ),
        "error_message": result.get("error_message")
    }

    with open(
        CSV_FILE,
        "a",
        newline="",
        encoding="utf-8"
    ) as csvfile:

        writer = csv.DictWriter(
            csvfile,
            fieldnames=CSV_FIELDS,
            extrasaction="ignore"
        )

        if not file_exists:
            writer.writeheader()

        writer.writerow(csv_row)


def get_all_results_csv_path() -> str:
    """
    Return the absolute path of the experiment CSV file.
    """

    return os.path.abspath(CSV_FILE)


def run_comprehensive_evaluation(
    dataset_path: str,
    params: Optional[Dict] = None
) -> List[Dict]:
    """
    Execute all supported algorithms on the same dataset.

    Parameters can be provided separately for each algorithm.

    Example:
    {
        "greedy": {},
        "genetic": {
            "pop_size": 100,
            "n_generations": 200,
            "mutation_rate": 0.02,
            "random_seed": 42
        },
        "branch_bound": {
            "time_limit": 10
        }
    }
    """

    if params is None:
        params = {}

    algorithms = [
        "greedy",
        "genetic",
        "branch_bound"
    ]

    results = []

    for algorithm in algorithms:

        algorithm_params = params.get(
            algorithm, {}
        )

        result = execute_algorithm(
            algorithm_name=algorithm,
            dataset_path=dataset_path,
            params=algorithm_params
        )

        results.append(result)

    return results


def get_best_result(results: List[Dict]) -> Optional[Dict]:
    """
    Return the successful result with the shortest distance.
    """

    valid_results = [
        result
        for result in results
        if (
            result.get("completion_status") == "completed"
            and result.get("total_distance") is not None
        )
    ]

    if not valid_results:
        return None

    return min(
        valid_results,
        key=lambda result: result["total_distance"]
    )
