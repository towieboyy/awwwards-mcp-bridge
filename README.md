# Awwwards MCP Bridge

This repository deploys the Awwwards MCP stdio server as an authenticated Streamable HTTP MCP endpoint using Supergateway.

## Deploy to Render

1. Upload these three files to the root of the `main` branch:
   - `Dockerfile`
   - `render.yaml`
   - `README.md`
2. In Render, select **New > Blueprint**.
3. Connect the GitHub repository `towieboyy/awwwards-mcp-bridge`.
4. Review the Blueprint and create the service.
5. Wait for the first deployment to finish.
6. In the Render service settings, find the generated `MCP_API_KEY` environment variable. Copy it privately; do not publish it.
7. Your MCP endpoint will be `https://YOUR-RENDER-SERVICE.onrender.com/mcp`.

## Connect to Zapier

In Zapier MCP Client, choose Streamable HTTP and enter the endpoint above. The server requires the generated key as a Bearer token:

`Authorization: Bearer YOUR_MCP_API_KEY`

If Zapier's connection screen does not allow a Bearer token or custom Authorization header, do not disable authentication. Share a screenshot of that screen so the connection method can be checked.

## Notes

- Render's free web service may spin down while idle and take time to wake up.
- Never commit API keys, passwords, or secrets to this repository.
- This bridge exposes Awwwards MCP design-research tools. It does not connect to or modify the ClickMate WordPress site.
