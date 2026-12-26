/// 黑盒 golden 测试（G3：经 @test_migration. 限定调用；向量溯源见库内 golden 向量表）。

///|
test "黑盒：golden 正向向量全过（含字符串语义类标注）" {
  for v in @test_migration.golden_vectors_ok() {
    let node = @test_migration.compile_template(v.src)
    let got = @test_migration.eval_node(node, @test_migration.Env::of(v.scope)) catch {
      _ => @test_migration.VUndef
    }
    @test_migration.eq(got, v.expected)
  }
}

///|
test "黑盒：golden 错误向量分类命中（错误分类类标注）" {
  for v in @test_migration.golden_vectors_err() {
    let node = @test_migration.compile_template(v.src)
    @test_migration.throws_unpopulated(
      fn() raise @test_migration.EvalError {
        @test_migration.eval_node(node, @test_migration.Env::of(v.scope))
      },
      "other",
    )
  }
}

///|
test "黑盒：编译回显向量降级 static（容错面）" {
  for src in @test_migration.golden_vectors_fallback() {
    match @test_migration.compile_template(src) {
      @test_migration.NStatic(t) => @test_migration.eq(t, src)
      _ => raise @test_migration.TestFailed("expected static fallback")
    }
  }
}

///|
test "黑盒：NaN 数值偏差走谓词" {
  let nan = @test_migration.VNum(0.0 / 0.0)
  @test_migration.not_eq(nan, nan)
  assert_true(@test_migration.is_nan_value(nan))
}
