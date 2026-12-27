/// dyn 包测试：INV-7 解释路线——运行期描述符 → 模型对象 → Value 解释存取。
/// 黑盒测试：@dyn/@meta/@value 限定。

///|
fn sample_bean() -> @dyn.DynBean raise {
  @dyn.DynBean::from_descriptor(
    name="customModel",
    descriptor=@dyn.DynDescriptor::make(
      type_tag="UserDefinedModel",
      prop_names=["label", "count"],
      scope=@meta.Singleton,
      annotations=[{ kind: @meta.KInjectValue, value: Some("label"), }],
    ),
    initial=Map([("label", @value.VStr("raw")), ("count", @value.VInt(7L))]),
  )
}

///|
test "INV-7 描述符 → 模型对象 → 解释读（含未提供属性落 VNull）" {
  let bean = sample_bean()
  assert_eq(bean.get("label"), @value.VStr("raw"))
  assert_eq(bean.get("count"), @value.VInt(7L))
  // 未提供的白名单属性 = VNull
  let bare = @dyn.DynBean::from_descriptor(
    name="b",
    descriptor=@dyn.DynDescriptor::make(type_tag="T", prop_names=["p"]),
    initial=Map([]),
  )
  assert_true(bare.get("p") is @value.VNull)
}

///|
test "INV-7 解释写：白名单内覆写 / 越名 fail-loud UnknownProp" {
  let bean = sample_bean()
  bean.set("label", @value.VStr("new"))
  assert_eq(bean.get("label"), @value.VStr("new"))
  let outcome : Result[Unit, Error] = Ok(bean.set("ghost", @value.VStr("x"))) catch {
    e => Err(e)
  }
  match outcome {
    Err(@meta.BeanError::UnknownProp(bean~, name~)) => {
      assert_eq(bean, "customModel")
      assert_eq(name, "ghost")
    }
    _ => fail("expected UnknownProp")
  }
  // 初始值越白名单同样 fail-loud
  let outcome2 : Result[@dyn.DynBean, Error] = Ok(
    @dyn.DynBean::from_descriptor(
      name="c",
      descriptor=@dyn.DynDescriptor::make(type_tag="T", prop_names=[]),
      initial=Map([("ghost", @value.VNull)]),
    ),
  ) catch {
    e => Err(e)
  }
  match outcome2 {
    Err(@meta.BeanError::UnknownProp(bean~, name~)) => {
      assert_eq(bean, "c")
      assert_eq(name, "ghost")
    }
    _ => fail("expected UnknownProp on initial")
  }
}

///|
test "INV-7 BeanOps 同面桥接（静态/动态统一调用面）" {
  let bean = sample_bean()
  assert_eq(@meta.read_prop(bean, "label"), @meta.PropValue::S("raw"))
  assert_eq(@meta.read_prop(bean, "count"), @meta.PropValue::I(7))
  @meta.write_prop(bean, "label", @meta.PropValue::S("via-ops"))
  assert_eq(bean.get("label"), @value.VStr("via-ops"))
  let metas = @meta.read_meta(bean)
  assert_eq(metas.length(), 2)
  assert_true(metas[0].writable)
}

///|
test "INV-7 Value→PropValue 桥：越界/不支持类型显式 UnsupportedDynValue" {
  // 64 位越 32 位域
  let outcome : Result[@meta.PropValue, Error] = Ok(
    @dyn.dyn_value_to_prop(@value.VInt(4294967296L)),
  ) catch {
    e => Err(e)
  }
  match outcome {
    Err(@meta.BeanError::UnsupportedDynValue(_)) => assert_true(true)
    _ => fail("expected UnsupportedDynValue for big int")
  }
  // 非 VStr/VInt
  let outcome2 : Result[@meta.PropValue, Error] = Ok(
    @dyn.dyn_value_to_prop(@value.VBool(true)),
  ) catch {
    e => Err(e)
  }
  match outcome2 {
    Err(@meta.BeanError::UnsupportedDynValue(_)) => assert_true(true)
    _ => fail("expected UnsupportedDynValue for bool")
  }
  // 负值域内可桥接
  assert_eq(@dyn.dyn_value_to_prop(@value.VInt(-3L)), @meta.PropValue::I(-3))
  // 反向桥
  assert_eq(@dyn.dyn_prop_to_value(@meta.PropValue::I(9)), @value.VInt(9L))
}
