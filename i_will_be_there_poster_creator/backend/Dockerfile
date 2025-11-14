FROM node:20-bullseye-slim

WORKDIR /app

# Install minimal packages required by Puppeteer/Chromium
RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    ca-certificates \
    fonts-liberation \
    libx11-6 \
    libx11-xcb1 \
    libxcb1 \
    libxcomposite1 \
    libxcursor1 \
    libxdamage1 \
    libxext6 \
    libxfixes3 \
    libxi6 \
    libxrandr2 \
    libgbm1 \
    libnss3 \
    libatk1.0-0 \
    libatk-bridge2.0-0 \
    libgtk-3-0 \
    libasound2 \
    libpangocairo-1.0-0 \
    libpango-1.0-0 \
    libgdk-pixbuf2.0-0 \
  && rm -rf /var/lib/apt/lists/*

ENV NODE_ENV=production

# Install dependencies first to take advantage of layer caching
COPY package.json package-lock.json* ./
RUN npm install --production

# Copy the rest of the app
COPY . .

ENV PORT=4000
EXPOSE 4000

CMD ["node", "index.js"]
