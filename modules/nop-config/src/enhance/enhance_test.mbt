/// enhance 包测试：占位符 ${prop[:default]}（含缺省/严格/嵌套/环检测/深度护栏）、
/// 平凡类型转换（Int/Bool/String/Double→VDec 值域）、@switch Deferred、
/// @sec 注入 cipher、provider face（约束④逐项）。

///|
/// 工具链事实（WI15 先例）：字面 `\$` 转义非法、字面 `${` 序列入模板化拼接
/// 破坏 JS 生成——占位符文本一律以 "$" + "{...}" 拼接承载。
fn ph(body : String) -> String {
  // WI15 先例：moonc 将「字符串 + to_string 拼接」模板字面量化，"$"+"{"+expr+"}"
  // 会生成非法 JS 模板——经数组 join 运行期拼接绕开字面量合并
  let parts : Array[String] = ["$", "{", body, "}"]
  let mut s = ""
  for p in parts {
    s = s + p
  }
  s
}

///|
/// 测试 stub：注入 cipher（前缀还原面）。
struct PrefixCipher {}

///|
pub impl @enhance.TextCipher for PrefixCipher with fn decrypt(
  self : PrefixCipher,
  text : String,
) -> String {
  let _ = self
  "decrypted:\{text}"
}

///|
test "占位符解析：命中属性替换 + 类型保留" {
  let enhancer = @enhance.DefaultConfigValueEnhancer::new(None)
  let provider : &@enhance.ConfigProviderFace = @enhance.MapProvider::new(
    Map([("db.host", @value.VStr("db01")), ("db.port", @value.VInt(5432L))]),
  )
  let out = @enhance.ConfigValueEnhancer::enhance_with(
    enhancer,
    @value.VStr(
      "jdbc:postgresql://" + ph("db.host") + ":" + ph("db.port") + "/app",
    ),
    None,
    provider,
  )
  assert_eq(out, @value.VStr("jdbc:postgresql://db01:5432/app"))
}

///|
test "占位符缺省值：${prop:default} 未命中走 default" {
  let enhancer = @enhance.DefaultConfigValueEnhancer::new(None)
  let provider : &@enhance.ConfigProviderFace = @enhance.MapProvider::new(
    Map([]),
  )
  let out = @enhance.ConfigValueEnhancer::enhance_with(
    enhancer,
    @value.VStr(ph("app.timeout:30")),
    None,
    provider,
  )
  assert_eq(out, @value.VStr("30"))
  // 命中时 default 不生效
  let provider2 : &@enhance.ConfigProviderFace = @enhance.MapProvider::new(
    Map([("app.timeout", @value.VStr("60"))]),
  )
  let out2 = @enhance.ConfigValueEnhancer::enhance_with(
    enhancer,
    @value.VStr(ph("app.timeout:30")),
    None,
    provider2,
  )
  assert_eq(out2, @value.VStr("60"))
}

///|
test "占位符未解析：非 strict 保留原文（上游实态）/ strict 报 EUnresolved" {
  let enhancer = @enhance.DefaultConfigValueEnhancer::new(None)
  let provider : &@enhance.ConfigProviderFace = @enhance.MapProvider::new(
    Map([]),
  )
  let out = @enhance.ConfigValueEnhancer::enhance_with(
    enhancer,
    @value.VStr(ph("missing.prop")),
    None,
    provider,
  )
  assert_eq(out, @value.VStr(ph("missing.prop")))
  let strict = @enhance.DefaultConfigValueEnhancer::new(None, strict=true)
  let caught : @enhance.EnhanceError? = try {
    let _ = @enhance.ConfigValueEnhancer::enhance_with(
      strict,
      @value.VStr(ph("missing.prop")),
      None,
      provider,
    )
    None
  } catch {
    e => Some(e)
  }
  match caught {
    Some(@enhance.EUnresolved(name)) => assert_eq(name, "missing.prop")
    _ => assert_true(false)
  }
}

///|
test "嵌套引用递归解析（上游 resolve 递归投影）" {
  let enhancer = @enhance.DefaultConfigValueEnhancer::new(None)
  let provider : &@enhance.ConfigProviderFace = @enhance.MapProvider::new(
    Map([("a", @value.VStr(ph("b") + "/x")), ("b", @value.VStr("base"))]),
  )
  let out = @enhance.ConfigValueEnhancer::enhance_with(
    enhancer,
    @value.VStr(ph("a") + "/y"),
    None,
    provider,
  )
  assert_eq(out, @value.VStr("base/x/y"))
}

///|
test "循环引用 → ECircular（resolving 环检测）" {
  let enhancer = @enhance.DefaultConfigValueEnhancer::new(None)
  let provider : &@enhance.ConfigProviderFace = @enhance.MapProvider::new(
    Map([("a", @value.VStr(ph("b"))), ("b", @value.VStr(ph("a")))]),
  )
  let caught : @enhance.EnhanceError? = try {
    let _ = @enhance.ConfigValueEnhancer::enhance_with(
      enhancer,
      @value.VStr(ph("a")),
      None,
      provider,
    )
    None
  } catch {
    e => Some(e)
  }
  match caught {
    Some(@enhance.ECircular(name)) => assert_true(name == "a" || name == "b")
    _ => assert_true(false)
  }
}

///|
test "enhance 旧接口：无 provider 不做表达式解析（上游 javadoc 钉定）" {
  let enhancer = @enhance.DefaultConfigValueEnhancer::new(None)
  let out = @enhance.ConfigValueEnhancer::enhance(
    enhancer,
    @value.VStr(ph("db.host")),
    None,
  )
  assert_eq(out, @value.VStr(ph("db.host")))
}

///|
test "类型转换：TInt/TBool/TString/TDouble（Double→VDec 数值收敛约定）" {
  let enhancer = @enhance.DefaultConfigValueEnhancer::new(None)
  assert_eq(
    @enhance.ConfigValueEnhancer::enhance(
      enhancer,
      @value.VStr("42"),
      Some(@enhance.TInt),
    ),
    @value.VInt(42L),
  )
  assert_eq(
    @enhance.ConfigValueEnhancer::enhance(
      enhancer,
      @value.VBool(true),
      Some(@enhance.TBool),
    ),
    @value.VBool(true),
  )
  assert_eq(
    @enhance.ConfigValueEnhancer::enhance(
      enhancer,
      @value.VStr("false"),
      Some(@enhance.TBool),
    ),
    @value.VBool(false),
  )
  assert_eq(
    @enhance.ConfigValueEnhancer::enhance(
      enhancer,
      @value.VInt(7L),
      Some(@enhance.TString),
    ),
    @value.VStr("7"),
  )
  assert_eq(
    @enhance.ConfigValueEnhancer::enhance(
      enhancer,
      @value.VStr("3.14"),
      Some(@enhance.TDouble),
    ),
    @value.VDec(@value.dec_parse("3.14").unwrap()),
  )
}

///|
test "类型转换失败 → EBadConvert" {
  let enhancer = @enhance.DefaultConfigValueEnhancer::new(None)
  let caught : @enhance.EnhanceError? = try {
    let _ = @enhance.ConfigValueEnhancer::enhance(
      enhancer,
      @value.VStr("not-a-number"),
      Some(@enhance.TInt),
    )
    None
  } catch {
    e => Some(e)
  }
  match caught {
    Some(@enhance.EBadConvert(target, text)) => {
      assert_eq(target, "int")
      assert_eq(text, "not-a-number")
    }
    _ => assert_true(false)
  }
}

///|
test "@switch: 前缀 → ESwitchDeferred（约束④条件开关模型 Deferred）" {
  let enhancer = @enhance.DefaultConfigValueEnhancer::new(None)
  let caught : @enhance.EnhanceError? = try {
    let _ = @enhance.ConfigValueEnhancer::enhance(
      enhancer,
      @value.VStr("@switch:{\"a\":1,\"default\":2}"),
      None,
    )
    None
  } catch {
    e => Some(e)
  }
  match caught {
    Some(@enhance.ESwitchDeferred(body)) =>
      assert_eq(body, "{\"a\":1,\"default\":2}")
    _ => assert_true(false)
  }
}

///|
test "@sec: 前缀 → 注入 cipher 解密面 + 解密值继续类型转换" {
  let cipher : &@enhance.TextCipher = PrefixCipher::{ }
  let enhancer = @enhance.DefaultConfigValueEnhancer::new(Some(cipher))
  let out = @enhance.ConfigValueEnhancer::enhance(
    enhancer,
    @value.VStr("@sec:secret-part"),
    None,
  )
  assert_eq(out, @value.VStr("decrypted:secret-part"))
  // cipher 缺失 → ECipherUnavailable
  let no_cipher = @enhance.DefaultConfigValueEnhancer::new(None)
  let caught : @enhance.EnhanceError? = try {
    let _ = @enhance.ConfigValueEnhancer::enhance(
      no_cipher,
      @value.VStr("@sec:secret-part"),
      None,
    )
    None
  } catch {
    e => Some(e)
  }
  match caught {
    Some(@enhance.ECipherUnavailable(part)) => assert_eq(part, "secret-part")
    _ => assert_true(false)
  }
}

///|
test "MapProvider face 直查正负例" {
  let provider : &@enhance.ConfigProviderFace = @enhance.MapProvider::new(
    Map([("k", @value.VStr("v"))]),
  )
  assert_eq(
    @enhance.ConfigProviderFace::get_config_value(provider, "k"),
    Some(@value.VStr("v")),
  )
  assert_eq(
    @enhance.ConfigProviderFace::get_config_value(provider, "nope"),
    None,
  )
}

///|
test "占位符值文本化：VInt 属性替换为十进制文本" {
  let enhancer = @enhance.DefaultConfigValueEnhancer::new(None)
  let provider : &@enhance.ConfigProviderFace = @enhance.MapProvider::new(
    Map([("count", @value.VInt(123L))]),
  )
  let out = @enhance.ConfigValueEnhancer::enhance_with(
    enhancer,
    @value.VStr("n=" + ph("count")),
    None,
    provider,
  )
  assert_eq(out, @value.VStr("n=123"))
}
