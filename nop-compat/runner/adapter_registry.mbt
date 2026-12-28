/// nop-compat runner core — adapter registry (WI1 execution framework).
///
/// Registration/lookup table over the suite's driver-contract list. The
/// declared contracts come from the parsed `suite.json` driver list (14
/// surface/feature contracts in the frozen v1.0.0 mirror); concrete driver
/// implementations register against a declared contract and are captured
/// behind closures, so heterogeneous driver types share one table without
/// trait objects. WI1 ships the framework only — no concrete surface driver
/// (per-surface drivers belong to the per-capability roadmaps; external IO
/// stays with the host).
///
/// INV-WI1-R1: registry contracts come only from the parsed suite manifest
/// driver list (14 contracts in the pinned v1.0.0 mirror); a driver may
/// never register against an undeclared `<surface>:<feature>`.
/// INV-WI1-R2: one driver per contract — double registration is a
/// framework error, never a silent override.

///|
/// One declared driver contract, mirrored verbatim from the suite manifest
/// `drivers` list (`drivers/<surface>/<feature>.md` path pinned by the
/// suite parser).
pub(all) struct DriverContract {
  surface : String
  feature : String
  contract : String
}

///|
/// A registered driver slot. The registry captures a `Driver` behind two
/// closures at registration time (`supports` probe + `execute` entry), so
/// lookup returns a uniform value regardless of the concrete driver type.
pub(all) struct DriverSlot {
  supports : (String, String, String) -> Bool
  execute : (DriverRequest) -> Result[DriverOutput, String]
}

///|
/// The adapter registry: declared driver contracts (from the suite
/// manifest) keyed `<surface>:<feature>` plus the registered slots that
/// implement them. The keying mirrors the frozen case-id shape
/// `<surface>:<feature>#<scenario>` minus the scenario component.
pub(all) struct DriverRegistry {
  contracts : Map[String, DriverContract]
  slots : Map[String, DriverSlot]
}

///|
/// Contract key: `<surface>:<feature>` (the case-id prefix form).
fn contract_key(surface : String, feature : String) -> String {
  "\{surface}:\{feature}"
}

///|
/// Build an empty registry. Contracts are declared afterwards from a parsed
/// suite manifest via `declare_contracts`.
pub fn DriverRegistry::new() -> DriverRegistry {
  DriverRegistry::{ contracts: Map([]), slots: Map([]), }
}

///|
/// Declare the driver-contract list from a parsed suite manifest (the 14
/// contracts of the pinned v1.0.0 mirror). Duplicate `surface:feature`
/// declarations are rejected — the suite parser already enforces per-entry
/// shape; uniqueness across the list is a registry invariant.
pub fn DriverRegistry::declare_contracts(
  self : Self,
  suite : SuiteManifest,
) -> Result[Unit, String] {
  for d in suite.drivers {
    let key = contract_key(d.surface, d.feature)
    if self.contracts.contains(key) {
      return Err(
        "driver registry declares duplicate contract '\{key}' (\{d.contract})",
      )
    }
    self.contracts[key] = DriverContract::{
      surface: d.surface,
      feature: d.feature,
      contract: d.contract,
    }
  }
  Ok(())
}

///|
/// Register a driver implementation for a declared `surface/feature`
/// contract. Registration against an undeclared contract is rejected
/// (drivers may not invent surfaces); double registration is rejected
/// (one driver per contract — dispatch ambiguity is a framework error).
/// The `supports`/`execute` SPI follows the frozen runner `Driver` trait
/// (adapter_spi.mbt); an unsupported action stays a typed `Err`, which the
/// execution loop maps to `not-run(unsupported-backend)`.
pub fn[T : Driver] DriverRegistry::register(
  self : Self,
  surface : String,
  feature : String,
  driver : T,
) -> Result[Unit, String] {
  let key = contract_key(surface, feature)
  if !self.contracts.contains(key) {
    return Err(
      "driver registry has no declared contract '\{key}' — drivers may only register against the suite manifest driver list",
    )
  }
  if self.slots.contains(key) {
    return Err("driver registry already has a driver for '\{key}'")
  }
  let slot : DriverSlot = DriverSlot::{
    supports: fn(s, f, a) { driver.supports(s, f, a) },
    execute: fn(request) { driver.execute(request) },
  }
  self.slots[key] = slot
  Ok(())
}

///|
/// Look up the registered slot for a `surface/feature` pair (None when the
/// contract exists but no driver registered, or the contract is unknown).
pub fn DriverRegistry::lookup(
  self : Self,
  surface : String,
  feature : String,
) -> DriverSlot? {
  self.slots.get(contract_key(surface, feature))
}

///|
/// Number of declared driver contracts (14 in the pinned v1.0.0 mirror).
pub fn DriverRegistry::declared_contracts(self : Self) -> Int32 {
  self.contracts.length()
}

///|
/// Number of registered drivers.
pub fn DriverRegistry::registered_count(self : Self) -> Int32 {
  self.slots.length()
}

///|
/// Declared contracts with no registered driver, in declaration order of
/// the underlying map (per-surface drivers are future work by design).
pub fn DriverRegistry::missing_contracts(self : Self) -> Array[DriverContract] {
  let missing : Array[DriverContract] = []
  for key, c in self.contracts {
    if !self.slots.contains(key) {
      missing.push(c)
    }
  }
  missing
}

///|
/// True when every declared driver contract has a registered driver.
pub fn DriverRegistry::is_fully_registered(self : Self) -> Bool {
  self.registered_count() == self.declared_contracts()
}
