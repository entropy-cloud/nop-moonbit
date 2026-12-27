///|
/// collect helper（collect-all 模式下执行规则后读错误）
fn run_collect(
  rule : @rules.Rule,
  value : @value.Value?,
  context~ : Map[String, @value.Value] = Map([]),
  path~ : String = "f",
) -> Array[@error.ValidationError] raise @error.ValidateError {
  let c = @error.ValidationCollector::new()
  @rules.check_rule(rule, value, context~, path~, collector=c)
  c.all_errors()
}

///|
/// INV-V3/规则库：required——缺值（None）/VNull 拒、有值过。
test "规则 required：None/VNull 拒、VStr 过" {
  let errs = run_collect(@rules.Required, None)
  assert_eq(errs.length(), 1)
  assert_eq(errs[0].code, "required")
  assert_eq(errs[0].path, "f")
  assert_eq(run_collect(@rules.Required, Some(@value.VNull)).length(), 1)
  assert_eq(run_collect(@rules.Required, Some(@value.VStr("x"))).length(), 0)
  assert_eq(run_collect(@rules.Required, Some(@value.VInt(3))).length(), 0)
}

///|
/// INV-V3/规则库：range——min/max/min-max 数值边界（VInt/VDec 跨型）。
test "规则 range：min/max/min-max 边界 + 不可比显式拒绝" {
  let lo : @value.Value = @value.VInt(0)
  let hi : @value.Value = @value.VInt(100)
  assert_eq(run_collect(@rules.Min(lo), Some(@value.VInt(-1)))[0].code, "range")
  assert_eq(run_collect(@rules.Min(lo), Some(@value.VInt(0))).length(), 0)
  assert_eq(
    run_collect(@rules.Max(hi), Some(@value.VInt(101)))[0].code,
    "range",
  )
  assert_eq(run_collect(@rules.Max(hi), Some(@value.VInt(100))).length(), 0)
  // VInt 值对 VDec 边界跨型比较
  let dec_hi : @value.Value = @value.VDec({ unscaled: 1000, scale: 1, })
  assert_eq(run_collect(@rules.Max(dec_hi), Some(@value.VInt(101))).length(), 1)
  assert_eq(run_collect(@rules.Max(dec_hi), Some(@value.VInt(99))).length(), 0)
  // 不可比（字符串 vs 数值边界）= 不满足，显式拒绝不静默放行
  assert_eq(
    run_collect(@rules.Min(lo), Some(@value.VStr("x")))[0].code,
    "range",
  )
  // 缺值不满足
  assert_eq(run_collect(@rules.Min(lo), None).length(), 1)
  // MinMax 组合界内过、界外拒
  assert_eq(
    run_collect(@rules.MinMax(lo, hi), Some(@value.VInt(50))).length(),
    0,
  )
  assert_eq(
    run_collect(@rules.MinMax(lo, hi), Some(@value.VInt(150))).length(),
    1,
  )
}

///|
/// INV-V3/规则库：min_max 长度规则（VStr 长度边界；非字符串不满足）。
test "规则 min_max 长度：MinLen/MaxLen/MinMaxLen + 非字符串" {
  assert_eq(run_collect(@rules.MinLen(2), Some(@value.VStr("a"))).length(), 1)
  assert_eq(run_collect(@rules.MinLen(2), Some(@value.VStr("ab"))).length(), 0)
  assert_eq(
    run_collect(@rules.MaxLen(3), Some(@value.VStr("abcd")))[0].code,
    "length",
  )
  assert_eq(
    run_collect(@rules.MinMaxLen(2, 3), Some(@value.VStr("abc"))).length(),
    0,
  )
  assert_eq(
    run_collect(@rules.MinMaxLen(2, 3), Some(@value.VStr("a"))).length(),
    1,
  )
  // 非字符串：长度面为 0 → MinLen 不满足
  assert_eq(run_collect(@rules.MinLen(1), Some(@value.VInt(5))).length(), 1)
  // 缺值长度面为 0 → MaxLen 满足（长度规则不承担必填语义，required 司职）
  assert_eq(run_collect(@rules.MaxLen(3), None).length(), 0)
}

///|
/// INV-V3/规则库 + regex 降级声明：pattern 子集四形（literal/prefix/suffix/
/// contains）+ 元字符字面匹配降级（不构造正则引擎）。
test "规则 pattern 子集四形 + regex 元字符降级字面匹配" {
  // literal
  assert_eq(
    run_collect(@rules.PatternLiteral("abc"), Some(@value.VStr("abc"))).length(),
    0,
  )
  // literal 全等：更长的串不等
  assert_eq(
    run_collect(@rules.PatternLiteral("abc"), Some(@value.VStr("abcd"))).length(),
    1,
  )
  // prefix（^x）
  assert_eq(
    run_collect(@rules.PatternPrefix("^ab"), Some(@value.VStr("abc"))).length(),
    0,
  )
  assert_eq(
    run_collect(@rules.PatternPrefix("^ab"), Some(@value.VStr("xab"))).length(),
    1,
  )
  // suffix（x$）
  assert_eq(
    run_collect(@rules.PatternSuffix("bc$"), Some(@value.VStr("abc"))).length(),
    0,
  )
  assert_eq(
    run_collect(@rules.PatternSuffix("bc$"), Some(@value.VStr("bcd"))).length(),
    1,
  )
  // contains
  assert_eq(
    run_collect(@rules.PatternContains("bc"), Some(@value.VStr("abcd"))).length(),
    0,
  )
  assert_eq(
    run_collect(@rules.PatternContains("xy"), Some(@value.VStr("abcd"))).length(),
    1,
  )
  // regex 元字符降级：`.` 按字面匹配，不当任意字符
  assert_eq(@rules.pattern_has_regex_meta("a.c"), true)
  assert_eq(@rules.pattern_has_regex_meta("abc"), false)
  assert_eq(
    run_collect(@rules.PatternContains("a.c"), Some(@value.VStr("abc"))).length(),
    1,
  )
  assert_eq(
    run_collect(@rules.PatternContains("a.c"), Some(@value.VStr("xa.c"))).length(),
    0,
  )
  // pattern_has_regex_meta 对锚形的判定（^/$ 锚剥离后扫描）
  assert_eq(@rules.pattern_has_regex_meta("^ab$"), false)
  assert_eq(@rules.pattern_has_regex_meta("^a|b$"), true)
  // 非字符串不满足 pattern
  assert_eq(
    run_collect(@rules.PatternContains("a"), Some(@value.VInt(1))).length(),
    1,
  )
}

///|
/// INV-V3/规则库：enum（dict→enum 最小映射：值 ∈ 允许集）。
test "规则 enum：允许集内外 + VNull 缺失拒绝" {
  let allowed : Array[@value.Value] = [@value.VStr("A"), @value.VStr("B")]
  assert_eq(
    run_collect(@rules.EnumOf(allowed), Some(@value.VStr("A"))).length(),
    0,
  )
  let errs = run_collect(@rules.EnumOf(allowed), Some(@value.VStr("C")))
  assert_eq(errs.length(), 1)
  assert_eq(errs[0].code, "enum")
  assert_eq(run_collect(@rules.EnumOf(allowed), None).length(), 1)
  // 数值枚举跨型
  let nums : Array[@value.Value] = [@value.VInt(1), @value.VInt(2)]
  assert_eq(run_collect(@rules.EnumOf(nums), Some(@value.VInt(2))).length(), 0)
}

///|
/// INV-V3/规则库：custom fn 规则（谓词注入，code=custom.<name>）。
test "规则 custom：谓词注入 + 命名错误码" {
  let positive = @rules.Custom("positive", fn(v) {
    match v {
      Some(@value.VInt(n)) => n > 0
      _ => false
    }
  })
  assert_eq(run_collect(positive, Some(@value.VInt(3))).length(), 0)
  let errs = run_collect(positive, Some(@value.VInt(-3)))
  assert_eq(errs.length(), 1)
  assert_eq(errs[0].code, "custom.positive")
}

///|
/// INV-V3/组合子：not——内层满足即违规。
test "组合子 not：内层满足 → 违规；内层不满足 → 过" {
  let errs = run_collect(@rules.NotOf(@rules.Required), Some(@value.VStr("x")))
  assert_eq(errs.length(), 1)
  assert_eq(errs[0].code, "not")
  assert_eq(run_collect(@rules.NotOf(@rules.Required), None).length(), 0)
}

///|
/// INV-V3/组合子：and（AllOf）——collect-all 语义一次收集全部子规则失败。
test "组合子 and（AllOf）：全部失败逐条收集（collect-all）" {
  let rule = @rules.AllOf([@rules.MinLen(5), @rules.PatternPrefix("^a")])
  let errs = run_collect(rule, Some(@value.VStr("bx")))
  assert_eq(errs.length(), 2)
  assert_eq(errs[0].code, "length")
  assert_eq(errs[1].code, "pattern")
  assert_eq(run_collect(rule, Some(@value.VStr("abcde"))).length(), 0)
}

///|
/// INV-V3/组合子：or（AnyOf）——全不满足报单条 any。
test "组合子 or（AnyOf）：有满足即过 / 全不满足单条 any" {
  let rule = @rules.AnyOf([@rules.MinLen(5), @rules.PatternPrefix("^a")])
  assert_eq(run_collect(rule, Some(@value.VStr("abc"))).length(), 0)
  assert_eq(run_collect(rule, Some(@value.VStr("ax"))).length(), 0)
  let errs = run_collect(rule, Some(@value.VStr("b")))
  assert_eq(errs.length(), 1)
  assert_eq(errs[0].code, "any")
}

///|
/// INV-V3/条件数据化：when 触发——条件成立才执行内层规则（record-mapping
/// `field.when + mandatory` 通用化：条件读 record context 兄弟字段）。
test "组合子 when 条件触发：context 兄弟字段判定 + 条件不成立跳过" {
  // type == "refund" 时 refund_account 必填
  let rule = @rules.When(
    fn(_, ctx) {
      match ctx.get("type") {
        Some(@value.VStr(s)) => s == "refund"
        _ => false
      }
    },
    @rules.Required,
  )
  let refund_ctx : Map[String, @value.Value] = Map([
    ("type", @value.VStr("refund")),
  ])
  let order_ctx : Map[String, @value.Value] = Map([
    ("type", @value.VStr("order")),
  ])
  // 条件成立 + 缺值 → required 错误
  let errs = run_collect(rule, None, context=refund_ctx)
  assert_eq(errs.length(), 1)
  assert_eq(errs[0].code, "required")
  // 条件成立 + 有值 → 过
  assert_eq(
    run_collect(rule, Some(@value.VStr("acc-1")), context=refund_ctx).length(),
    0,
  )
  // 条件不成立 + 缺值 → 跳过（条件数据化：不触发不校验）
  assert_eq(run_collect(rule, None, context=order_ctx).length(), 0)
  // satisfied 纯函数面同语义
  assert_eq(@rules.satisfied(rule, None, context=refund_ctx), false)
  assert_eq(@rules.satisfied(rule, None, context=order_ctx), true)
}

///|
/// INV-V3：fail_fast collector × 规则执行——首错经 nop-validate/error 桥接 raise。
test "规则执行 × fail_fast collector：首错桥接 raise" {
  let c = @error.ValidationCollector::new(fail_fast=true)
  let rule = @rules.AllOf([@rules.Required, @rules.MinLen(3)])
  let raised : Bool = try {
    @rules.check_rule(rule, None, context=Map([]), path="f", collector=c)
    false
  } catch {
    _ => true
  }
  assert_eq(raised, true)
  // 首错（required）已入 collector 且桥接抛出
  assert_eq(c.error_count(), 1)
}
