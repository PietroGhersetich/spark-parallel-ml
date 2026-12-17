# Massively Parallel Machine Learning with Apache Spark

This repository contains the distributed machine learning implementations and experimental studies developed for the **Massively Parallel Machine Learning (MPML)** course at **Universidad Politécnica de Madrid (UPM)** (A.Y. 2026/2027).

Built strictly on low-level **Apache Spark (PySpark RDD)** MapReduce primitives (without Spark DataFrames or MLlib), the repository covers two end-to-end projects on large-scale datasets: a distributed **L2-regularized Logistic Regression** classifier for botnet traffic detection and a **Serial vs. Parallel K-Means** clustering pipeline on augmented MNIST handwritten digits, packaged with a cross-architecture Docker environment (`x86_64` and Apple Silicon `arm64`).

Detailed experimental analyses, plots, and benchmark results are available in the [Botnet Classifier Report](01_botnet_classifier/report/botnet_classifier_report.pdf) ([Presentation Slides](01_botnet_classifier/slides/botnet_classifier_slides.pdf)) and the [K-Means Clustering Report](02_kmeans_clustering/report/kmeans_clustering_report.pdf).

---

## Overview

Both assignments implement core machine learning algorithms from scratch in a distributed MapReduce paradigm, focusing on minimizing full-dataset scans, avoiding driver memory bottlenecks, and evaluating parallel scalability across worker counts, RDD partition layouts, caching strategies, and NumPy vectorization.

| Assignment | Task & Algorithm | Dataset | Deliverables |
| :--- | :--- | :--- | :--- |
| **01. Botnet Classifier** | Supervised binary classification (L2-regularized Logistic Regression, Batch GD & 10-fold CV) | `botnet_tot_syn_l.csv` (1,000,000 rows, 11 features) | [Notebooks](01_botnet_classifier/), [Report](01_botnet_classifier/report/botnet_classifier_report.pdf), [Slides](01_botnet_classifier/slides/botnet_classifier_slides.pdf) |
| **02. K-Means Clustering** | Unsupervised clustering (Serial Pandas/NumPy vs. Distributed Spark RDD K-Means) | `mnist_0.5M.csv` (500,000 rows, 784 pixels) | [Notebooks](02_kmeans_clustering/), [Report](02_kmeans_clustering/report/kmeans_clustering_report.pdf) |

---

## Project 1: Parallel Logistic Regression for Botnet Detection

Implements a distributed binary classifier on `botnet_tot_syn_l.csv` (1,000,000 labeled network traffic records with 11 continuous features), constrained to a strict six-primitive PySpark RDD whitelist (`textFile`, `count`, `map`, `flatMap`, `reduce`, and `reduceByKey`, with no `filter`, `randomSplit`, DataFrames, or MLlib):

1. **Parallel Logistic Regression (`01_parallel_logistic_regression.ipynb`)**: C-level CSV parsing via `np.fromstring`, single-pass distributed feature standardization (zero mean and unit variance), fused `map().reduce()` Batch Gradient Descent with L2 regularization, and distributed accuracy evaluation.
2. **10-Fold Cross-Validation (`02_cross_validation.ipynb`)**: Reads and standardizes the dataset from disk only once, persists randomized fold assignments (`cache()`) to avoid fold leakage, and splits train/test folds via `flatMap`.
3. **Scalability & Performance Experiments (`03_experiments.ipynb`)**: Evaluates hyperparameter sensitivity (learning rate and L2 regularization), worker and partition scaling, RDD caching strategies (`raw_rdd` vs. `norm_rdd`), and independent worker and partition sweeps. Full results and plots are documented in the [Botnet Classifier Report](01_botnet_classifier/report/botnet_classifier_report.pdf).

---

## Project 2: Serial & Parallel K-Means Clustering on MNIST

Implements and compares sequential and distributed **K-Means clustering** on `mnist_0.5M.csv` (500,000 augmented 28x28 grayscale digit images, with the `label` column excluded):

1. **Serial K-Means (`01_serialized_kmeans.ipynb`)**: Sequential Pandas/NumPy baseline with loop-based Euclidean distance assignment, uniform centroid initialization over `[0, 255]`, random empty-cluster reinitialization, and centroid digit visualization.
2. **Parallel K-Means (`02_parallel_kmeans.ipynb`)**: Distributed PySpark RDD implementation using `uint8` C-level CSV parsing and in-memory `cache()`, per-iteration `sc.broadcast(centroids)`, 2D NumPy vectorized distance assignment (`np.einsum`), map-side `float64` centroid aggregation via `map`, `reduceByKey`, and `mapValues` (collecting at most `K` centroids on the driver), and driver-safe Bernoulli-sampled empty-cluster reinitialization.
3. **Scalability & Vectorization Experiments (`03_experiments.ipynb`)**: Benchmarks end-to-end Spark scaling against the serial baseline (`K = 10`) and isolates the impact of 2D NumPy vectorization versus loop-based assignment across `K = 5, 10, 15, 20, 25`. Full results and curves are documented in the [K-Means Clustering Report](02_kmeans_clustering/report/kmeans_clustering_report.pdf).

---

## Tech Stack

- **Distributed Computing**: **Apache Spark 3.5.5** (`PySpark` RDD API, `findspark`)
- **Numerical Computing & Data Processing**: **Python 3.10**, **NumPy 2.2.1**, **Pandas 2.2.3**
- **Visualization & Experimentation**: **Matplotlib 3.10.0**, **Jupyter Notebook 7.2.2**
- **Containerization**: **Docker** & **Docker Compose** (Ubuntu 22.04 + OpenJDK 11, multi-arch `x86_64` and Apple Silicon `arm64`)

---

## Getting Started

### Prerequisites

- **Docker Desktop** *(recommended)*, or
- **Java 11 (OpenJDK)** and **Python 3.10+** for local execution without Docker

### 1. Add the Datasets

Raw CSV datasets are excluded from version control due to file size limits. Place them in their respective `data/` folders before running the notebooks:

- **Assignment 1**: `01_botnet_classifier/data/botnet_tot_syn_l.csv`
- **Assignment 2**: `02_kmeans_clustering/data/mnist_0.5M.csv`

### 2. Run with Docker (Recommended)

Launch the preconfigured Spark + Jupyter container (automatically selects `Dockerfile_mac` on Apple Silicon or `Dockerfile` on `x86_64`):

```bash
./start_docker.sh
```

Alternatively, using Docker Compose:

```bash
docker compose up -d
```

Open Jupyter Notebook in your browser (or connect an IDE kernel) at `http://127.0.0.1:8888/?token=spark`.

### 3. Local Setup (Without Docker)

Ensure Java 11 is active (`java -version`), then install dependencies in a virtual environment:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r docker/requirements.txt
jupyter notebook
```

---

## Repository Structure

```text
.
├── 01_botnet_classifier/                             # Assignment 1: Distributed Logistic Regression
│   ├── 01_parallel_logistic_regression.ipynb         # MapReduce RDD classifier implementation
│   ├── 02_cross_validation.ipynb                     # Single-disk-read 10-fold Cross-Validation
│   ├── 03_experiments.ipynb                          # Hyperparameter, scalability, caching & partitioning experiments
│   ├── data/                                         # Local folder for botnet_tot_syn_l.csv (ignored by Git)
│   ├── report/
│   │   └── botnet_classifier_report.pdf              # Technical report
│   ├── results/                                      # Generated experiment plots
│   └── slides/
│       └── botnet_classifier_slides.pdf              # Project presentation slides
├── 02_kmeans_clustering/                             # Assignment 2: Serial & Parallel K-Means Clustering
│   ├── 01_serialized_kmeans.ipynb                    # Serial K-Means baseline (Pandas/NumPy)
│   ├── 02_parallel_kmeans.ipynb                      # Distributed PySpark RDD K-Means
│   ├── 03_experiments.ipynb                          # Scalability and NumPy vectorization experiments
│   ├── data/                                         # Local folder for mnist_0.5M.csv (ignored by Git)
│   ├── report/
│   │   └── kmeans_clustering_report.pdf              # Technical report
│   └── results/                                      # Generated experiment and centroid plots
├── docker/                                           # Multi-architecture Spark + Jupyter Docker setup
│   ├── Dockerfile                                    # Linux / Windows / Intel x86_64 image
│   ├── Dockerfile_mac                                # Apple Silicon ARM64 image
│   ├── entrypoint.sh                                 # Container startup script
│   └── requirements.txt                              # Pinned Python dependencies
├── docker-compose.yml                                # Docker Compose service definition
├── start_docker.sh                                   # Auto-arch detection launcher script
├── .gitignore                                        # Excludes raw datasets, Spark logs & checkpoints
├── LICENSE                                           # MIT License
└── README.md                                         # Project documentation
```

---

## Team

- **Andrea Brugnera** ([@Brugni24](https://github.com/Brugni24))
- **Pietro Ghersetich** ([@PietroGhersetich](https://github.com/PietroGhersetich))

*Universidad Politécnica de Madrid, Massively Parallel Machine Learning (A.Y. 2026/2027)*
