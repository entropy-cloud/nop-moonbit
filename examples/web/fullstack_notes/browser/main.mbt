///|
/// Hydration entry: matches the SSR markup produced by rabbita/server
/// (component `notes_page`) and takes over interactivity. The document root
/// rendered server-side is the hydration mount point; the entry script is
/// referenced from the page head as `/index.js` (rabbita/server page_service
/// head patch, corpus fullstack-moonbit cmd/browser precedent).
#warnings("-alert_experimental")
fn main {
  @rabbita.new(@notes.notes_page).hydrate()
}
