// nop-ooxml OPC pure-logic bounded subset — package README (INV +
// upstream citations). See module README for the closed adjudication map
// and the fidelity/degradation table. Zero import (Closed Adjudication
// (c): the module's declared nop-core dep is consumed nowhere — WI11
// 「声明未消费」 registration; the upstream closed face touches only
// io.nop.commons / io.nop.api.core consumption points, replaced
// in-package).

// INV-O1: the relationship-type URI table is verbatim (upstream
// PackageRelationshipTypes.java, 132-line interface constants —
// CORE_PROPERTIES L36, CORE_PROPERTIES_ECMA376 L43, DIGITAL_SIGNATURE
// L50, CUSTOM_XML L104, IMAGE_PART L110, HYPERLINK_PART L122, STYLE_PART
// L128, VISIO_CORE_DOCUMENT L131; zero behavior — the table IS the face).
// INV-O2: MIME content-type defaults + the filename-extension map mirror
// ContentTypes.java (defaults L34-86; getContentTypeFromFileExtension
// L118-136: last-'.' extension, lowercase normalization, jpg/jpeg alias,
// unknown -> None/upstream null).
// INV-O3: OPC namespace URIs are verbatim (PackageNamespaces.java
// L30-50); TargetMode is the External/Internal enum (TargetMode.java
// L11) with a closed two-value text face.
// INV-O4: OfficeXmlRelation is the immutable type/rel/defaultName struct
// (OfficeXmlRelation.java L13-27; `type` renamed `rel_type` — MoonBit
// keyword, semantics unchanged); OfficeConstants faces are verbatim
// (relationship NS_* subtypes L11-25, EXPR_PREFIX/NS_EXT_PREFIX L27-28,
// XPL variable names).
// INV-O5: the error face carries verbatim ARG_* names and verbatim
// nop.err.ooxml.* / nop.err.excel.export.* code strings
// (OfficeErrors.java L34-51); the ErrorCode.define mechanism = host,
// projected to the typed OoxmlFail enum with code() recovery.
// INV-O6: part-name validation mirrors PackagePartName M1.1 (empty),
// absolute-URI ban, M1.4/M1.5 (slashes), M1.3 (empty segments), M1.9
// (segment ends '.'), M1.10 (all-dot segment), M1.6 (pchar-only), M1.7
// (no percent-encoded '/'|'\'), M1.8 (no percent-encoded unreserved) —
// hand-written over the string-path face (upstream java.net.URI ctor
// face; getPath() string is the whole face). createPartName carries the
// toURI step-5 backslash->slash normalization.
// INV-O7: compare mirrors compare(String,String) L449: equalsIgnoreCase
// -> 0, then case-folded natural order — digit runs compare numerically
// (BigInteger projected to Int64), else char-code diff, length tail.
// Leading-zero runs compare numerically equal but fall through to the
// length tail (upstream quirk kept). isRelationshipPartURI mirrors the
// ^.*/_rels/.*\.rels$ rule.
// INV-O8: getRelationshipPartName mirrors L541/L577: package root '/' ->
// /_rels/.rels; nested part -> dir + _rels + filename + .rels via
// combine; a relationship part is rejected; the upstream null-return
// path projects to typed Err.
// INV-O9: resolvePartUri mirrors L388: absolute source rejected;
// absolute-path target replaces the base path; relative target merges
// against the source part's directory and normalizes dot segments (RFC
// 3986 §5.2 projection of java.net.URI.resolve; '..' clamps at '/').
// relativizeURI mirrors L257/L377 incl. the msCompatible leading-slash
// strip and the identical-path last-segment form; combine mirrors
// L237 incl. the both-slash empty-string quirk.
// INV-O10: encode mirrors L669 (UTF-8 percent-encoding of bytes >= 0x80,
// '|' 0x7C and whitespace, uppercase hex); decodeURI mirrors L508 with
// UTF-8 byte-sequence composition (see degradation table); getFilename /
// getFilenameWithoutExtension / getPath mirror L171-199.
// INV-O11: ContentType parses RFC 2616 media types (token charset =
// 0x21-0x7E minus separators incl. '/'), parameters as an
// insertion-ordered pair list (deterministic projection of the upstream
// HashMap), equals-ignore-case on the full string form, getParameter /
// getParameterKeys / hasParameters faces (internal/ContentType.java).
