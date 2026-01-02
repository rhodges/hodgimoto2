# Stage 1: Base build stage
FROM python:3.13-slim AS builder
 
# Create the app directory
RUN mkdir /usr/local/apps
 
# Set the working directory
WORKDIR /usr/local/apps
 
# Set environment variables to optimize Python
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1 
 
# Upgrade pip and install dependencies
RUN pip install --upgrade pip 
 
# Copy the requirements file first (better caching)
COPY requirements.txt /usr/local/apps/
 
# Install Python dependencies
RUN apt-get update && apt-get install -y build-essential gdal-bin=3.10.3+dfsg-1 libgdal-dev=3.10.3+dfsg-1
RUN pip install --no-cache-dir -r requirements.txt
 
# Stage 2: Production stage
FROM python:3.13-slim
 
RUN useradd -m -r appuser && \
   mkdir /usr/local/apps && \
   chown -R appuser /usr/local/apps
 
# Copy the Python dependencies from the builder stage
COPY --from=builder /usr/local/lib/python3.13/site-packages/ /usr/local/lib/python3.13/site-packages/
COPY --from=builder /usr/local/bin/ /usr/local/bin/

RUN apt-get update && apt-get install -y gdal-bin=3.10.3+dfsg-1 libgdal-dev=3.10.3+dfsg-1
 
# Set the working directory
WORKDIR /usr/local/apps
 
# Copy application code
COPY --chown=appuser:appuser . .
 
# Set environment variables to optimize Python
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1 
 
# Switch to non-root user
USER appuser
 
# Expose the application port
EXPOSE 8000 
 
# Start the application using Gunicorn
# RUN python manage.py migrate
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "3", "hodgimoto.wsgi:application"]