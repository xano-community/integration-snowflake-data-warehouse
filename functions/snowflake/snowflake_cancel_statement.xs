function "snowflake_cancel_statement" {
  description = "Cancel a running Snowflake statement by its handle"
  input {
    text statement_handle { description = "The statementHandle of the statement to cancel" }
  }
  stack {
    api.request {
      url = $env.SNOWFLAKE_ACCOUNT_URL ~ "/api/v2/statements/" ~ $input.statement_handle ~ "/cancel"
      method = "POST"
      headers = ["Authorization: Bearer " ~ $env.SNOWFLAKE_ACCESS_TOKEN, "Content-Type: application/json", "Accept: application/json", "X-Snowflake-Authorization-Token-Type: " ~ $env.SNOWFLAKE_TOKEN_TYPE, "User-Agent: Xano-Snowflake/1.0"]
      params = {}
      mock = {
        "cancels a running statement": { response: { status: 200, result: { code: "000604", sqlState: "57014", message: "SQL execution canceled", statementHandle: "01b2c3d4-0000-0000-0000-000000000001", statementStatusUrl: "/api/v2/statements/01b2c3d4-0000-0000-0000-000000000001" } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 200) {
      error_type = "standard"
      error = "Snowflake API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "cancels a running statement" {
    input = { statement_handle: "01b2c3d4-0000-0000-0000-000000000001" }
    expect.to_equal ($response.statementHandle) { value = "01b2c3d4-0000-0000-0000-000000000001" }
    expect.to_not_be_null ($response.message)
  }
}
