"""
Distance matrix and route distance calculations for TSP.

Provides functions to create distance matrices from node coordinates
and calculate total route distances including return to depot.
"""

from typing import List


def build_distance_matrix(coord_section: dict) -> list:
    """
    Build a symmetric distance matrix from node coordinates using EUC_2D.

    The distance matrix uses TSPLIB EUC_2D rounding:
    d(i,j) = round(sqrt((xi-xj)^2 + (yi-yj)^2))

    Args:
        coord_section: Dictionary mapping node_id -> (x, y) coordinates

    Returns:
        2D list (matrix) of integer distances. Matrix[i][j] is the distance
        between node (i+1) and node (j+1). The matrix is symmetric.
    """
    import math

    nodes = sorted(coord_section.keys())
    n = len(nodes)

    # Initialize n x n matrix with zeros
    matrix = [[0] * n for _ in range(n)]

    # Fill upper triangle and mirror to lower triangle
    for i in range(n):
        for j in range(i + 1, n):
            x1, y1 = coord_section[nodes[i]]
            x2, y2 = coord_section[nodes[j]]
            dx = x1 - x2
            dy = y1 - y2
            # Euclidean distance rounded to nearest integer (TSPLIB EUC_2D)
            dist = round(math.sqrt(dx ** 2 + dy ** 2))
            matrix[i][j] = dist
            matrix[j][i] = dist  # Symmetric matrix for EUC_2D

    return matrix


def calculate_route_distance(route: list, distance_matrix: list) -> int:
    """
    Calculate the total distance of a route including return to depot.

    For a route [S0, S1, ..., Sn], computes:
    d(S0,S1) + d(S1,S2) + ... + d(Sn,S0)

    Args:
        route: List of node indices (1-indexed) representing the visiting order
        distance_matrix: 2D list of distances as returned by build_distance_matrix

    Returns:
        Total integer distance of the complete circuit (depot-to-first + inter-point
        + last-to-depot)
    """
    if not route:
        return 0

    total = 0
    n = len(route)

    for i in range(n):
        from_idx = route[i] - 1       # Convert 1-indexed to 0-indexed
        to_idx = route[(i + 1) % n] - 1  # Next node, wrap around for return
        total += distance_matrix[from_idx][to_idx]

    return total