
"""
Data loader for TSPLIB files.

Reads TSPLIB files and extracts node coordinates.
Supports EUC_2D distance calculations using TSPLIB rounding.
"""

import os
import re
import math
from typing import Dict, List, Tuple


def parse_tsp_file(file_path: str) -> Dict:
    """
    Parse a TSPLIB file and extract problem data.
    """

    if not os.path.isfile(file_path):
        raise FileNotFoundError(
            f"TSPLIB file not found: {file_path}"
        )

    with open(file_path, "r", encoding="utf-8") as file:
        content = file.read()

    # Extract problem name
    name_match = re.search(
        r"^NAME\s*:\s*(.+)$",
        content,
        re.MULTILINE | re.IGNORECASE
    )

    name = name_match.group(1).strip() if name_match else "unknown"

    # Extract dimension
    dim_match = re.search(
        r"^DIMENSION\s*:\s*(\d+)\s*$",
        content,
        re.MULTILINE | re.IGNORECASE
    )

    if not dim_match:
        raise ValueError("DIMENSION not found in TSPLIB file.")

    dimension = int(dim_match.group(1))

    if dimension <= 0:
        raise ValueError("DIMENSION must be positive.")

    # Extract distance type
    weight_match = re.search(
        r"^EDGE_WEIGHT_TYPE\s*:\s*(\S+)",
        content,
        re.MULTILINE | re.IGNORECASE
    )

    edge_weight_type = (
        weight_match.group(1).upper()
        if weight_match
        else "EUC_2D"
    )

    if edge_weight_type != "EUC_2D":
        raise ValueError(
            f"Unsupported EDGE_WEIGHT_TYPE: {edge_weight_type}. "
            "Only EUC_2D is supported."
        )

    # Extract coordinates
    node_coord_section = {}
    in_coord_section = False

    for line in content.splitlines():

        line = line.strip()

        if not line:
            continue

        if line.upper() == "NODE_COORD_SECTION":
            in_coord_section = True
            continue

        if line.upper() in ("EOF", "DISPLAY_DATA_SECTION"):
            if in_coord_section:
                break

        if in_coord_section:

            parts = line.split()

            if len(parts) < 3:
                raise ValueError(
                    f"Invalid coordinate line: {line}"
                )

            try:
                node_id = int(parts[0])
                x = float(parts[1])
                y = float(parts[2])

            except ValueError:
                raise ValueError(
                    f"Invalid coordinate values: {line}"
                )

            if node_id in node_coord_section:
                raise ValueError(
                    f"Duplicate node ID: {node_id}"
                )

            if not math.isfinite(x) or not math.isfinite(y):
                raise ValueError(
                    f"Invalid coordinates for node {node_id}"
                )

            node_coord_section[node_id] = (x, y)

    # Validate coordinates
    if not node_coord_section:
        raise ValueError(
            "No node coordinates found in TSPLIB file."
        )

    if len(node_coord_section) != dimension:
        raise ValueError(
            f"Dimension mismatch: expected {dimension} nodes, "
            f"found {len(node_coord_section)}."
        )

    return {
        "name": name,
        "dimension": dimension,
        "node_coord_section": node_coord_section,
        "edge_weight_type": edge_weight_type,
        "success": True
    }


def calculate_euc_2d_distance(
    x1: float,
    y1: float,
    x2: float,
    y2: float
) -> int:
    """
    Calculate TSPLIB EUC_2D distance.

    TSPLIB rounding:
    floor(distance + 0.5)
    """

    dx = x1 - x2
    dy = y1 - y2

    distance = math.sqrt(dx ** 2 + dy ** 2)

    return math.floor(distance + 0.5)


def build_distance_matrix(
    coord_section: Dict
) -> List[List[int]]:
    """
    Build a symmetric distance matrix.

    Matrix indices are zero-based.
    Nodes are ordered by their original node IDs.
    """

    if not coord_section:
        raise ValueError("Coordinate section is empty.")

    nodes = sorted(coord_section.keys())

    n = len(nodes)

    matrix = [[0 for _ in range(n)] for _ in range(n)]

    for i in range(n):

        x1, y1 = coord_section[nodes[i]]

        for j in range(i + 1, n):

            x2, y2 = coord_section[nodes[j]]

            distance = calculate_euc_2d_distance(
                x1, y1, x2, y2
            )

            matrix[i][j] = distance
            matrix[j][i] = distance

    return matrix


def calculate_route_total_distance(
    route: List[int],
    distance_matrix: List[List[int]]
) -> int:
    """
    Calculate route distance including return to depot.

    Route indices are one-based matrix positions.

    Example:
    [1, 2, 3] means 0 -> 1 -> 2 -> 0.
    """

    if not route:
        return 0

    n = len(distance_matrix)

    if any(
        not isinstance(node, int) or isinstance(node, bool)
        for node in route
    ):
        raise ValueError("Route must contain integer node indices.")

    if any(node < 1 or node > n for node in route):
        raise ValueError("Route contains invalid node indices.")

    if len(set(route)) != len(route):
        raise ValueError("Route contains duplicate nodes.")

    total = 0

    for i in range(len(route)):

        from_node = route[i] - 1
        to_node = route[(i + 1) % len(route)] - 1

        total += distance_matrix[from_node][to_node]

    return total


def get_depot_node(coord_section: Dict) -> int:
    """
    Return the smallest original node ID as depot.
    """

    if not coord_section:
        raise ValueError("Coordinate section is empty.")

    return min(coord_section.keys())


def validate_route(
    route: List[int],
    num_points: int
) -> bool:
    """
    Validate a route containing all matrix positions
    from 1 to num_points exactly once.
    """

    if not isinstance(route, (list, tuple)):
        return False

    if len(route) != num_points:
        return False

    if any(
        not isinstance(node, int) or isinstance(node, bool)
        for node in route
    ):
        return False

    expected = set(range(1, num_points + 1))

    return set(route) == expected
