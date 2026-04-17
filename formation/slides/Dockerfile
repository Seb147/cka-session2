FROM node:24-alpine

WORKDIR /slidev

# Install dependencies first (for better caching)
COPY package.json ./
RUN npm install

# Copy slide content
COPY . ./slides/

# Slidev configuration
ENV CHOKIDAR_USEPOLLING=true
ENV SLIDEV_BASE=${SLIDEV_BASE:-/slides/}

EXPOSE 3030

# Run slidev in dev mode with base path
CMD ["npx", "slidev", "slides/slides.md", "--remote", "--port", "3030"]
