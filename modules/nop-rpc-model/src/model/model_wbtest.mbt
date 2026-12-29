/// ApiModel 结构/语义面单元测试向量（正例 + 必需面缺失反例 + 唯一性反例 +
/// 缺省面 + ext 面 + 操作投影 + Delta 面 + sha256 已知向量）。

///|
fn mini_model_text() -> String {
  "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<api apiPackageName=\"io.demo.api\" ext:appName=\"demo\" ext:serviceModuleName=\"demo-core\"\n" +
  "     ext:servicePackageName=\"io.demo.core\" ext:apiModuleName=\"demo-api\"\n" +
  "     ext:mavenGroupId=\"g\" ext:mavenArtifactId=\"a\" ext:mavenVersion=\"1\" ext:platformVersion=\"2\"\n" +
  "     x:schema=\"/nop/schema/api.xdef\" xmlns:ext=\"ext\">\n" +
  "  <services>\n" +
  "    <service name=\"DemoService\" className=\"io.demo.api.DemoService\">\n" +
  "      <method name=\"run\" requestMessage=\"io.demo.api.beans.In\" responseMessage=\"io.demo.api.beans.Out\"/>\n" +
  "      <method name=\"mutate\" mutation=\"true\" requestMessage=\"io.demo.api.beans.In\" responseMessage=\"void\"/>\n" +
  "    </service>\n" +
  "  </services>\n" +
  "  <messages>\n" +
  "    <message name=\"In\">\n" +
  "      <field name=\"a\" propId=\"1\" mandatory=\"true\"/><field name=\"b\" propId=\"2\"/>\n" +
  "    </message>\n" +
  "    <message name=\"Out\">\n" +
  "      <field name=\"r\" propId=\"1\"/><field name=\"s\" propId=\"2\" streamLike=\"no\"/>\n" +
  "    </message>\n" +
  "  </messages>\n" +
  "</api>"
}

///|
test "valid mini model: parse+validate green, defaults, op faces" {
  let text = mini_model_text()
  let model = match parse_api_model(text) {
    Ok(m) => m
    Err(_) => fail("parse failed")
  }
  assert_eq(validate_api_model(model), [])
  assert_eq(model.api_package_name, Some("io.demo.api"))
  // 缺省面：mutation/streamRequest/streamResponse/mandatory 缺省 false
  let svc = model.services[0]
  assert_eq(svc.methods[0].mutation, false)
  assert_eq(svc.methods[0].stream_request, false)
  assert_eq(svc.methods[0].stream_response, false)
  assert_eq(svc.methods[1].mutation, true)
  let in_msg = model.messages[0]
  assert_eq(in_msg.fields[0].mandatory, true)
  assert_eq(in_msg.fields[1].mandatory, false)
  assert_eq(in_msg.fields[1].prop_id, 2)
  // 操作契约投影：2 method → 2 operation face
  let faces = model.operation_faces()
  assert_eq(faces.length(), 2)
  assert_eq(faces[0].service_name, "DemoService")
  assert_eq(faces[0].response_message, "io.demo.api.beans.Out")
  assert_eq(faces[1].mutation, true)
  assert_eq(faces[1].response_message, "void")
  // ext 面全绿
  let attrs = match api_root_attrs(text) {
    Ok(a) => a
    Err(_) => fail("root attrs failed")
  }
  let ext = match extract_ext_attrs(attrs) {
    Ok(x) => x
    Err(_) => fail("expected-green")
  }
  assert_eq(ext.ext_app_name, "demo")
  assert_eq(ext.ext_service_module_name, "demo-core")
}

///|
test "reject: field propId missing (api.xdef !int required)" {
  let text = mini_model_text().replace(old="propId=\"1\"", new="x=\"1\"")
  let res = parse_api_model(text)
  assert_eq(res, Err(ApiModelError::MissingAttr("field", "propId")))
}

///|
test "reject: field propId non-int value (!int type face)" {
  let text = mini_model_text().replace(old="propId=\"1\"", new="propId=\"abc\"")
  let res = parse_api_model(text)
  assert_eq(res, Err(ApiModelError::BadAttrType("field", "propId", "int")))
}

///|
test "reject: method responseMessage missing (api.xdef !generic-type required)" {
  let text = mini_model_text().replace(
    old="responseMessage=\"io.demo.api.beans.Out\"",
    new="resp=\"io.demo.api.beans.Out\"",
  )
  let res = parse_api_model(text)
  assert_eq(res, Err(ApiModelError::MissingAttr("method", "responseMessage")))
}

///|
test "reject: service name/className required (!var-name/!class-name)" {
  let t1 = mini_model_text().replace(
    old="name=\"DemoService\"",
    new="serviceName=\"DemoService\"",
  )
  assert_eq(
    parse_api_model(t1),
    Err(ApiModelError::MissingAttr("service", "name")),
  )
  let t2 = mini_model_text().replace(
    old="className=\"io.demo.api.DemoService\"",
    new="",
  )
  assert_eq(
    parse_api_model(t2),
    Err(ApiModelError::MissingAttr("service", "className")),
  )
}

///|
test "reject: message name required (!class-name)" {
  let text = mini_model_text().replace(
    old="<message name=\"Out\">",
    new="<message>",
  )
  assert_eq(
    parse_api_model(text),
    Err(ApiModelError::MissingAttr("message", "name")),
  )
}

///|
test "reject: boolean attr type face (mandatory/mutation only true|false)" {
  let text = mini_model_text().replace(
    old="mandatory=\"true\"",
    new="mandatory=\"yes\"",
  )
  assert_eq(
    parse_api_model(text),
    Err(ApiModelError::BadAttrType("field", "mandatory", "boolean")),
  )
}

///|
test "reject: duplicate names at each unique-attr level" {
  // message 全局唯一
  let t1 = mini_model_text().replace(
    old="<message name=\"Out\">",
    new="<message name=\"In\">",
  )
  let m1 = match parse_api_model(t1) {
    Ok(m) => m
    Err(_) => fail("parse failed")
  }
  assert_eq(validate_api_model(m1), [
    ApiModelError::DuplicateName("message", "In"),
  ])
  // service 唯一
  let svc = "  <services>\n    <service name=\"DemoService\" className=\"c\"><method name=\"m\" responseMessage=\"r\"/></service>\n    <service name=\"DemoService\" className=\"c2\"><method name=\"m\" responseMessage=\"r\"/></service>\n  </services>\n"
  let t2 = mini_model_text().replace(
    old="  <services>\n    <service name=\"DemoService\" className=\"io.demo.api.DemoService\">\n      <method name=\"run\" requestMessage=\"io.demo.api.beans.In\" responseMessage=\"io.demo.api.beans.Out\"/>\n      <method name=\"mutate\" mutation=\"true\" requestMessage=\"io.demo.api.beans.In\" responseMessage=\"void\"/>\n    </service>\n  </services>\n",
    new=svc,
  )
  let m2 = match parse_api_model(t2) {
    Ok(m) => m
    Err(_) => fail("parse failed")
  }
  assert_eq(validate_api_model(m2), [
    ApiModelError::DuplicateName("service", "DemoService"),
  ])
  // method 逐 service 唯一
  let t3 = mini_model_text().replace(
    old="<method name=\"mutate\" mutation=\"true\"",
    new="<method name=\"run\" mutation=\"true\"",
  )
  let m3 = match parse_api_model(t3) {
    Ok(m) => m
    Err(_) => fail("parse failed")
  }
  assert_eq(validate_api_model(m3), [
    ApiModelError::DuplicateName("service.DemoService.method", "run"),
  ])
  // field 逐 message 唯一
  let t4 = mini_model_text().replace(
    old="<field name=\"r\" propId=\"1\"/>",
    new="<field name=\"s\" propId=\"1\"/>",
  )
  let m4 = match parse_api_model(t4) {
    Ok(m) => m
    Err(_) => fail("parse failed")
  }
  assert_eq(validate_api_model(m4), [
    ApiModelError::DuplicateName("message.Out.field", "s"),
  ])
}

///|
test "reject: duplicate option name per level (xdef:unique-attr=name)" {
  let text = mini_model_text().replace(
    old="    <message name=\"Out\">",
    new="    <message name=\"Out\"><option name=\"k\" value=\"1\"/><option name=\"k\" value=\"2\"/>",
  )
  let m = match parse_api_model(text) {
    Ok(m) => m
    Err(_) => fail("parse failed")
  }
  assert_eq(validate_api_model(m), [
    ApiModelError::DuplicateName("message.Out.option", "k"),
  ])
}

///|
test "reject: required ext attrs — each of 8 missing reported (fail-closed)" {
  let text = mini_model_text().replace(old=" ext:appName=\"demo\"", new="")
  let attrs = match api_root_attrs(text) {
    Ok(a) => a
    Err(_) => fail("parse failed")
  }
  match extract_ext_attrs(attrs) {
    Ok(_) => fail("ext check should fail")
    Err(errors) => {
      assert_eq(errors.length(), 1)
      assert_eq(errors[0], ApiModelError::MissingExtAttr("ext:appName"))
    }
  }
  // 全部缺失：8 项逐行
  let text2 = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n<api apiPackageName=\"p\"/>\n"
  let attrs2 = match api_root_attrs(text2) {
    Ok(a) => a
    Err(_) => fail("parse failed")
  }
  match extract_ext_attrs(attrs2) {
    Ok(_) => fail("ext check should fail")
    Err(errors) => {
      assert_eq(errors.length(), required_ext_attr_names().length())
      assert_eq(required_ext_attr_names().length(), 8)
      assert_eq(errors[0], ApiModelError::MissingExtAttr("ext:appName"))
      assert_eq(errors[7], ApiModelError::MissingExtAttr("ext:platformVersion"))
    }
  }
}

///|
test "reject: bad root element and malformed xml" {
  assert_eq(parse_api_model("<notapi/>"), Err(ApiModelError::BadRoot("notapi")))
  match parse_api_model("<api><unclosed>") {
    Err(ApiModelError::ParseError(_)) => ()
    Err(_) => fail("expected ParseError variant")
    Ok(_) => fail("expected parse failure")
  }
}

///|
test "delta face: force-override marker and x:schema/x:extends projection" {
  let with_marker = "<!--__XGEN_FORCE_OVERRIDE__-->\n<api x:schema=\"/nop/schema/api.xdef\" x:extends=\"super\"/>"
  let face = ApiDeltaFace::of(
    Some("/nop/schema/api.xdef"),
    Some("super"),
    with_marker,
  )
  assert_true(face.force_override_marker)
  assert_eq(face.x_schema, Some("/nop/schema/api.xdef"))
  assert_eq(face.x_extends, Some("super"))
  let without = ApiDeltaFace::of(None, None, "<api/>")
  assert_false(without.force_override_marker)
  assert_eq(FORCE_OVERRIDE_MARKER, "__XGEN_FORCE_OVERRIDE__")
}

///|
test "api vs spi face: generated artifact path projection" {
  let text = mini_model_text()
  let attrs = match api_root_attrs(text) {
    Ok(a) => a
    Err(_) => fail("parse failed")
  }
  let ext = match extract_ext_attrs(attrs) {
    Ok(x) => x
    Err(_) => fail("ext/ext-check failed")
  }
  let spi = ApiSpiFace::of(ext, "io.demo.api")
  assert_eq(spi.api_module_name, "demo-api")
  assert_eq(spi.service_module_name, "demo-core")
  assert_eq(
    spi.service_interface_path,
    "templates/api/demo-api/src/main/java/io/demo/api/<ServiceName>.java.xgen",
  )
  assert_eq(
    spi.message_gen_bean_path,
    "templates/api/demo-api/src/main/java/io/demo/api/beans/_gen/_<MessageName>.java.xgen",
  )
}

///|
test "sha256 known vectors: empty/abc" {
  assert_eq(
    sha256_hex(""),
    "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
  )
  assert_eq(
    sha256_hex("abc"),
    "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
  )
}

///|
test "error face: is_green closure (empty=green, non-empty=red)" {
  assert_true(ApiModelError::is_green([]))
  assert_false(
    ApiModelError::is_green([ApiModelError::MissingAttr("f", "propId")]),
  )
}
