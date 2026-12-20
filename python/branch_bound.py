
"""
Branch and Bound exact algorithm for the Travelling Salesman Problem (TSP).

Features:
- Exact Branch and Bound search.
- MST-based admissible lower bound.
- Priority queue (best-first exploration).
- Time limit support.
- Optimality guarantee when the search completes.
"""

import time
import heapq
from itertools import count
from typing import Dict, List, Optional


def validate_distance_matrix(distance_matrix: list) -> int:
    """Validate the distance matrix and return its dimension."""

    if not isinstance(distance_matrix, list) or not distance_matrix:
        raise ValueError("La matrice des distances est vide ou invalide.")

    n = len(distance_matrix)

    for row in distance_matrix:
        if not isinstance(row, (list, tuple)) or len(row) != n:
            raise ValueError("La matrice doit être carrée.")

        for value in row:
            if not isinstance(value, (int, float)):
                raise ValueError("Les distances doivent être numériques.")

            if value < 0 or value == float("inf") or value != value:
                raise ValueError("Les distances doivent être positives et finies.")

    # Le MST utilisé comme borne suppose un problème symétrique.
    for i in range(n):
        for j in range(n):
            if abs(distance_matrix[i][j] - distance_matrix[j][i]) > 1e-9:
                raise ValueError("Cette version nécessite une matrice symétrique.")

    return n


def calculate_mst_lower_bound(
    distance_matrix: list,
    nodes: Optional[List[int]] = None
) -> float:
    """
    Calculate the Minimum Spanning Tree (MST) cost
    using Prim's algorithm.

    Nodes are represented by zero-based matrix indices.
    """

    n = len(distance_matrix)

    if nodes is None:
        nodes = list(range(n))

    if len(nodes) <= 1:
        return 0

    visited = {nodes[0]}
    total_weight = 0

    while len(visited) < len(nodes):

        best_distance = float("inf")
        best_node = None

        for u in visited:
            for v in nodes:

                if v not in visited:
                    distance = distance_matrix[u][v]

                    if distance < best_distance:
                        best_distance = distance
                        best_node = v

        if best_node is None:
            return float("inf")

        visited.add(best_node)
        total_weight += best_distance

    return total_weight


def calculate_reduced_lower_bound(
    distance_matrix: list,
    fixed_edges: list = None
) -> float:
    """
    Calculate a simple row/column reduction lower bound.

    This helper is provided for comparison.
    The main Branch and Bound algorithm uses the MST bound.
    """

    n = len(distance_matrix)

    if n <= 1:
        return 0

    reduced = [
        [float(value) for value in row]
        for row in distance_matrix
    ]

    for i in range(n):
        reduced[i][i] = float("inf")

    total_reduction = 0

    # Row reduction
    for i in range(n):
        minimum = min(reduced[i])

        if minimum != float("inf") and minimum > 0:
            total_reduction += minimum

            for j in range(n):
                if reduced[i][j] != float("inf"):
                    reduced[i][j] -= minimum

    # Column reduction
    for j in range(n):
        minimum = min(reduced[i][j] for i in range(n))

        if minimum != float("inf") and minimum > 0:
            total_reduction += minimum

            for i in range(n):
                if reduced[i][j] != float("inf"):
                    reduced[i][j] -= minimum

    return total_reduction


def calculate_lower_bound(
    distance_matrix: list,
    current_node: int,
    unvisited: List[int],
    cost_so_far: float,
    depot: int = 0
) -> float:
    """
    Calculate an admissible lower bound for a partial TSP route.

    Lower bound =
        cost already travelled
        + minimum edge from current node to an unvisited node
        + MST of unvisited nodes
        + minimum edge from an unvisited node to the depot.
    """

    if not unvisited:
        return cost_so_far + distance_matrix[current_node][depot]

    min_outgoing = min(
        distance_matrix[current_node][node]
        for node in unvisited
    )

    min_return = min(
        distance_matrix[node][depot]
        for node in unvisited
    )

    mst_cost = calculate_mst_lower_bound(
        distance_matrix,
        unvisited
    )

    return cost_so_far + min_outgoing + mst_cost + min_return


def branch_and_bound_tsp(
    distance_matrix: list,
    time_limit: float = None,
    random_seed: int = None
) -> Dict:
    """
    Solve the symmetric TSP using Branch and Bound.

    Args:
        distance_matrix: Symmetric distance matrix.
        time_limit: Maximum execution time in seconds.
        random_seed: Not used (algorithm is deterministic).

    Returns:
        Dictionary containing:
            best_route: Route using one-based matrix positions.
            best_distance: Total distance including return to depot.
            execution_time: Execution time in seconds.
            optimality_status: 'optimal' or 'time_limit'.
            completion_status: 'completed' or 'time_limit'.
    """

    start_time = time.perf_counter()

    n = validate_distance_matrix(distance_matrix)

    if time_limit is not None and time_limit <= 0:
        raise ValueError("time_limit doit être supérieur à zéro.")

    # Special case: one node
    if n == 1:
        return {
            "best_route": [1],
            "best_distance": 0,
            "execution_time": time.perf_counter() - start_time,
            "optimality_status": "optimal",
            "completion_status": "completed"
        }

    # Special case: two nodes
    if n == 2:
        distance = (
            distance_matrix[0][1]
            + distance_matrix[1][0]
        )

        return {
            "best_route": [1, 2],
            "best_distance": distance,
            "execution_time": time.perf_counter() - start_time,
            "optimality_status": "optimal",
            "completion_status": "completed"
        }

    # Initial upper bound: use the greedy algorithm.
    from python.greedy import solve_greedy

    greedy_result = solve_greedy(
        distance_matrix,
        depot_index=0
    )

    best_route = greedy_result["route"][:]
    best_distance = greedy_result["total_distance"]

    depot = 0

    # Bitmask representing visited nodes.
    initial_mask = 1 << depot

    # Priority queue:
    # (lower_bound, counter, current_node, visited_mask,
    #  cost_so_far, path)
    queue = []

    counter = count()

    initial_unvisited = list(range(1, n))

    initial_bound = calculate_lower_bound(
        distance_matrix,
        depot,
        initial_unvisited,
        0,
        depot
    )

    # If the lower bound is already equal to or greater
    # than the greedy solution, optimality is proven.
    if initial_bound >= best_distance:
        return {
            "best_route": best_route,
            "best_distance": best_distance,
            "execution_time": time.perf_counter() - start_time,
            "optimality_status": "optimal",
            "completion_status": "completed"
        }

    heapq.heappush(
        queue,
        (
            initial_bound,
            next(counter),
            depot,
            initial_mask,
            0,
            (depot,)
        )
    )

    time_limit_reached = False

    # Main Branch and Bound search.
    while queue:

        # Check execution time.
        if time_limit is not None:
            elapsed = time.perf_counter() - start_time

            if elapsed >= time_limit:
                time_limit_reached = True
                break

        (
            current_bound,
            _,
            current_node,
            visited_mask,
            cost_so_far,
            path
        ) = heapq.heappop(queue)

        # Prune this branch if it cannot improve
        # the current best solution.
        if current_bound >= best_distance:
            continue

        # Get unvisited nodes.
        unvisited = [
            node
            for node in range(n)
            if not (visited_mask & (1 << node))
        ]

        # All nodes visited: return to depot.
        if not unvisited:

            total_distance = (
                cost_so_far
                + distance_matrix[current_node][depot]
            )

            if total_distance < best_distance:
                best_distance = total_distance

                # Convert zero-based indices to one-based.
                best_route = [
                    node + 1 for node in path
                ]

            continue

        # Branch: try each unvisited node.
        for next_node in unvisited:

            new_cost = (
                cost_so_far
                + distance_matrix[current_node][next_node]
            )

            # Do not explore branches already worse
            # than the best known complete solution.
            if new_cost >= best_distance:
                continue

            new_mask = visited_mask | (1 << next_node)

            new_unvisited = [
                node
                for node in unvisited
                if node != next_node
            ]

            new_bound = calculate_lower_bound(
                distance_matrix,
                next_node,
                new_unvisited,
                new_cost,
                depot
            )

            # Lower bound pruning.
            if new_bound >= best_distance:
                continue

            new_path = path + (next_node,)

            heapq.heappush(
                queue,
                (
                    new_bound,
                    next(counter),
                    next_node,
                    new_mask,
                    new_cost,
                    new_path
                )
            )

    execution_time = time.perf_counter() - start_time

    if time_limit_reached:
        optimality_status = "time_limit"
        completion_status = "time_limit"
    else:
        optimality_status = "optimal"
        completion_status = "completed"

    return {
        "best_route": best_route,
        "best_distance": best_distance,
        "execution_time": execution_time,
        "optimality_status": optimality_status,
        "completion_status": completion_status
    }
