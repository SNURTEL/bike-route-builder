# Bike Route Builder

![alt text](.img/image.png)

![alt text](.img/image-2.png)

## What this repository is

A server-side application for generating multi-day bicycle itineraries using a routable topology derived from OpenStreetMap. The service couples a PostGIS backend with a Python orchestration layer and a lightweight Streamlit front end used for visualization and interaction.

- OpenStreetMap data is pre-fetched from geofabrik.de to PostgreSQL 17 with PostGit and pgRouting, routable topology is built and indexes are created 
- Routing queries are executed inside the database using `pgr_bdastar` and post-processed in Python.
- Overpass API is queried for points of interest and accommodations.
- Web frontend presents the route along with some stats

## Routing algorithm

- Core algorithm: bidirectional A* implemented via pgRouting (`pgr_bdastar`). It computes an (approximate) least-cost path between two graph vertices taking bike type and road conditions into account.
- Inputs to the DB routine: an SQL expression yielding edges with forward/backward costs, source vertex id, target vertex id, and a heuristic function.
- Heuristic: Euclidean straight-line distance in geographic degrees (implemented as $h(P) = sqrt(lat^2 + lon^2)$).
- Edge costs: computed at query time as length × penalty, where penalty is selected per bike type and road (penalties tuned experimentally). One-way restrictions are encoded by negating the reverse cost.
- Data pruning: edges are preselected by a two-stage spatial filter to keep pgRouting input small and fast:
  1. Bounding box (MBB) around endpoints expanded by an adaptive margin $m(d)$ where $d =$ end-to-end distance (degrees):
     $m = min(max(4.3 - 4/(1 + e^{-3.5 d + 1}), 0.5 d), 3 d)$ → relative margin reduced with end-to-end distance, upper and lower bounds
  2. Numeric distance-to-segment check computed with application-provided coefficients (not PostGIS predicates) to avoid expensive geometry evaluation at scale.
- Parallelisation: when planning routes through multiple ordered waypoints, pairwise route computations are dispatched in parallel as independent DB queries; results are concatenated and returned as GeoJSON together with per-road-type aggregates.

## Performance notes

- Importing a full-country topology is resource intensive (recommended ≥32 GB RAM). Fully populated tables induce occasional sequential scans; index choices and pre-filtering mitigate, but tuning may be required for large queries.
- The distance-to-segment predicate was implemented numerically (using stored numeric centre coordinates) because native spatial predicates were a performance bottleneck for long routes.

---

Minimal operational commands: `just setup`, `just download-data`, `docker compose up --build -d`.

