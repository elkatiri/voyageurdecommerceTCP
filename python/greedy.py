
"""
Greedy / Nearest Neighbor heuristic for TSP.

Starts from the depot and repeatedly visits
the nearest unvisited node.

Provides a fast approximate solution.
"""

import time
from typing import Dict, List


def solve_greedy(
    distance_matrix: List[List[int]],
    depot_index: int = 0
) -> Dict:
    """
    Solve TSP using the Nearest Neighbor heuristic.

    Steps:
    1. Start from the depot.
    2. Find the nearest unvisited node.
    3. Visit that node.
    4. Repeat until all nodes are visited.
    5. Return to the depot.

    Args:
        distance_matrix: Symmetric distance matrix.
        depot_index: Zero-based index of the depot.

    Returns:
        Dictionary containing:
            - route: Route with 1-based node indices.
            - total_distance: Total tour distance.
            - execution_time: Execution time in seconds.
    """

    start_time = time.perf_counter()

    # Validate matrix
    if not isinstance(distance_matrix, list):
        raise TypeError("Distance matrix must be a list.")

    n = len(distance_matrix)

    if n == 0:
        raise ValueError("Distance matrix cannot be empty.")

    # Check matrix dimensions and values
    for row in distance_matrix:

        if not isinstance(row, (list, tuple)):
            raise ValueError("Invalid distance matrix row.")

        if len(row) != n:
            raise ValueError(
                "Distance matrix must be square."
            )

        for distance in row:

            if (
                not isinstance(distance, (int, float))
                or isinstance(distance, bool)
                or distance < 0
            ):
                raise ValueError(
                    "Distances must be non-negative numbers."
                )

    # Validate depot
    if (
        not isinstance(depot_index, int)
        or isinstance(depot_index, bool)
        or not 0 <= depot_index < n
    ):
        raise ValueError(
            "Invalid depot index."
        )

    # Start from depot
    route = [depot_index + 1]

    visited = {depot_index}

    current_node = depot_index

    # Nearest Neighbor algorithm
    while len(visited) < n:

        best_next = None
        best_distance = float("inf")

        # Search nearest unvisited node
        for next_node in range(n):

            if next_node not in visited:

                distance = distance_matrix[
                    current_node
                ][next_node]

                if distance < best_distance:
                    best_distance = distance
                    best_next = next_node

        # Visit selected node
        if best_next is None:
            raise RuntimeError(
                "Unable to find an unvisited node."
            )

        visited.add(best_next)

        route.append(best_next + 1)

        current_node = best_next

    # Calculate total distance including return to depot
    total_distance = 0

    for i in range(len(route)):

        from_node = route[i] - 1

        to_node = route[
            (i + 1) % len(route)
        ] - 1

        total_distance += distance_matrix[
            from_node
        ][to_node]

    execution_time = (
        time.perf_counter() - start_time
    )

    return {
        "route": route,
        "total_distance": total_distance,
        "execution_time": execution_time
    }
