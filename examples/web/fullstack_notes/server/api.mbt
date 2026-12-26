/// W8 TypedKey DI assembly point: the notes store is provided under a
/// moonback TypedKey during module initialization and resolved back through
/// `require` (same shape the W7 §9 pool-TypedKey hand-off prescribed; the
/// pool itself is rejected by the Dual-scheduler Decision, so the store here
/// is the in-memory stub).

///|
extenum @moonback.TypedBox += {
  NotesStoreDependency(NotesStore)
}

///|
/// App-level TypedKey for the notes store (moonback DI: Int32 identity +
/// explicit box/unbox into TypedBox, W2 §3.5).
let notes_store_key : @moonback.TypedKey[NotesStore] = @moonback.TypedKey::TypedKey(
  name="fullstack_notes.store",
  box=store => NotesStoreDependency(store),
  unbox=boxed => {
    match boxed {
      NotesStoreDependency(store) => Some(store)
      _ => None
    }
  },
)

///|
/// In-memory stub notes store (seeded from the shared stub list; mutable so
/// a future write route could append without changing assembly).
pub(all) struct NotesStore {
  items : Array[@notes.Note]
}

///|
fn NotesStore::from_seed() -> NotesStore {
  { items: @notes.stub_notes().iter().collect(), }
}

///|
fn NotesStore::list(self : NotesStore) -> Array[@notes.Note] {
  self.items
}

///|
fn NotesStore::count(self : NotesStore) -> Int32 {
  self.items.length()
}

///|
/// API + DI assembly module: provide the store under the TypedKey, resolve it
/// back with `require` (the resolution route asserted by the tests), then
/// register the JSON routes on top of it.
pub fn api_module() -> @moonback.Module {
  ctx => {
    ctx.provide(notes_store_key, NotesStore::from_seed())
    let store : NotesStore = ctx.require(notes_store_key)
    ctx.get("/api/notes", (_req, res) => {
      let payload : @json.Json = @json.Json::object({
        "notes": @json.to_json(store.list()),
        "count": @json.Json::number(store.count().to_double()),
      })
      res.send_json(payload)
    })
    ctx.get("/api/di/notes-count", (_req, res) => {
      let payload : @json.Json = @json.Json::object({
        "key": @json.Json::string(notes_store_key.name()),
        "resolved": @json.Json::boolean(true),
        "count": @json.Json::number(store.count().to_double()),
      })
      res.send_json(payload)
    })
  }
}
