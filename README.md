# notion-md-agent

Markdown-first Notion API server with 10 composite tools for AI agents

## motivation

Most Notion API wrappers force you to think in blocks and JSON. When building AI agents, you want to read and write pages as markdown. This server sits between your agent and Notion, handling the translation. It provides high-level operations (create page with template, search and update, append to database) so your agent can work with natural markdown instead of wrestling with block arrays and property types.

## architecture

```mermaid
graph LR
    A[AI Agent] -->|markdown + tool calls| B[notion-md-agent]
    B -->|block operations| C[Notion API]
    B -->|markdown conversion| D[notion-to-md]
    C -->|JSON responses| B
    B -->|markdown responses| A
    
    subgraph "10 Composite Tools"
        E[search_pages]
        F[create_page]
        G[update_page]
        H[append_content]
        I[query_database]
        J[create_database_entry]
    end
```

## getting started

### install

```
npm install -g notion-md-agent
```

### quickstart

```typescript
import { NotionMdAgent } from 'notion-md-agent';

const agent = new NotionMdAgent({
  notionToken: process.env.NOTION_TOKEN,
  port: 3000
});

// Start server
await agent.start();

// Use from AI agent
const result = await fetch('http://localhost:3000/tools/create_page', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    parent_id: 'page-id-here',
    title: 'Meeting Notes',
    content: '# Discussion\n\n- Point 1\n- Point 2'
  })
});

// Returns: { page_id: '...', url: '...' }
```

## how it works

The server exposes 10 tools designed for common agent workflows. Each tool accepts markdown and simple parameters, then orchestrates multiple Notion API calls internally. For example, `update_page` fetches the current blocks, diffs your markdown changes, and applies minimal block updates. The `search_and_replace` tool combines search, read, modify, and write into one atomic operation. All responses include both the data and markdown representations so agents can chain operations naturally.

## configuration

Set environment variables:

```bash
NOTION_TOKEN=secret_xxx        # Required: Notion integration token
PORT=3000                       # Optional: server port (default 3000)
CACHE_TTL=300                   # Optional: page cache seconds (default 300)
MAX_SEARCH_RESULTS=10          # Optional: limit search returns (default 10)
```

Or pass a config object:

```typescript
const agent = new NotionMdAgent({
  notionToken: 'secret_xxx',
  port: 3000,
  cacheTtl: 300,
  maxSearchResults: 10
});
```

## faq

**Why not use the Notion SDK directly?**  
You can, but you'll spend days handling block conversions, pagination, and property schemas. This server does that work once.

**What markdown flavor?**  
CommonMark with GitHub-flavored tables. Notion-specific features (toggles, callouts) use HTML comments for round-tripping.

**Can I self-host?**  
Yes, it's just a Node.js server. Deploy anywhere you run TypeScript.

**What about rate limits?**  
The server respects Notion's rate limits (3 req/sec) and queues requests automatically.

**Which LLMs work best?**  
Any model that supports function calling. Tested with GPT-4, Claude, and Gemini.

## license

MIT
