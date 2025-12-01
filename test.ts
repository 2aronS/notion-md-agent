import { resolveConfig } from '@user/mcp-relay-core/storage'

async function test() {
  try {
    const config = await resolveConfig('notion-md-agent', ['NOTION_TOKEN'])
    console.log(config)
  } catch (e) {
    console.error(e)
  }
}

test()
