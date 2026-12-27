# cli:convert#record-mapping-xml-to-yaml

- Input is the real upstream `demo.record-mappings.xml` (nop-kernel-record-mapping test resources, Nop commit pinned in record-meta).
- The expected artifact `outputs[0]` pins the YAML form by full text + sha256 (`bytes-exact` nail via `text` + `sha256`); re-record if the loader/saver semantics change.
- Multi-extension note: the target file name must carry the `record-mappings.yaml` suffix (fileType is derived after the FIRST dot, e.g. `out.yaml` would resolve to type `yaml` which is not registered).
