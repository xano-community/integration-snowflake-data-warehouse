function "snowflake_format_result_set" {
  description = "Convert a Snowflake SQL API ResultSet (positional rowType + data arrays) into an array of row objects keyed by column name, which is far easier to consume than the raw format"
  input {
    json result_set { description = "A ResultSet returned by snowflake_execute_statement or snowflake_get_statement_status (must contain resultSetMetaData.rowType and data)" }
  }
  stack {
    var $columns { value = $input.result_set.resultSetMetaData.rowType }
    var $rows { value = $input.result_set.data }
    var $formatted { value = [] }

    conditional {
      if ($rows != null) {
        foreach ($rows) {
          each as $row {
            var $obj { value = {} }
            var $i { value = 0 }
            foreach ($columns) {
              each as $col {
                var.update $obj { value = $obj|set:($col.name):($row|get:$i) }
                var.update $i { value = $i + 1 }
              }
            }
            var.update $formatted { value = $formatted|push:$obj }
          }
        }
      }
    }

    var $result { value = $formatted }
  }
  response = $result

  test "formats rows into keyed objects" {
    input = { result_set: { resultSetMetaData: { rowType: [{ name: "ID" }, { name: "NAME" }] }, data: [["1", "Acme"], ["2", "Globex"]] } }
    expect.to_equal ($response) { value = [{ ID: "1", NAME: "Acme" }, { ID: "2", NAME: "Globex" }] }
  }
}
