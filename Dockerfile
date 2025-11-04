FROM python:3.9-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    curl \
    gnupg \
    && rm -rf /var/lib/apt/lists/*

# Install Node.js (for building frontend)
RUN curl -fsSL https://deb.nodesource.com/setup_18.x | bash - \
    && apt-get update && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements and install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application files
COPY . .

# Build frontend (outputs to frontend/dist which Flask serves)
WORKDIR /app/frontend
RUN npm ci || npm install \
    && npm run build

# Back to app root
WORKDIR /app

# Expose port
EXPOSE 5000

# Run the application
CMD ["python", "app.py"]
