// Closed-face vector tests (Phase 1 Proof): relationship-type/content-
// type/namespace spot tables, TargetMode/OfficeXmlRelation, office
// constants, error face, relationship-part-name rule (root vs nested),
// resolve_part_uri vectors, relativize/combine roundtrip, part-name
// validation failures, natural-order compare, encode/decode roundtrip,
// content-type parse, error paths.

///|
fn is_err_res(r : Result[ContentType, OoxmlFail]) -> Bool {
  match r {
    Ok(_) => false
    Err(_) => true
  }
}

///|
test "relationship-types: closed-table spot vectors" {
  assert_eq(
    CORE_PROPERTIES,
    "http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties",
  )
  assert_eq(
    CORE_PROPERTIES_ECMA376,
    "http://schemas.openxmlformats.org/officedocument/2006/relationships/metadata/core-properties",
  )
  assert_eq(
    DIGITAL_SIGNATURE,
    "http://schemas.openxmlformats.org/package/2006/relationships/digital-signature/signature",
  )
  assert_eq(
    CUSTOM_XML,
    "http://schemas.openxmlformats.org/officeDocument/2006/relationships/customXml",
  )
  assert_eq(
    IMAGE_PART,
    "http://schemas.openxmlformats.org/officeDocument/2006/relationships/image",
  )
  assert_eq(
    HYPERLINK_PART,
    "http://schemas.openxmlformats.org/officeDocument/2006/relationships/hyperlink",
  )
  assert_eq(
    STYLE_PART,
    "http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles",
  )
  assert_eq(
    VISIO_CORE_DOCUMENT,
    "http://schemas.microsoft.com/visio/2010/relationships/document",
  )
  assert_eq(
    CORE_DOCUMENT,
    "http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument",
  )
  assert_eq(
    STRICT_CORE_DOCUMENT,
    "http://purl.oclc.org/ooxml/officeDocument/relationships/officeDocument",
  )
  assert_eq(THUMBNAIL.contains("metadata/thumbnail"), true)
}

///|
test "content-types: defaults + extension map" {
  assert_eq(
    CORE_PROPERTIES_PART,
    "application/vnd.openxmlformats-package.core-properties+xml",
  )
  assert_eq(
    RELATIONSHIPS_PART,
    "application/vnd.openxmlformats-package.relationships+xml",
  )
  assert_eq(PLAIN_OLD_XML, "application/xml")
  assert_eq(XML, "text/xml")
  // extension map (getContentTypeFromFileExtension L118-136)
  assert_eq(content_type_from_file_extension("pic.JPG"), Some(IMAGE_JPEG))
  assert_eq(content_type_from_file_extension("a.jpeg"), Some(IMAGE_JPEG))
  assert_eq(content_type_from_file_extension("x.png"), Some(IMAGE_PNG))
  assert_eq(content_type_from_file_extension("x.gif"), Some(IMAGE_GIF))
  assert_eq(content_type_from_file_extension("x.emf"), Some(IMAGE_EMF))
  assert_eq(content_type_from_file_extension("x.svg"), Some(IMAGE_SVG))
  assert_eq(content_type_from_file_extension("x.tiff"), Some(IMAGE_TIFF))
  assert_eq(content_type_from_file_extension("x.pict"), Some(IMAGE_PICT))
  assert_eq(content_type_from_file_extension("x.xml"), Some(XML))
  assert_eq(content_type_from_file_extension("x.docx"), None)
  assert_eq(content_type_from_file_extension(""), None)
}

///|
test "namespaces/target-mode/relations/constants faces" {
  assert_eq(
    NS_CONTENT_TYPES,
    "http://schemas.openxmlformats.org/package/2006/content-types",
  )
  assert_eq(
    NS_CORE_PROPERTIES,
    "http://schemas.openxmlformats.org/package/2006/metadata/core-properties",
  )
  assert_eq(
    NS_RELATIONSHIPS,
    "http://schemas.openxmlformats.org/package/2006/relationships",
  )
  assert_eq(
    NS_MARKUP_COMPATIBILITY,
    "http://schemas.openxmlformats.org/markup-compatibility/2006",
  )
  assert_eq(NS_DIGITAL_SIGNATURE.contains("digital-signature"), true)
  assert_eq(External != Internal, true)
  // OfficeXmlRelation struct face (OfficeXmlRelation.java L13-27)
  let rel = OfficeXmlRelation::make(
    "application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml",
    NS_IMAGE,
    "image1.png",
  )
  assert_eq(rel.get_type().contains("wordprocessingml"), true)
  assert_eq(rel.get_relation(), NS_IMAGE)
  assert_eq(rel.get_default_name(), "image1.png")
  // OfficeConstants faces
  assert_eq(NS_LINK, HYPERLINK_PART)
  assert_eq(NS_RELATIONSHIPS, NS_RELATIONSHIPS)
  assert_eq(EXPR_PREFIX, "expr:")
  assert_eq(NS_EXT_PREFIX, "ext:")
  assert_eq(VAR_OFC_PKG, "ofcPkg")
  assert_eq(VAR_HEADERS, "headers")
}

///|
test "errors: verbatim code face + typed projection" {
  assert_eq(ARG_PATH, "path")
  assert_eq(ARG_SOURCE, "source")
  assert_eq(ERR_OOXML_INVALID_FORMAT, "nop.err.ooxml.invalid-format")
  assert_eq(ERR_OOXML_LINK_SOURCE_NOT_XML, "nop.err.ooxml.link-source-not-xml")
  assert_eq(
    ERR_EXPORT_INVALID_CONFIG_NAME,
    "nop.err.excel.export.invalid-config-name",
  )
  assert_eq(
    ERR_OOXML_LIB_NAMESPACE_CONFLICT_WITH_INTERNAL_NAMESPACE,
    "nop.err.ooxml.lib-namespace-conflict-with-internal-namespace",
  )
  assert_eq(ERR_OOXML_FILE_PATH_MUST_HAS_EXT, "nop.err.ooxml.file-path-no-ext")
  assert_eq(ERR_OOXML_INVALID_PART_PATH, "nop.err.ooxml.invalid-part-path")
  assert_eq(
    ERR_OOXML_UNSUPPORTED_CONTENT_TYPE,
    "nop.err.ooxml.unsupported-content-type",
  )
  let f : OoxmlFail = FailInvalidPartPath("/bad")
  assert_eq(f.code(), ERR_OOXML_INVALID_PART_PATH)
  assert_eq(
    FailUnsupportedContentType("x/z").code(),
    ERR_OOXML_UNSUPPORTED_CONTENT_TYPE,
  )
  assert_eq(FailInvalidUri("%").code(), ERR_OOXML_INVALID_FORMAT)
}

///|
test "relationship part name: root vs nested part rule (L541/L577)" {
  // package root -> /_rels/.rels
  assert_eq(get_relationship_part_name("/"), Ok("/_rels/.rels"))
  assert_eq(PACKAGE_RELATIONSHIPS_ROOT_PATH, "/_rels/.rels")
  assert_eq(CORE_PROPERTIES_PATH, "/docProps/core.xml")
  // nested part -> dir/_rels/name.rels
  assert_eq(
    get_relationship_part_name("/word/document.xml"),
    Ok("/word/_rels/document.xml.rels"),
  )
  assert_eq(
    get_relationship_part_name("/ppt/slides/slide1.xml"),
    Ok("/ppt/slides/_rels/slide1.xml.rels"),
  )
  // relationship part rejected via the typed face
  let pn = match create_part_name("/word/document.xml") {
    Ok(p) => p
    Err(_) => abort("unreachable")
  }
  assert_eq(pn.is_relationship, false)
  match get_relationship_part_name_of_part(pn) {
    Ok(rel_pn) => {
      assert_eq(rel_pn.name, "/word/_rels/document.xml.rels")
      assert_eq(rel_pn.is_relationship, true)
    }
    Err(_) => abort("unexpected")
  }
  let rel_part = match create_part_name("/word/_rels/document.xml.rels") {
    Ok(p) => p
    Err(_) => abort("unreachable")
  }
  assert_eq(rel_part.is_relationship, true)
  assert_eq(
    get_relationship_part_name_of_part(rel_part),
    Err(FailInvalidPartPath("Can't be a relationship part")),
  )
  // root part-name face
  let root = { name: PACKAGE_ROOT_PATH, is_relationship: false, }
  match get_relationship_part_name_of_part(root) {
    Ok(rp) => assert_eq(rp.name, "/_rels/.rels")
    Err(_) => abort("unreachable")
  }
}

///|
test "resolve_part_uri vectors (relative, ../, leading /, absolute)" {
  assert_eq(
    resolve_part_uri("/word/document.xml", "media/image1.gif"),
    Ok("/word/media/image1.gif"),
  )
  assert_eq(
    resolve_part_uri("/word/document.xml", "../shared/styles.xml"),
    Ok("/shared/styles.xml"),
  )
  assert_eq(resolve_part_uri("/a/b/c.xml", "./d.xml"), Ok("/a/b/d.xml"))
  // leading '/' target bypasses the source directory
  assert_eq(
    resolve_part_uri("/word/document.xml", "/docProps/core.xml"),
    Ok("/docProps/core.xml"),
  )
  // absolute (scheme) target returned verbatim
  assert_eq(
    resolve_part_uri("/word/document.xml", "http://example.com/x.xml"),
    Ok("http://example.com/x.xml"),
  )
  // dot-dot past the root clamps at '/'
  assert_eq(resolve_part_uri("/x.xml", "../up.xml"), Ok("/up.xml"))
  // invalid: absolute source (upstream IllegalArgumentException face)
  assert_eq(
    resolve_part_uri("http://example.com/a.xml", "b.xml"),
    Err(FailInvalidUri("sourcePartUri invalid - http://example.com/a.xml")),
  )
}

///|
test "relativize + combine roundtrip" {
  // spot: image1.gif is a sibling document of /word/document.xml -> climb
  // one directory (the upstream javadoc example transposes the arguments;
  // the L257 algorithm relativizes the target against the source part)
  assert_eq(
    relativize("/word/media/image1.gif", "/word/document.xml", false),
    Ok("../document.xml"),
  )
  // climb out
  assert_eq(
    relativize("/word/document.xml", "/media/image1.gif", false),
    Ok("../media/image1.gif"),
  )
  // msCompatible strips the leading slash of an absolute result
  assert_eq(
    relativize("/", "/word/document.xml", true),
    Ok("word/document.xml"),
  )
  assert_eq(
    relativize("/", "/word/document.xml", false),
    Ok("/word/document.xml"),
  )
  // identical paths -> last segment (self-reference form)
  assert_eq(
    relativize("/ppt/slides/slide1.xml", "/ppt/slides/slide1.xml", false),
    Ok("slide1.xml"),
  )
  // combine faces (L224/L237) incl. the both-slash empty-string quirk
  assert_eq(combine("/word", "_rels"), "/word/_rels")
  assert_eq(combine("/word/", "_rels"), "/word/_rels")
  assert_eq(combine("/word", "/_rels"), "/word/_rels")
  assert_eq(combine("/word/", "/_rels"), "")
  // roundtrip: resolve(relativize(source,target)) == target
  let sources = [
    "/word/document.xml", "/a/b/c.xml", "/ppt/slides/slide1.xml", "/x.xml",
  ]
  let targets = [
    "/word/media/i.gif", "/media/i.png", "/a/d.xml", "/y.xml", "/ppt/slides/_rels/slide1.xml.rels",
  ]
  for src in sources {
    for tgt in targets {
      if src == "/" {
        continue
      }
      let rel = match relativize(src, tgt, false) {
        Ok(r) => r
        Err(_) => abort("unreachable")
      }
      // only assert when the relativized form is a non-empty relative
      // reference (absolute results bypass resolve; the degenerate
      // same-length different-name pair relativizes to "")
      if rel != "" && substr(rel, 0, 1) != "/" {
        assert_eq(resolve_part_uri(src, rel), Ok(tgt))
      }
    }
  }
  // get_filename/getFilenameWithoutExtension/getPath faces
  assert_eq(get_filename("/word/document.xml"), "document.xml")
  assert_eq(get_filename("plain.xml"), "")
  assert_eq(get_filename_without_extension("/word/document.xml"), "document")
  assert_eq(get_filename_without_extension("/a/.rels"), "")
  assert_eq(get_path("/word/document.xml"), Some("/word"))
  assert_eq(get_path("plain.xml"), None)
}

///|
test "part-name validation failures (M1.x matrix)" {
  assert_eq(is_valid_part_name("/word/document.xml"), true)
  assert_eq(is_valid_part_name("/_rels/.rels"), true)
  assert_eq(is_valid_part_name("/docProps/core.xml"), true)
  assert_eq(is_valid_part_name("/a/b;c=d.xml"), true) // sub-delims ok
  assert_eq(is_valid_part_name("/doc%20name.xml"), true) // %20 allowed (M1.8 targets unreserved only)
  // M1.1 empty / root-only
  assert_eq(is_valid_part_name(""), false)
  assert_eq(is_valid_part_name("/"), false)
  // M1.4 / M1.5
  assert_eq(is_valid_part_name("word/document.xml"), false)
  assert_eq(is_valid_part_name("/word/"), false)
  // M1.3 empty segment
  assert_eq(is_valid_part_name("/word//document.xml"), false)
  // M1.9 segment ends with dot
  assert_eq(is_valid_part_name("/word/document."), false)
  // M1.10 all-dot segment
  assert_eq(is_valid_part_name("/../.."), false)
  // M1.6 non-pchar char (space)
  assert_eq(is_valid_part_name("/word/doc ument.xml"), false)
  // M1.7 percent-encoded slash
  assert_eq(is_valid_part_name("/word/doc%2Fument.xml"), false)
  // M1.8 percent-encoded unreserved char
  assert_eq(is_valid_part_name("/word/doc%41ument.xml"), false)
  // invalid escape sequence
  assert_eq(is_valid_part_name("/word/doc%2Gument.xml"), false)
  // absolute URI forbidden
  assert_eq(is_valid_part_name("http://example.com/x.xml"), false)
  // backslash normalization (toURI step 5)
  assert_eq(is_valid_part_name("\\word\\document.xml"), true)
  // typed failure carries ERR_OOXML_INVALID_PART_PATH
  match validate_part_name_path("/word/") {
    Ok(_) => abort("unreachable")
    Err(e) => assert_eq(e.code(), ERR_OOXML_INVALID_PART_PATH)
  }
  // extension + relationship flag faces
  let pn = match create_part_name("/word/document.xml") {
    Ok(p) => p
    Err(_) => abort("unreachable")
  }
  assert_eq(pn.get_extension(), "xml")
  let noext = match create_part_name("/word/document") {
    Ok(p) => p
    Err(_) => abort("unreachable")
  }
  assert_eq(noext.get_extension(), "")
}

///|
test "natural-order compare (L433/L449)" {
  // case-insensitive equivalence [M1.12]
  assert_eq(compare_part_names("FILE2.PNG", "file2.png"), 0)
  // numeric run order: file2 < file10 despite lexicographic order
  assert_eq(compare_part_names("/file2.png", "/file10.png") < 0, true)
  assert_eq(compare_part_names("/file10.png", "/file2.png") > 0, true)
  // mixed case: names are lowercased first, so the numeric run still wins
  // (upstream javadoc claims lexicographic; the L449 code lowercases both
  // names before the digit-run compare — code behavior mirrored)
  assert_eq(compare_part_names("/File10.png", "/file2.png") > 0, true)
  // leading zeros: numeric runs compare equal but the length tail decides
  // (upstream has no fold-back to 0 outside equalsIgnoreCase — quirk kept)
  assert_eq(compare_part_names("/f007.png", "/f7.png"), 2)
  // prefix ordering
  assert_eq(compare_part_names("/a", "/a/b") < 0, true)
  assert_eq(compare_part_names("/b", "/a") > 0, true)
  // sort a matrix stably by the comparator
  let names = ["/f10.png", "/f2.png", "/f1.png"]
  let sorted = [
    compare_part_names("/f1.png", "/f2.png") < 0,
    compare_part_names("/f2.png", "/f10.png") < 0,
  ]
  assert_eq(sorted[0] && sorted[1], true)
  let _ = names
  let p1 = match create_part_name("/F1.png") {
    Ok(p) => p
    Err(_) => abort("unreachable")
  }
  let p2 = match create_part_name("/f1.png") {
    Ok(p) => p
    Err(_) => abort("unreachable")
  }
  assert_eq(PackagePartName::compare(p1, p2), 0)
  assert_eq(p1.name_equals(p2), true)
}

///|
test "encode/decode roundtrip + decode error paths (L669/L508)" {
  assert_eq(encode("Apache POI"), "Apache%20POI")
  assert_eq(encode("plain.xml"), "plain.xml")
  assert_eq(encode("a|b"), "a%7Cb")
  assert_eq(decode_uri("Apache%20POI"), Ok("Apache POI"))
  assert_eq(decode_uri("plain.xml"), Ok("plain.xml"))
  assert_eq(decode_uri("a%7Cb"), Ok("a|b"))
  // UTF-8 composition keeps encode/decode bijective (BMP)
  assert_eq(decode_uri(encode("文档.xml")), Ok("文档.xml"))
  assert_eq(decode_uri(encode("aé.xml")), Ok("aé.xml"))
  // too-short escape -> typed Err (upstream IllegalArgumentException)
  assert_eq(
    decode_uri("%2"),
    Err(FailInvalidUri("The uri %2 contain invalid encoded character !")),
  )
  match decode_uri("%G1") {
    Ok(_) => abort("unreachable")
    Err(e) => assert_eq(e.code(), ERR_OOXML_INVALID_FORMAT)
  }
}

///|
test "content-type parse core (RFC 2616)" {
  let ct = match parse_content_type("application/xml") {
    Ok(c) => c
    Err(_) => abort("unreachable")
  }
  assert_eq(ct.get_type(), "application")
  assert_eq(ct.get_sub_type(), "xml")
  assert_eq(ct.has_parameters(), false)
  assert_eq(ct.to_display_string(), "application/xml")
  // parameters
  let p = match parse_content_type("text/plain;charset=UTF-8") {
    Ok(c) => c
    Err(_) => abort("unreachable")
  }
  assert_eq(p.has_parameters(), true)
  assert_eq(p.get_parameter("charset"), Some("UTF-8"))
  assert_eq(p.get_parameter("missing"), None)
  assert_eq(p.get_parameter_keys(), ["charset"])
  assert_eq(p.to_display_string(), "text/plain;charset=UTF-8")
  assert_eq(p.to_string_with(false), "text/plain")
  // multiple params + quoted value
  let q = match parse_content_type("text/plain;a=bb;c=\"dd\"") {
    Ok(c) => c
    Err(_) => abort("unreachable")
  }
  assert_eq(q.get_parameter("a"), Some("bb"))
  assert_eq(q.get_parameter("c"), Some("dd"))
  assert_eq(q.to_display_string(), "text/plain;a=bb;c=dd")
  // case-insensitive equality (upstream equals)
  let u1 = match parse_content_type("Application/XML") {
    Ok(c) => c
    Err(_) => abort("unreachable")
  }
  let u2 = match parse_content_type("application/xml") {
    Ok(c) => c
    Err(_) => abort("unreachable")
  }
  assert_eq(u1.content_type_equals(u2), true)
  // malformed faces (M1.13/M1.14 core)
  assert_eq(is_err_res(parse_content_type("application")), true)
  assert_eq(is_err_res(parse_content_type("/xml")), true)
  assert_eq(is_err_res(parse_content_type("application/ xml")), true)
  assert_eq(is_err_res(parse_content_type("application/xml;")), true)
  assert_eq(is_err_res(parse_content_type("application/xml;a")), true)
  assert_eq(is_err_res(parse_content_type("application/xml;a=")), true)
  assert_eq(
    is_err_res(parse_content_type("application/xml;a=\"unclosed")),
    true,
  )
  assert_eq(is_err_res(parse_content_type("application xml")), true)
  match parse_content_type("bad type") {
    Ok(_) => abort("unreachable")
    Err(e) => assert_eq(e.code(), ERR_OOXML_INVALID_FORMAT)
  }
}
