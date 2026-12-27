# Use an official Node.js LTS image
FROM node:24-alpine

# Create app directory inside the container
WORKDIR /app

# Copy package files first (for better layer caching)
COPY package.json package-lock.json ./

# Install dependencies
RUN npm ci

# Copy the rest of your app
COPY . .

# Expose the port your app runs on (change if needed)
# EXPOSE 3000

# Start the app
CMD ["node", "server.js"]

