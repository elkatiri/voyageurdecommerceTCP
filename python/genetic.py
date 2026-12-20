
"""
Genetic Algorithm metaheuristic for TSP.

Features:
- Initial population generation
- Fitness calculation
- Roulette wheel selection
- Order Crossover (OX)
- Swap mutation
- Elitism
- Best solution tracking
- Reproducible experiments
"""

import time
import random

from typing import Dict, List, Optional


def calculate_route_total_distance(
    route: List[int],
    distance_matrix: List[List[int]]
) -> int:
    """
    Calculate total route distance including return to depot.

    Route uses 1-based node indices.
    """

    if not route:
        return 0

    n = len(distance_matrix)

    if len(set(route)) != len(route):
        raise ValueError("Route contains duplicate nodes.")

    if any(node < 1 or node > n for node in route):
        raise ValueError("Route contains invalid nodes.")

    total_distance = 0

    for i in range(len(route)):

        current = route[i] - 1
        next_node = route[(i + 1) % len(route)] - 1

        total_distance += distance_matrix[current][next_node]

    return total_distance


def calculate_fitness(total_distance: int) -> float:
    """
    Calculate fitness as inverse of total distance.
    """

    if total_distance < 0:
        raise ValueError("Distance cannot be negative.")

    if total_distance == 0:
        return float("inf")

    return 1.0 / total_distance


def create_initial_population(
    pop_size: int,
    n_points: int,
    depot_index: int = 0,
    random_seed: Optional[int] = None
) -> List[List[int]]:
    """
    Generate random valid routes.

    Depot remains fixed at the first position.
    Routes use 1-based node indices.
    """

    if pop_size < 1:
        raise ValueError("Population size must be positive.")

    if n_points < 1:
        raise ValueError("Number of points must be positive.")

    if not 0 <= depot_index < n_points:
        raise ValueError("Invalid depot index.")

    rng = random.Random(random_seed)

    depot_node = depot_index + 1

    all_nodes = [
        node
        for node in range(1, n_points + 1)
        if node != depot_node
    ]

    population = []

    for _ in range(pop_size):

        remaining = all_nodes.copy()

        rng.shuffle(remaining)

        route = [depot_node] + remaining

        population.append(route)

    return population


def order_crossover(
    parent1: List[int],
    parent2: List[int],
    rng: Optional[random.Random] = None
) -> List[int]:
    """
    Order Crossover (OX).

    Keeps the depot fixed and creates a valid permutation.
    """

    if rng is None:
        rng = random.Random()

    n = len(parent1)

    if len(parent2) != n:
        raise ValueError("Parents must have the same length.")

    if n <= 2:
        return parent1.copy()

    if (
        len(set(parent1)) != n
        or len(set(parent2)) != n
        or set(parent1) != set(parent2)
    ):
        raise ValueError("Parents must be valid permutations.")

    if parent1[0] != parent2[0]:
        raise ValueError("Parents must have the same depot.")

    # Select crossover points among customer positions
    c1, c2 = sorted(
        rng.sample(range(1, n), 2)
    )

    child = [None] * n

    # Preserve depot
    child[0] = parent1[0]

    # Copy segment from parent 1
    child[c1:c2] = parent1[c1:c2]

    # Fill remaining positions using parent 2 order
    remaining_genes = [
        gene
        for gene in parent2[1:]
        if gene not in child
    ]

    gene_index = 0

    for position in range(1, n):

        if child[position] is None:

            child[position] = remaining_genes[gene_index]

            gene_index += 1

    return child


def swap_mutation(
    route: List[int],
    mutation_rate: float,
    rng: Optional[random.Random] = None
) -> List[int]:
    """
    Swap mutation.

    Depot is never modified.
    """

    if rng is None:
        rng = random.Random()

    if not 0 <= mutation_rate <= 1:
        raise ValueError(
            "Mutation rate must be between 0 and 1."
        )

    new_route = route.copy()

    n = len(new_route)

    if n <= 2:
        return new_route

    if rng.random() < mutation_rate:

        idx1, idx2 = rng.sample(
            range(1, n), 2
        )

        new_route[idx1], new_route[idx2] = (
            new_route[idx2],
            new_route[idx1]
        )

    return new_route


def select_parent(
    population: List[List[int]],
    distances: List[float],
    fitnesses: List[float],
    rng: Optional[random.Random] = None
) -> List[int]:
    """
    Roulette wheel selection.

    Better solutions have higher selection probability.
    """

    if rng is None:
        rng = random.Random()

    if not population:
        raise ValueError("Population cannot be empty.")

    # Handle zero-distance solutions
    if any(distance == 0 for distance in distances):
        zero_indices = [
            i for i, distance in enumerate(distances)
            if distance == 0
        ]

        return population[rng.choice(zero_indices)].copy()

    total_fitness = sum(fitnesses)

    if total_fitness <= 0 or not total_fitness < float("inf"):
        return rng.choice(population).copy()

    pick = rng.random() * total_fitness

    current = 0.0

    for i, fitness in enumerate(fitnesses):

        current += fitness

        if current >= pick:
            return population[i].copy()

    return population[-1].copy()


def genetic_algorithm(
    distance_matrix: List[List[int]],
    pop_size: int = 100,
    n_generations: int = 100,
    mutation_rate: float = 0.01,
    random_seed: Optional[int] = None,
    depot_index: int = 0,
    elite_ratio: float = 0.10
) -> Dict:
    """
    Solve TSP using a Genetic Algorithm.

    Returns:
        best_route
        best_distance
        execution_time
        fitness_history
        n_generations
    """

    start_time = time.perf_counter()

    # Validate matrix
    if not isinstance(distance_matrix, (list, tuple)):
        raise TypeError("Distance matrix must be a list.")

    n_points = len(distance_matrix)

    if n_points == 0:
        raise ValueError("Distance matrix cannot be empty.")

    for row in distance_matrix:

        if len(row) != n_points:
            raise ValueError("Distance matrix must be square.")

        for distance in row:

            if (
                not isinstance(distance, (int, float))
                or isinstance(distance, bool)
                or distance < 0
            ):
                raise ValueError("Invalid distance value.")

    if pop_size < 2:
        raise ValueError("Population size must be at least 2.")

    if n_generations < 1:
        raise ValueError("Generations must be positive.")

    if not 0 <= mutation_rate <= 1:
        raise ValueError("Invalid mutation rate.")

    if not 0 < elite_ratio <= 1:
        raise ValueError("Invalid elite ratio.")

    if not isinstance(depot_index, int) or isinstance(depot_index, bool) or not 0 <= depot_index < n_points:
        raise ValueError("Invalid depot index.")

    rng = random.Random(random_seed)

    # Generate initial population
    population = create_initial_population(
        pop_size,
        n_points,
        depot_index=depot_index,
        random_seed=random_seed
    )

    # Elitism
    num_elite = min(
        pop_size,
        max(1, int(pop_size * elite_ratio))
    )

    fitness_history = []

    best_route = None
    best_distance = float("inf")

    # Evolution loop
    for generation in range(n_generations):

        # Evaluate population
        distances = [
            calculate_route_total_distance(
                route,
                distance_matrix
            )
            for route in population
        ]

        fitnesses = [
            calculate_fitness(distance)
            for distance in distances
        ]

        # Sort population by distance
        sorted_indices = sorted(
            range(pop_size),
            key=lambda i: distances[i]
        )

        generation_best_index = sorted_indices[0]

        generation_best_distance = distances[
            generation_best_index
        ]

        generation_best_route = population[
            generation_best_index
        ].copy()

        # Track global best solution
        if generation_best_distance < best_distance:

            best_distance = generation_best_distance

            best_route = generation_best_route.copy()

        fitness_history.append(
            calculate_fitness(best_distance)
        )

        # Keep elite individuals
        elite_routes = [
            population[i].copy()
            for i in sorted_indices[:num_elite]
        ]

        new_population = elite_routes

        # Generate offspring
        while len(new_population) < pop_size:

            parent1 = select_parent(
                population,
                distances,
                fitnesses,
                rng
            )

            parent2 = select_parent(
                population,
                distances,
                fitnesses,
                rng
            )

            child = order_crossover(
                parent1,
                parent2,
                rng
            )

            child = swap_mutation(
                child,
                mutation_rate,
                rng
            )

            new_population.append(child)

        population = new_population

    # Final population evaluation
    final_distances = [
        calculate_route_total_distance(
            route,
            distance_matrix
        )
        for route in population
    ]

    final_best_index = min(
        range(pop_size),
        key=lambda i: final_distances[i]
    )

    if final_distances[final_best_index] < best_distance:

        best_distance = final_distances[final_best_index]

        best_route = population[final_best_index].copy()

    execution_time = (
        time.perf_counter() - start_time
    )

    return {
        "best_route": best_route,
        "best_distance": best_distance,
        "execution_time": execution_time,
        "fitness_history": fitness_history,
        "n_generations": n_generations
    }
