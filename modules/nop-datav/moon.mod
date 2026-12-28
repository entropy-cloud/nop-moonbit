// MoonBit module manifest for nop-datav (WI16 nop-engines-formats).
name = "entropy-cloud/nop-datav"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Data-visualization pure-logic core for the nop platform port (WI16 nop-engines-formats): Dashboard/Screen/AlertRule/ReportTask configuration model faces (Closed Adjudication (a)-(d)) with layoutConfig/paramConfig/snapshotContent carried as opaque JSON text and *Component form fields excluded (host), the AlertThresholdComparator pure comparator semantics (gt/gte/lt/lte/eq/neq/between over a consistent Int64/Double numeric projection, closed between interval, explicit error triple — Closed Adjudication (c)) and the ScreenLayoutParser explicit-fail layout validation (EInvalidScreenLayout/EWidgetUnknownComponent/EWidgetOutOfBounds, no silent degrade — Closed Adjudication (f)), plus the snapshot projection face (snapshot_version int, 0 = draft; Dashboard.publishedVersion <-> snapshot row — Closed Adjudication (e)). Chart rendering, alert evaluator/scheduler/aggregator/state runtime, report scheduler/delivery/notification, storage and resource-version services, web/dao/app/codegen = host."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
