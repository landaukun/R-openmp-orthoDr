FROM rocker/r-ver:4.3.2

# System dependencies (build tools, OpenMP, X11/OpenGL, and Tcl/Tk for misc3d)
RUN apt-get update && apt-get install -y \
    build-essential \
    gfortran \
    libomp-dev \
    git \
    libgl1-mesa-dev \
    libglu1-mesa-dev \
    xorg-dev \
    libx11-dev \
    libxmu-dev \
    libxi-dev \
    libxrandr-dev \
    libxinerama-dev \
    libxcursor-dev \
    freeglut3-dev \
    tcl8.6 \
    tk8.6 \
    tcl8.6-dev \
    tk8.6-dev \
    && rm -rf /var/lib/apt/lists/*

# Enable OpenMP
ENV CFLAGS="-fopenmp"
ENV CXXFLAGS="-fopenmp"
ENV LDFLAGS="-fopenmp"

# Install CRAN deps needed by orthoDr (including misc3d and plot3D)
RUN R -e "install.packages(c('Rcpp','BH','misc3d','plot3D'), dependencies = TRUE, repos='https://cloud.r-project.org')"

# Install orthoDr (from source) and verify it loads
RUN R -e "install.packages('orthoDr', type = 'source', repos = 'https://cloud.r-project.org'); library(orthoDr)"

# Default shell
CMD ["R"]
