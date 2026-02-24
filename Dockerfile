FROM node:18-alpine

WORKDIR /app

# Install dependencies for native modules and tools
RUN apk add --no-cache \
    python3 \
    make \
    g++ \
    bash \
    jq \
    curl

# Copy package files
COPY package*.json ./

# Install main dependencies
RUN npm ci --only=production=false

# Copy main source
COPY tinyclaw.sh ./tinyclaw.sh
COPY src/ ./src/
COPY lib/ ./lib/
COPY scripts/ ./scripts/

# Build TypeScript
RUN npm run build

# Copy TinyOffice
COPY tinyoffice/ ./tinyoffice/
WORKDIR /app/tinyoffice
COPY tinyoffice/package*.json ./
RUN npm install

# Go back to app root
WORKDIR /app

# Create data directory
RUN mkdir -p /.tinyclaw

# Set environment
ENV NODE_ENV=production

# Expose ports for TinyOffice
EXPOSE 3000 3777

# Make startup script executable
RUN chmod +x ./scripts/railway-start.sh

# Run the startup script
CMD ["./scripts/railway-start.sh"]
