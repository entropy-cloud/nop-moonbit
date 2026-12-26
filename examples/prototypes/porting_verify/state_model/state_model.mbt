/// porting_verify/state_model — 07-porting-difficulties/nop-chaos-flux/02-state-model.md §5
/// [V] 验证包：分域不可变快照状态树 + 写观察者（宿主显式注入，最小实现）。

///|
#derive(Eq, Debug)
pub(all) enum Value {
  VNull
  VBool(Bool)
  VInt(Int32)
  VStr(String)
}

///|
/// 状态树：分域不可变快照（候选 B）
#derive(Eq, Debug)
pub(all) struct DomainState {
  data : Map[String, Value] // 不可变纪律：apply 只带新 Map，不就地改
  revision : Int32 // 域内修订号（对齐 scope-store revision）
}

///|
#derive(Eq, Debug)
pub(all) struct StateTree {
  form : DomainState
  page : DomainState
  surface : DomainState
  scope : DomainState
  commit_seq : Int32 // 对齐 StoreWriteObserverRegistry.commitSeq
}

///|
#derive(Eq, Debug)
pub(all) struct Notification {
  domain : String
  paths : Array[String]
  revision : Int32
  commit_id : Int32
}

///|
/// INV-4：写观察者接口——宿主显式注入，kernel 零全局注册表
pub(open) trait StoreWriteObserver {
  fn on_write(Self, Notification) -> Unit
}

///|
pub fn StateTree::empty() -> StateTree {
  let blank : DomainState = { data: Map([]), revision: 0, }
  {
    form: blank,
    page: { data: Map([]), revision: 0, },
    surface: { data: Map([]), revision: 0, },
    scope: blank,
    commit_seq: 0,
  }
}

///|
pub(all) enum Action {
  Set(String, String, Value) // (domain, path, value)
}

///|
fn domain_of(tree : StateTree, domain : String) -> DomainState? {
  match domain {
    "form" => Some(tree.form)
    "page" => Some(tree.page)
    "surface" => Some(tree.surface)
    "scope" => Some(tree.scope)
    _ => None
  }
}

///|
/// 纯状态变换：state × action → state' + notifications
/// 写相同值直接返回原 state 与空通知（INV-S2）；写变化值返回「该域新分片
/// （revision+1）+ 单条 Notification」。
pub fn apply(
  self : StateTree,
  action : Action,
) -> (StateTree, Array[Notification]) {
  match action {
    Set(domain, path, value) =>
      match domain_of(self, domain) {
        None => (self, [])
        Some(prev) =>
          match prev.data.get(path) {
            Some(v) if v == value => (self, []) // INV-S2 短路
            _ => {
              let next_data : Map[String, Value] = Map([])
              for k, v in prev.data {
                next_data[k] = v
              }
              next_data[path] = value
              let next_domain : DomainState = {
                data: next_data,
                revision: prev.revision + 1,
              }
              let next : StateTree = {
                form: if domain == "form" {
                  next_domain
                } else {
                  self.form
                },
                page: if domain == "page" {
                  next_domain
                } else {
                  self.page
                },
                surface: if domain == "surface" {
                  next_domain
                } else {
                  self.surface
                },
                scope: if domain == "scope" {
                  next_domain
                } else {
                  self.scope
                },
                commit_seq: self.commit_seq + 1,
              }
              let notes = [
                {
                  domain,
                  paths: [path],
                  revision: next_domain.revision,
                  commit_id: next.commit_seq,
                },
              ]
              (next, notes)
            }
          }
      }
  }
}

///|
/// 组合面：变换 + 按注入观察者显式分发（per-instance，INV-S3）
pub struct ObserverSet {
  observers : Array[&StoreWriteObserver]
}

///|
pub fn ObserverSet::of(observers : Array[&StoreWriteObserver]) -> ObserverSet {
  { observers, }
}

///|
pub fn apply_with_observers(
  self : StateTree,
  action : Action,
  observers : ObserverSet,
) -> StateTree {
  let (next, notes) = apply(self, action)
  for note in notes {
    for o in observers.observers {
      o.on_write(note)
    }
  }
  next
}

///|
/// 测试用记录型观察者
pub struct Recorder {
  log : Array[Notification]
}

///|
impl StoreWriteObserver for Recorder with fn on_write(self, note) {
  self.log.push(note)
}

///|
fn replay_initial() -> StateTree {
  let tree = StateTree::empty()
  let (t1, _) = apply(tree, Set("scope", "user", VStr("u1")))
  let (t2, _) = apply(t1, Set("form", "amount", VInt(100)))
  t2
}

///|
test "同一 action 序列两次重放 state 与通知序列全等（INV-S1）" {
  let run = fn() -> (StateTree, Array[Notification]) {
    let tree = StateTree::empty()
    let (t1, n1) = apply(tree, Set("form", "a", VInt(1)))
    let (t2, n2) = apply(t1, Set("form", "a", VInt(2)))
    (t2, n1 + n2)
  }
  let (state_a, notes_a) = run()
  let (state_b, notes_b) = run()
  assert_eq(state_a, state_b)
  assert_eq(notes_a, notes_b)
  let _ = replay_initial()
}

///|
test "form 写入不推进 page/scope revision 且只发 1 条 form 域通知（INV-S2/INV-S4）" {
  let base = replay_initial()
  let page_rev = base.page.revision
  let scope_rev = base.scope.revision
  let (next, notes) = apply(base, Set("form", "amount", VInt(200)))
  assert_eq(notes.length(), 1)
  assert_eq(notes[0].domain, "form")
  assert_eq(next.form.revision, base.form.revision + 1)
  assert_eq(next.page.revision, page_rev)
  assert_eq(next.scope.revision, scope_rev)
  assert_eq(next.commit_seq, base.commit_seq + 1)
}

///|
test "写相同值零通知、state 恒等（INV-S2 短路）" {
  let base = replay_initial()
  let (next, notes) = apply(base, Set("form", "amount", VInt(100)))
  assert_eq(notes.length(), 0)
  assert_eq(next, base)
}

///|
test "同一 ObserverSet 注入两个独立 StateTree 变换，两条通知均到达（INV-S3）" {
  let rec = Recorder::{ log: [], }
  let observers = ObserverSet::of([rec])
  let _t_a = apply_with_observers(
    StateTree::empty(),
    Set("form", "x", VInt(1)),
    observers,
  )
  let _t_b = apply_with_observers(
    StateTree::empty(),
    Set("page", "y", VStr("s")),
    observers,
  )
  assert_eq(rec.log.length(), 2)
  assert_eq(rec.log[0].domain, "form")
  assert_eq(rec.log[1].domain, "page")
}
