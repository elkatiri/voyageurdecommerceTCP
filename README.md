# Delivery Optimization — Projet de Recherche Opérationnelle

Ce projet implémente une solution complète pour le Problème du Voyageur de Commerce (TSP - Traveling Salesman Problem) appliquée à l'optimisation de tournées de livraison. Il utilise une architecture hybride combinant **Python** pour la partie algorithmique haute performance et **R Shiny** pour l'interface utilisateur interactive.

## 1. Définition du Problème

Le problème consiste à trouver l'itinéraire optimal pour un livreur qui doit :
- Partir d'un dépôt central.
- Visiter un ensemble de clients exactement une fois.
- Revenir au dépôt.
- Minimiser la distance totale parcourue.

### Formulation Mathématique
Soit un graphe complet $G = (V, E)$ où $V$ est l'ensemble des points et $d(i,j)$ la distance entre deux points.
L'objectif est de minimiser :
$$f(S) = \sum_{i=0}^{n-1} d(S_i, S_{i+1}) + d(S_n, S_0)$$
où $S$ est une permutation des sommets.

## 2. Algorithmes Implémentés

Le projet compare trois approches fondamentales :

1.  **Exact : Branch and Bound**
    - Explore l'espace des solutions en utilisant des bornes inférieures (réduction de matrice) pour élaguer les branches non optimales.
    - Garantit la solution optimale mais est coûteux en temps de calcul sur de grandes instances.
2.  **Heuristique : Glouton (Plus Proche Voisin)**
    - Construit une solution en choisissant itérativement le client le plus proche non visité.
    - Très rapide (presque instantané) mais ne garantit pas l'optimalité.
3.  **Métaheuristique : Algorithme Génétique**
    - Approche stochastique inspirée de l'évolution naturelle.
    - Utilise des opérateurs de sélection (roulette), croisement (Order Crossover - OX) et mutation (Swap).
    - Offre un excellent compromis entre temps de calcul et qualité de solution sur les grandes instances.

## 3. Jeux de Données

Nous utilisons des instances standards de la bibliothèque **TSPLIB** :
- **EIL51** : 51 points (complexité moyenne).
- **PR226** : 226 points (grande échelle).

*Note : Les distances sont calculées selon la norme EUC_2D de TSPLIB avec l'arrondi entier standard.*

## 4. Architecture du Projet

```text
Delivery_Optimization/
├── python/               # Cœur algorithmique en Python
│   ├── data_loader.py    # Lecture des fichiers .tsp
│   ├── distance.py       # Calculs de matrices et distances
│   ├── branch_bound.py   # Algorithme exact
│   ├── greedy.py         # Heuristique gloutonne
│   ├── genetic.py        # Métaheuristique génétique
│   └── evaluation.py     # Interface unifiée et exports
├── R/                    # Interface Shiny
│   ├── ui.R              # Design de l'interface (Bootstrap 5)
│   └── server.R          # Logique R et intégration Reticulate
├── datasets/             # Instances TSPLIB
├── results/              # Logs des expériences en CSV
├── app.R                 # Point d'entrée de l'application
└── requirements.txt      # Dépendances Python
```

## 5. Installation et Lancement

### Prérequis
- Python 3.8+
- R 4.0+
- Environnement virtuel Python configuré dans `.venv`

### Installation des dépendances
**Python :**
```bash
pip install -r requirements.txt
```

**R :**
Installez les packages suivants dans R :
```r
install.packages(c("shiny", "reticulate", "ggplot2", "DT", "leaflet", "bslib", "shinyjs"))
```

### Lancement de l'application
Exécutez la commande suivante à la racine du projet :
```bash
Rscript app.R
```
Ou ouvrez `app.R` dans RStudio et cliquez sur "Run App".

## 6. Évaluation Expérimentale
L'application permet de comparer directement les algorithmes sur :
- La distance totale obtenue.
- Le temps d'exécution.
- La convergence de l'algorithme génétique.
- La preuve d'optimalité du Branch and Bound.

## 7. Limitations et Conclusions
- Le Branch and Bound est limité par la mémoire et le temps sur l'instance PR226.
- L'algorithme génétique nécessite un réglage fin des paramètres (mutation, population) pour atteindre les meilleurs résultats sur PR226.
- Le glouton sert de "baseline" robuste et rapide pour toute comparaison.

---
*Projet réalisé dans un cadre académique pour l'optimisation logistique.*
