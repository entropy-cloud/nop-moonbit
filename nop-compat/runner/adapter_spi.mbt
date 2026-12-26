/// nop-compat runner core — adapter SPI (owner doc §3.2/§6).
///
/// The runner core never touches the host environment directly: driver
/// execution (per surface/feature/action dispatch) and suite file access go
/// through the two traits below, so file-mode and embed-mode share one
/// interface and every backend (wasm / wasm-gc / js / native) can plug in
/// its own reader.

///|
/// A structured driver request: the external action to execute plus its
/// parameters and the case input files (already read through `FsReader`).
pub(all) struct DriverRequest {
  surface : String
  feature : String
  action : String
  params : Json
  files : Map[String, String]
}

///|
/// A structured driver output: the step output JSON value plus optional
/// envelope extras (HTTP status, raw text when a text/bytes comparator is
/// declared).
pub(all) struct DriverOutput {
  status : Int32?
  body : Json
  raw : String?
}

///|
/// Driver-execution SPI: one driver implementation per surface/feature,
/// dispatching the case-declared external action.
pub trait Driver {
  fn supports(self : Self, surface : String, feature : String, action : String) -> Bool
  fn execute(self : Self, request : DriverRequest) -> Result[
    DriverOutput,
    String,
  ]
}

///|
/// Suite-file access abstraction: file-mode backs it with a real
/// filesystem; embed-mode backs it with the generated embed table.
pub trait FsReader {
  fn read_file(self : Self, path : String) -> Result[String, String]
  fn exists(self : Self, path : String) -> Result[Bool, String]
}

///|
/// Action dispatch through a driver. An unsupported surface/feature/action
/// is a typed Err so the caller maps it to `unsupported-backend`.
pub fn[T : Driver] dispatch(
  driver : T,
  request : DriverRequest,
) -> Result[DriverOutput, String] {
  if !driver.supports(request.surface, request.feature, request.action) {
    return Err(
      "no driver for action '\{request.action}' on \{request.surface}/\{request.feature}",
    )
  }
  driver.execute(request)
}

///|
/// Read a suite file through any FsReader (file-mode and embed-mode share
/// this single interface).
pub fn[T : FsReader] read_suite_file(
  reader : T,
  path : String,
) -> Result[String, String] {
  reader.read_file(path)
}

///|
/// Probe suite file existence through any FsReader.
pub fn[T : FsReader] suite_file_exists(
  reader : T,
  path : String,
) -> Result[Bool, String] {
  reader.exists(path)
}

///|
/// In-memory FsReader over the generated embed table (embed-mode); lookup
/// paths are the suite-relative paths recorded by the generator.
pub(all) struct EmbedReader {
  files : Map[String, String]
}

///|
/// Build an EmbedReader from an already-validated embed table.
pub fn embed_reader_of(table : EmbedTable) -> EmbedReader {
  let files : Map[String, String] = Map([])
  for f in table.files {
    files[f.path] = f.content
  }
  EmbedReader::{ files, }
}

///|
impl FsReader for EmbedReader with fn read_file(self, path) {
  match self.files.get(path) {
    Some(content) => Ok(content)
    None => Err("embedded suite has no file '\{path}'")
  }
}

///|
impl FsReader for EmbedReader with fn exists(self, path) {
  match self.files.get(path) {
    Some(_) => Ok(true)
    None => Ok(false)
  }
}
