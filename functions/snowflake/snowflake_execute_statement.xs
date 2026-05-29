function "snowflake_execute_statement" {
  description = "Execute one or more SQL statements via the Snowflake SQL API v2 and return the result set"
  input {
    text statement { description = "SQL statement(s) to execute. Use ? placeholders for bind variables." }
    int timeout? { description = "Server-side execution timeout in seconds (0 = maximum of 604800). Omit for the default." }
    text database? { description = "Case-sensitive database name to run the statement in" }
    text schema? { description = "Case-sensitive schema name" }
    text warehouse? { description = "Case-sensitive warehouse to use" }
    text role? { description = "Case-sensitive role to assume" }
    json bindings? { description = "Bind variables keyed by 1-based position, e.g. {\"1\": {type: \"FIXED\", value: \"123\"}}. Types: FIXED, REAL, DECFLOAT, TEXT, BINARY, BOOLEAN, DATE, TIME, TIMESTAMP_TZ, TIMESTAMP_LTZ, TIMESTAMP_NTZ" }
    json parameters? { description = "Session parameters, e.g. {timezone: \"UTC\", multi_statement_count: \"2\"}. Set multi_statement_count to run multiple statements." }
    bool async?=false { description = "When true, return immediately with a statementHandle (HTTP 202) instead of waiting for results" }
  }
  stack {
    var $url { value = $env.SNOWFLAKE_ACCOUNT_URL ~ "/api/v2/statements" }
    conditional {
      if ($input.async == true) {
        var.update $url { value = $url ~ "?async=true" }
      }
    }

    var $params { value = { statement: $input.statement } }
    var.update $params { value = $params|set_ifnotempty:"timeout":$input.timeout }
    var.update $params { value = $params|set_ifnotempty:"database":$input.database }
    var.update $params { value = $params|set_ifnotempty:"schema":$input.schema }
    var.update $params { value = $params|set_ifnotempty:"warehouse":$input.warehouse }
    var.update $params { value = $params|set_ifnotempty:"role":$input.role }
    var.update $params { value = $params|set_ifnotempty:"bindings":$input.bindings }
    var.update $params { value = $params|set_ifnotempty:"parameters":$input.parameters }

    api.request {
      url = $url
      method = "POST"
      headers = ["Authorization: Bearer " ~ $env.SNOWFLAKE_ACCESS_TOKEN, "Content-Type: application/json", "Accept: application/json", "X-Snowflake-Authorization-Token-Type: " ~ $env.SNOWFLAKE_TOKEN_TYPE, "User-Agent: Xano-Snowflake/1.0"]
      params = $params
      mock = {
        "executes a simple query": { response: { status: 200, result: { code: "090001", statementHandle: "01b2c3d4-0000-0000-0000-000000000001", message: "Statement executed successfully.", resultSetMetaData: { numRows: 1, format: "jsonv2", rowType: [{ name: "ONE", type: "fixed", nullable: false }], partitionInfo: [{ rowCount: 1, uncompressedSize: 8 }] }, data: [["1"]], stats: { numRowsInserted: 0, numRowsUpdated: 0, numRowsDeleted: 0 } } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 200 || $api_result.response.status == 202) {
      error_type = "standard"
      error = "Snowflake API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "executes a simple query" {
    input = { statement: "SELECT 1 AS ONE" }
    expect.to_not_be_null ($response.statementHandle)
    expect.to_equal ($response.resultSetMetaData.numRows) { value = 1 }
  }
}
