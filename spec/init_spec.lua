local M = require('cm')

describe("Compile-mode tests", function()
  it("should execute compile command", function()
    -- 测试编译命令执行
    M.compile()
    -- 这里可以添加更多的测试用例
  end)

  it("should parse errors correctly", function()
    -- 测试错误解析
    local errors = M.parse_errors({
      "main.c:10:5: error: expected ';' before '}' token",
      "Makefile:15: recipe for target 'all' failed"
    })
    assert.equal(2, #errors)
  end)

  it("should navigate between errors", function()
    -- 测试错误导航
    M.next_error()
    M.previous_error()
  end)
end)