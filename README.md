# Metis

A C++ planning engine for agricultural robots, providing:

- Field graph representation
- Coverage path generation
- Global route optimization
- Extensible geometry and control models

## Design Goals

- Graph-based planning
- Planner-agnostic data model
- Frontend-friendly JSON I/O
- Robot-runtime independence

## Modules

- `field_map` – Nodes, edges, metadata
- `geometry` – Curves and serialization
- `coverage` – Coverage planning (Fields2Cover adapter)
- `routing` – Global route optimization

## Build

```bash
./Metis_Build.sh# MetisSandbox
