function "snowflake_get_statement_status" {
  description = "Retrieve the status and results of a previously submitted statement by its handle. Polls async queries (202 while running, 200 when done) and pages large result sets."
  input {
    text statement_handle { description = "The statementHandle returned by snowflake_execute_statement" }
    int partition? { description = "Zero-based partition index to retrieve for large result sets (see resultSetMetaData.partitionInfo)" }
  }
  stack {
    var $params { value = {} }
    var.update $params { value = $params|set_ifnotempty:"partition":$input.partition }

    api.request {
      url = $env.SNOWFLAKE_ACCOUNT_URL ~ "/api/v2/statements/" ~ $input.statement_handle
      method = "GET"
      headers = ["Authorization: Bearer " ~ $env.SNOWFLAKE_ACCESS_TOKEN, "Accept: application/json", "X-Snowflake-Authorization-Token-Type: " ~ $env.SNOWFLAKE_TOKEN_TYPE, "User-Agent: Xano-Snowflake/1.0"]
      params = $params
      mock = {
        "fetches a completed result": { response: { status: 200, result: { code: "090001", statementHandle: "01b2c3d4-0000-0000-0000-000000000001", message: "Statement executed successfully.", resultSetMetaData: { numRows: 2, format: "jsonv2", rowType: [{ name: "ID", type: "fixed", nullable: false }, { name: "NAME", type: "text", nullable: true }], partitionInfo: [{ rowCount: 2 }] }, data: [["1", "Acme"], ["2", "Globex"]] } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 200 || $api_result.response.status == 202) {
      error_type = "standard"
      error = "Snowflake API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "fetches a completed result" {
    input = { statement_handle: "01b2c3d4-0000-0000-0000-000000000001" }
    expect.to_equal ($response.resultSetMetaData.numRows) { value = 2 }
    expect.to_not_be_null ($response.data)
  }
}
