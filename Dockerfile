# Use an official Python runtime as a parent image
FROM python:3.13-slim-bookworm

# The installer requires curl and certificates to download the release archive
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates

# Download the latest uv installer
ADD https://astral.sh/uv/install.sh /uv-installer.sh

# Run the installer then remove it
RUN sh /uv-installer.sh && rm /uv-installer.sh

# Ensure the installed binary is on the PATH
ENV PATH="/root/.local/bin/:$PATH"

# Force uv to use Python 3.13
ENV UV_PYTHON=3.13

# Set the working directory
WORKDIR /code

# Copy the pyproject.toml, uv.lock, and python version files
COPY pyproject.toml uv.lock .python-version /code/

# Install dependencies using uv
RUN uv sync --frozen

# Download spaCy English model
RUN uv run python -m spacy download en_core_web_lg

# Copy the application code
COPY ./app /code/app
COPY main.py /code/

# Command to run the application
CMD ["uv", "run", "fastapi", "run", "main.py", "--port", "80"]