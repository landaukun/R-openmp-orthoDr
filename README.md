# orthoDr OpenMP Docker Example

This repository provides a minimal, reproducible example of using the R package **orthoDr** with OpenMP-enabled computations inside a Docker container, and comparing runtimes for different `OMP_NUM_THREADS` settings.

The script [orthoDr_openmp_example.R](orthoDr_openmp_example.R) generates a small regression problem, fits an `orthoDr_reg` model with different thread counts, and prints elapsed times and the estimated direction vector.

## Prerequisites

- Docker (tested with Docker Engine compatible with Compose file format 3.9)
- Docker Compose (`docker compose` or `docker-compose`)

You do **not** need a local R/orthoDr installation when using the Docker workflow.

## Quick start (Docker)

From the root of the repository:

```bash
# Build the image
docker compose build

# Run the example
docker compose up
```

This will:

- Build an image based on `rocker/r-ver:4.3.2` with the needed system and R dependencies.
- Mount the current directory into `/project` in the container.
- Run `Rscript orthoDr_openmp_example.R` inside the container.

You should see output similar to:

- The detected `OMP_NUM_THREADS` value inside the container.
- Timings for each entry in the `thread_settings` vector (default: `1` and `4`).
- The first column of the estimated direction matrix `B` from the final fit.

To stop the container, use `Ctrl+C` in the terminal where `docker compose up` is running.

## Controlling OpenMP threads

Two knobs control parallelism in this example:

1. **Environment variable in Docker Compose**  
   In [docker-compose.yml](docker-compose.yml) the service defines:
   
   ```yaml
   environment:
     - OMP_NUM_THREADS=4
   ```
   
   Change this value to adjust the global OpenMP thread count inside the container.

2. **`ncore` argument in `orthoDr_reg`**  
   In [orthoDr_openmp_example.R](orthoDr_openmp_example.R) the vector
   
   ```r
   thread_settings <- c(1L, 4L)
   ```
   
   is iterated over, and each value is passed both to `Sys.setenv(OMP_NUM_THREADS = ...)` and to the `ncore` argument of `orthoDr_reg`.  
   You can edit `thread_settings` to test different levels of parallelism (e.g. `c(1L, 2L, 4L, 8L)`).

## Running interactively in the container

If you want an interactive R session in the same environment:

```bash
# Start an interactive R session in the container
docker compose run --rm orthodr R
```

From there you can, for example:

```r
source("orthoDr_openmp_example.R")
```

## Running the script directly (without Docker)

If you already have a suitable R environment locally (e.g. R 4.3 with OpenMP-enabled BLAS and the required packages), you can run the script directly:

1. Install the necessary R packages (at least): `Rcpp`, `BH`, `misc3d`, `plot3D`, and `orthoDr`.
2. From the project root, execute:

```bash
Rscript orthoDr_openmp_example.R
```

or, from an R session:

```r
source("orthoDr_openmp_example.R")
```

The output should closely match what you see when running via Docker.
