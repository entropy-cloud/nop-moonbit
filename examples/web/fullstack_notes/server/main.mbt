/// W8 fullstack_notes server entry: rabbita/server (which assembles a
/// moonback App internally) + warren workflow contract.
///
/// Run (native, Prod-like: WARREN_* unset — static assets come from the
/// adjacent dist/ when present, SSR "/" always renders the component):
///
///   cd examples/web/fullstack_notes && moon run --target native server
///
/// Warren dev (builds browser entry js + starts this server with the
/// WARREN_* env contract, W2 §4.2):
///
///   moon install moonbit-community/warren
///   cd examples/web/fullstack_notes && warren dev --browser-entry browser --server-entry server
///
/// Dual-scheduler Decision (docs/moonbit-guide/08-web-frameworks/
/// 08-fullstack-notes.md §Decision): postgres pgpool (standalone async
/// scheduler) is NOT wired here — both nesting directions crash at the first
/// cross-scheduler I/O primitive — so this example keeps the in-memory stub
/// source from @notes.

/// Prod port: warren dev overrides it via WARREN_PORT inside @server_rbt.
#warnings("-alert_experimental")
const DEFAULT_PORT : Int = 4300

///|
fn server_port() -> UInt16 {
  match @env.get_env_var("NOTES_PORT") {
    Some(text) => {
      let parsed : UInt? = try Some(@string.parse_uint(text)) catch { _ => None }
      parsed.map(fn(value : UInt) { value.to_uint16() }).unwrap_or(
        DEFAULT_PORT.to_uint16(),
      )
    }
    None => DEFAULT_PORT.to_uint16()
  }
}

///|
#warnings("-alert_experimental")
async fn main raise {
  let dist = @core_path.Path(@env.args()[0]).resolve().dirname()
  // Warren bundle integration (installed warren flow, "server" template):
  // `warren build --bundle` embeds the static assets into the executable via
  // @WARREN_LINK_FLAGS@ (server/moon.pkg.in); `@bundle.open_self()` reads
  // them back. Dev mode and non-bundled runs fall through to disk `dist`.
  let dev = @env.get_env_var("WARREN_MODE") == Some("DEV")
  let bundle = if dev { None } else { @bundle.open_self() }
  let assets = match bundle {
    Some(files) =>
      Some(
        async fn(rel_path : String) -> Bytes? { files.read(rel_path) },
      )
    None => None
  }
  defer {
    if bundle is Some(files) {
      files.close()
    }
  }
  let server = @server_rbt.Server(
    api=api_module(),
    component=@notes.notes_page,
    port=server_port(),
    dist~,
    assets?,
  )
  defer server.close()
  server.run_forever()
}
