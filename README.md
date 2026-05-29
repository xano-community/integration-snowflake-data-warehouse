# Snowflake Integration for Xano

Run SQL against your Snowflake data cloud directly from Xano using the Snowflake SQL API — execute queries and DML, poll long-running statements, and turn results into easy-to-use row objects.

## Functions

| Function | Description |
| --- | --- |
| `snowflake_execute_statement` | Runs one or more SQL statements and returns the result set. |
| `snowflake_get_statement_status` | Fetches the status and results of a submitted statement by its handle. |
| `snowflake_cancel_statement` | Cancels a running statement by its handle. |
| `snowflake_format_result_set` | Converts a raw Snowflake result set into an array of row objects keyed by column name. |

## Install

### Option A — Ask Claude Code

With the [Xano MCP](https://github.com/xano-labs/mcp-server) enabled in Claude Code, paste this into Claude:

> Install the integration at https://github.com/xano-community/integration-snowflake-data-warehouse into my Xano workspace.

Claude will clone the repo and push the functions to your workspace.

### Option B — Use the Xano CLI

1. Install and authenticate the [Xano CLI](https://docs.xano.com/cli):
   ```sh
   npm install -g @xano/cli
   xano auth
   ```

2. Clone and push this integration:
   ```sh
   git clone https://github.com/xano-community/integration-snowflake-data-warehouse.git
   cd integration-snowflake-data-warehouse
   xano workspace:push . -w <your-workspace-id>
   ```

   Replace `<your-workspace-id>` with the ID from `xano workspace:list`.

## Configure Credentials

1. In Snowsight, run ALTER USER <your_user> ADD PROGRAMMATIC ACCESS TOKEN <token_name> to mint a Programmatic Access Token (or use an OAuth token / key-pair JWT).
2. Copy the token value immediately — it is shown only once.
3. Programmatic Access Tokens require a network policy on the user or account, or Snowflake rejects the token with error 390432 ('Network policy is required.'). Create one and attach it: CREATE NETWORK POLICY <name> ALLOWED_IP_LIST=('<allowed_ips>'); ALTER USER <your_user> SET NETWORK_POLICY = <name>; (restrict ALLOWED_IP_LIST to your Xano egress IPs in production).
4. Find your account host: it is the base of your Snowsight URL — app.snowflake.com/<org>/<account> maps to https://<org>-<account>.snowflakecomputing.com (no trailing slash, no path).
5. In Xano, set SNOWFLAKE_ACCOUNT_URL to that host.
6. Set SNOWFLAKE_ACCESS_TOKEN to your token value.
7. Set SNOWFLAKE_TOKEN_TYPE to PROGRAMMATIC_ACCESS_TOKEN (or OAUTH / KEYPAIR_JWT to match your token).
8. Make sure the token's role has access to the warehouse, database, and schema you intend to query.

Environment variables used by this integration:

- `SNOWFLAKE_ACCESS_TOKEN`
- `SNOWFLAKE_ACCOUNT_URL`
- `SNOWFLAKE_TOKEN_TYPE`

See `.env.example` for a template.

## Usage

Call any function from another function, task, or API endpoint using `function.run`:

```xs
function.run "snowflake_execute_statement" {
  input = {
    // See function signature for required parameters
  }
} as $result
```

## Function Reference

### `snowflake_execute_statement`

Submits SQL to the Snowflake SQL API for execution. Supports bind variables for parameterized queries, optional database/schema/warehouse/role overrides, and session parameters. Fast queries return their result set inline; set async to true to return immediately with a statement handle you can poll. Use it to query tables, run DML, or kick off long-running jobs from any Xano workflow.

### `snowflake_get_statement_status`

Retrieves a statement's current state and result set using the handle returned by Execute SQL Statement. While an asynchronous query is still running it reports in-progress; once finished it returns the full result set. Pass a partition index to page through large result sets one chunk at a time.

### `snowflake_cancel_statement`

Aborts an in-flight Snowflake statement using its handle. Useful for stopping long-running or runaway queries kicked off asynchronously, freeing up warehouse resources without waiting for completion.

### `snowflake_format_result_set`

A local helper (no API call) that reshapes the Snowflake SQL API's positional response — a rowType metadata list plus a data array of value arrays — into a friendly array of objects keyed by column name. Pass it the result from Execute SQL Statement or Get Statement Status to get rows like {"ID": "1", "NAME": "Acme"} that are easy to map, filter, and store in Xano.

## License

MIT — see [LICENSE](./LICENSE).
