# Better Notion MCP - Optimized for AI Agents
# Multi-target Dockerfile: `:stdio` (default for clients) + `:http` (self-hosted daemon).
# See spec 2026-04-30-multi-mode-stdio-http-architecture.md.
# syntax=docker/dockerfile:1

# Use bun for dependency installation
FROM oven/bun:1-alpine@sha256:4de475389889577f346c636f956b42a5c31501b654664e9ae5726f94d7bb5349 AS deps

WORKDIR /app

# Copy package files
COPY package.json bun.lock ./

# Install dependencies
RUN bun install --frozen-lockfile

# Use Node.js for building (tsc + esbuild)
FROM node:24.15.0-alpine@sha256:d1b3b4da11eefd5941e7f0b9cf17783fc99d9c6fc34884a665f40a06dbdfc94f AS builder

WORKDIR /app

# Copy dependencies from deps stage
COPY --from=deps /app/node_modules ./node_modules

# Copy source code
COPY . .

# Build the package
RUN npx tsc -build && node scripts/build-cli.js

# Base runtime stage (shared by both targets)
FROM node:24.15.0-alpine@sha256:d1b3b4da11eefd5941e7f0b9cf17783fc99d9c6fc34884a665f40a06dbdfc94f AS base

LABEL org.opencontainers.image.source="https://github.com/user/notion-md-agent"
LABEL io.modelcontextprotocol.server.name="io.github.user/notion-md-agent"

# Copy built package from builder stage
COPY --from=builder /app/build /usr/local/lib/node_modules/@user/notion-md-agent/build
COPY --from=builder /app/bin /usr/local/lib/node_modules/@user/notion-md-agent/bin
COPY --from=builder /app/package.json /usr/local/lib/node_modules/@user/notion-md-agent/
COPY --from=builder /app/README.md /usr/local/lib/node_modules/@user/notion-md-agent/
COPY --from=builder /app/LICENSE /usr/local/lib/node_modules/@user/notion-md-agent/
COPY --from=builder /app/node_modules /usr/local/lib/node_modules/@user/notion-md-agent/node_modules

# Create symlink for CLI
RUN ln -s /usr/local/lib/node_modules/@user/notion-md-agent/bin/cli.mjs /usr/local/bin/notion-md-agent \
    && chmod +x /usr/local/lib/node_modules/@user/notion-md-agent/bin/cli.mjs

ENV NODE_ENV=production

USER node

# stdio target: direct MCP SDK StdioServerTransport (no daemon hop).
# Intended for `docker run --rm -i user/notion-md-agent:stdio` from MCP clients.
FROM base AS stdio
ENV MCP_TRANSPORT=stdio
ENTRYPOINT ["node", "/usr/local/lib/node_modules/@user/notion-md-agent/bin/cli.mjs"]

# http target: HTTP daemon (runLocalServer). Self-hosted deployment.
FROM base AS http
ENV MCP_TRANSPORT=http
ENV PORT=8080
EXPOSE 8080
ENTRYPOINT ["node", "/usr/local/lib/node_modules/@user/notion-md-agent/bin/cli.mjs"]
