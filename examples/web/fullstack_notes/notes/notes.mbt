/// W8 fullstack_notes: shared notes view model + stub seed + SSR component.
/// The same `notes_page` component is used by the server (rabbita SSR via
/// `rabbita/server`) and by the browser entry (`App::hydrate`), which is the
/// fullstack-moonbit corpus shape (shared/components) with upgraded
/// coordinates (moonbit-community/rabbita 0.20.0).

#derive(Eq, ToJson)
pub(all) struct Note {
  id : Int
  title : String
}

///|
/// In-memory stub seed (Dual-scheduler Decision: the real pgpool wiring is
/// rejected — see docs/moonbit-guide/08-web-frameworks/08-fullstack-notes.md
/// §Decision — so this example ships a stub data source).
pub fn stub_notes() -> @vector.Vector[Note] {
  @vector.Vector([
    { id: 1, title: "Set up moonback skeleton", },
    { id: 2, title: "SSR the notes list with rabbita", },
    { id: 3, title: "Hydrate from the browser entry", },
  ])
}

///|
/// Render the notes list items as <li> children (used by the SSR component;
/// kept separate so tests can assert the item rendering shape).
fn note_items(notes : @vector.Vector[Note]) -> Array[@html.Html] {
  notes.iter().collect().map(note => {
    @html.li(id="note-\{note.id}", @html.text(note.title))
  })
}

///|
/// Full notes page: SSR renders this synchronously from the stub seed; the
/// browser entry hydrates the same markup. The rendered <ul id="notes-list">
/// is the hydration anchor the client-side diff matches against.
pub fn notes_page() -> @rabbita.Val[@html.Html] {
  let list = @html.ul(id="notes-list", note_items(stub_notes()))
  @rabbita.Val::constant(
    @html.html(
      lang="en",
      [
        @html.head(@html.title("Fullstack Notes (W8)")),
        @html.body([@html.h1(id="page-title", "Notes"), list]),
      ],
    ),
  )
}
