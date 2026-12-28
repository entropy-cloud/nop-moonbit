// MoonBit module manifest for nop-ooxml (WI26 nop-engines-formats).
name = "entropy-cloud/nop-ooxml"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "OOXML (OPC package) pure-logic bounded subset for the nop platform port (WI26 nop-engines-formats): the zip/XML-free OPC closed face from nop-ooxml-common — relationship-type URI closed table, MIME content-type defaults + extension map, OPC namespace URIs, TargetMode, the OfficeXmlRelation type/rel/defaultName struct, office relationship constants/prefixes, the OfficeErrors error-code face, OPC part-name validation (M1.1/M1.3-M1.10) with case-insensitive natural-order compare, the PackagingURIHelper path faces (relationship part name _rels/.rels rule, resolve_part_uri relative-target resolution, relativize, combine, create_part_name, percent encode/decode) and the RFC 2616 media-type parse core. zip OPC container runtime, XML parse/generation (OfficeRelsPart/ContentTypesPart/OfficeRelationship are XNode-bound), the POI/docx4j-bound docx/xlsx/pptx high-level models and the markdown converters = host (Closed Adjudication (b)/(d)). nop-core declared-unconsumed per WI11 (Closed Adjudication (c): closed face has zero upstream nop-core consumption)."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
