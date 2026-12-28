// MoonBit module manifest for nop-dyn (WI13 nop-engines-formats).
name = "entropy-cloud/nop-dyn"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Dynamic-entity runtime model and validation pure-logic core for the nop platform port (WI13 nop-engines-formats): the closed three-layer dynamic entity model face (DynEntityMeta 17-field / DynPropMeta scalar closure / DynDomain 8-field per upstream _gen sources, field definition + type + constraint source), four relation types with the m2m middle-table two-slot conflict check (ERR_DYN_MIDDLE_ENTITY_CONFLICT), NopDynPage verbatim pageContent face + uiShow/uiControl hint fields, and the validation projection (mandatory projection, unknown stdSqlType explicit throw, precision defaults DECIMAL=38 others=100, isValidSqlName whitelist, checkDefaultValue five forbidden chars, virtual-table dynPropMapping validation) plus real/virtual read-write projection shapes. NO independent form model upstream (form lives in nop-form/nop-xui — not ported); no field-level enum validation upstream (dictName annotation projection only, enum runtime = host dict layer); dynamic ORM runtime/tenant cache = host."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-xdefs@0.1.0",
}
