# cli:convert#record-mapping-yaml-to-xml

- Input is the real upstream `demo.record-mappings.yaml` (nop-kernel-record-mapping test resources; probe copy byte-identical; Nop commit pinned in record-meta).
- Expected artifact `outputs[0]` pins the XML form by full text + sha256 (bytes-exact nail); re-record if loader/saver semantics change.
- Reverse direction of the xml-to-yaml sibling case; same multi-extension naming rule (target suffix must carry the full `record-mappings.xml` type segment).
