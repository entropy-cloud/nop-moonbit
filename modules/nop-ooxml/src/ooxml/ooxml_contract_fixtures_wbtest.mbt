// WI7 named contract fixture groups (nop-engine-compat WI7, plan
// 2026-12-30-10500). Referenceable by group name for WI8/WI15; every vector
// carries an upstream line anchor (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2)
// and an evidence grade: [V] = verified against the pinned upstream source in
// this worktree's probes, [S] = upstream source citation only, [U] = honest
// unverified/derived note.
//
// Host-boundary fail-loud declaration (group FG-O0): the zip OPC container
// runtime (OfficePackage / *Part / IOfficeBinaryDataProcessor) and the
// docx/pptx high-level object models (POI/docx4j bindings) are HOST
// capabilities and are deliberately NOT implemented in this module — the
// package exposes only the zip/XML-independent OPC pure-logic face, so any
// docx/pptx object-model request fails loud by absence of API, never by a
// silent stub. Closed adjudication (b)/(d); channel-gap carrier: owner doc
// docs/moonbit-guide/05-nop-platform/data-formats-and-records.md § WI7.
//
// Fixture roster (authoritative list lives in modules/nop-ooxml/README.mbt.md
// "Contract fixture roster"):
//   FG-O0 host-boundary declaration          (README + this header; no code face)
//   FG-O1 ooxml-partname-validate            M1.x validation matrix
//   FG-O2 ooxml-partname-natural-order       numeric-segment + leading-zero quirk
//   FG-O3 ooxml-uri-roundtrip                resolve/relativize/combine incl. 2 javadoc-divergence pins
//   FG-O4 ooxml-content-type-rfc2616         parse/toString roundtrip
//   FG-O5 ooxml-closed-tables                relationship_types/content_types samples

///|
/// FG-O1 ooxml-partname-validate — upstream model/PackagePartName.java M1.1/
/// M1.3-M1.10. [V]
test "FG-O1 ooxml-partname-validate" {
  assert_eq(is_valid_part_name("/word/document.xml"), true)
  assert_eq(is_valid_part_name("/_rels/.rels"), true)
  // M1.1 empty / M1.4 no leading slash / M1.5 trailing slash
  assert_eq(is_valid_part_name(""), false)
  assert_eq(is_valid_part_name("word/document.xml"), false)
  assert_eq(is_valid_part_name("/word/"), false)
  // M1.3 empty segment / M1.10 all-dot segment
  assert_eq(is_valid_part_name("/word//document.xml"), false)
  assert_eq(is_valid_part_name("/../.."), false)
  // M1.6 non-pchar / M1.7 %2F / M1.8 percent-encoded unreserved
  assert_eq(is_valid_part_name("/word/doc ument.xml"), false)
  assert_eq(is_valid_part_name("/word/doc%2Fument.xml"), false)
  assert_eq(is_valid_part_name("/word/doc%41ument.xml"), false)
  // typed fail-loud reject (upstream InvalidFormatException face)
  match validate_part_name_path("/word/") {
    Ok(_) => abort("unreachable")
    Err(e) => assert_eq(e.code(), ERR_OOXML_INVALID_PART_PATH)
  }
}

///|
/// FG-O2 ooxml-partname-natural-order — upstream PackagePartName.compare
/// L433/L449. Quirks: (1) names are lowercased BEFORE the digit-run compare,
/// so the numeric segment wins even in mixed case (javadoc-divergence pin
/// D-O2); (2) leading-zero numeric runs compare numerically equal, then the
/// length tail decides with no fold-back to 0 (2 != 0 quirk, pin D-O3). [V]
test "FG-O2 ooxml-partname-natural-order" {
  assert_eq(compare_part_names("/file2.png", "/file10.png") < 0, true)
  // numeric run wins over lexicographic: f10 sorts after f2
  assert_eq(compare_part_names("/f10.png", "/f2.png") > 0, true)
  // mixed case: numeric still wins (code, not the javadoc's lexicographic)
  assert_eq(compare_part_names("/File10.png", "/file2.png") > 0, true)
  // leading-zero tail quirk: numerically equal -> longer raw run sorts later
  assert_eq(compare_part_names("/f007.png", "/f7.png"), 2)
  // case-insensitive equivalence
  assert_eq(compare_part_names("FILE2.PNG", "file2.png"), 0)
}

///|
/// FG-O3 ooxml-uri-roundtrip — upstream model/PackagingURIHelper.java
/// resolve L445/L460 / relativize L257 / combine L224/L237. Javadoc
/// divergence pins (code is the oracle): D-O1 relativizeURI javadoc example
/// transposes the arguments — relativize('/word/media/image1.gif',
/// '/word/document.xml') == '../document.xml' per the L257 algorithm; D-O2
/// the compare mixed-case pin is in FG-O2. Roundtrip law:
/// resolve(relativize(src,tgt), src) == tgt for non-empty relative results.
/// [V]
test "FG-O3 ooxml-uri-roundtrip" {
  // D-O1 pin [V: L257 algorithm; javadoc example transposed]
  assert_eq(
    relativize("/word/media/image1.gif", "/word/document.xml", false),
    Ok("../document.xml"),
  )
  // resolve vectors [V: L445/L460 java.net.URI.resolve semantics]
  assert_eq(
    resolve_part_uri("/word/document.xml", "media/image1.gif"),
    Ok("/word/media/image1.gif"),
  )
  assert_eq(
    resolve_part_uri("/word/document.xml", "../shared/styles.xml"),
    Ok("/shared/styles.xml"),
  )
  // roundtrip law [V]
  for src in ["/word/document.xml", "/a/b/c.xml", "/ppt/slides/slide1.xml"] {
    for tgt in ["/word/media/i.gif", "/media/i.png", "/a/d.xml"] {
      let rel = match relativize(src, tgt, false) {
        Ok(r) => r
        Err(_) => abort("unreachable")
      }
      if rel != "" && substr(rel, 0, 1) != "/" {
        assert_eq(resolve_part_uri(src, rel), Ok(tgt))
      }
    }
  }
  // combine incl. the both-slashes -> "" quirk (upstream L237 verbatim) [V]
  assert_eq(combine("/word", "_rels"), "/word/_rels")
  assert_eq(combine("/word/", "_rels"), "/word/_rels")
  assert_eq(combine("/word/", "/_rels"), "")
  // relationship part derivation [V: L541/L577]
  assert_eq(
    get_relationship_part_name("/word/document.xml"),
    Ok("/word/_rels/document.xml.rels"),
  )
  assert_eq(get_relationship_part_name("/"), Ok("/_rels/.rels"))
  // encode/decode roundtrip [V: L669/L508; UTF-8 byte-synthesis projection]
  let rt = match decode_uri(encode("doc name (1).xml")) {
    Ok(v) => v
    Err(_) => abort("unreachable")
  }
  assert_eq(rt, "doc name (1).xml")
}

///|
/// FG-O4 ooxml-content-type-rfc2616 — upstream model/internal/ContentType.java
/// (252 lines): type/subtype/parameters parse + deterministic toString
/// (insertion-order projection). [V]
test "FG-O4 ooxml-content-type-rfc2616" {
  let ct = match
    parse_content_type(
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml",
    ) {
    Ok(v) => v
    Err(_) => abort("unreachable")
  }
  assert_eq(ct.get_type(), "application")
  assert_eq(
    ct.get_sub_type(),
    "vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml",
  )
  // parameterized form: parse -> toString roundtrip (insertion order)
  let p = match parse_content_type("text/plain;charset=utf-8;boundary=xyz") {
    Ok(v) => v
    Err(_) => abort("unreachable")
  }
  assert_eq(p.has_parameters(), true)
  assert_eq(p.get_parameter("charset"), Some("utf-8"))
  assert_eq(p.to_display_string(), "text/plain;charset=utf-8;boundary=xyz")
  assert_eq(p.to_string_with(false), "text/plain")
  // typed fail-loud reject (upstream InvalidFormatException face)
  match parse_content_type("not-a-media-type") {
    Ok(_) => abort("unreachable")
    Err(e) => assert_eq(e.code(), ERR_OOXML_INVALID_FORMAT)
  }
}

///|
/// FG-O5 ooxml-closed-tables — upstream constants/PackageRelationshipTypes.java
/// L36-L131 + ContentTypes.java L34-86/L118-136: closed-table samples. [V]
test "FG-O5 ooxml-closed-tables" {
  assert_eq(
    CORE_DOCUMENT,
    "http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument",
  )
  assert_eq(
    CORE_PROPERTIES,
    "http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties",
  )
  assert_eq(
    THUMBNAIL,
    "http://schemas.openxmlformats.org/package/2006/relationships/metadata/thumbnail",
  )
  assert_eq(
    RELATIONSHIPS_PART,
    "application/vnd.openxmlformats-package.relationships+xml",
  )
  assert_eq(content_type_from_file_extension("pic.JPG"), Some(IMAGE_JPEG))
  assert_eq(content_type_from_file_extension("x.xml"), Some(XML))
  // closed extension table: docx has NO default entry (upstream null face)
  assert_eq(content_type_from_file_extension("x.docx"), None)
}
