/// nop-biz/interceptor：ORM 拦截器族投影（WI3 DELTA ⑥）。
///
/// 上游探针（READ-ONLY `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`
/// @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，已验为 HEAD 祖先；逐文件锚）：
/// - `nop-persistence/nop-orm/src/main/java/io/nop/orm/IOrmInterceptor.java` L14-50：
///   pre/post Save/Update/Delete + postReset/postLoad + preFlush/postFlush；
///   pre* 返回 ProcessResult（非 CONTINUE = 短路），post* 为 void（恒全部执行）。
/// - `support/MultiOrmInterceptor.java` L24+：聚合器——pre* 按列表序逐个调用，
///   首个非 CONTINUE 即短路返回；post* 全部逐个执行不短路。
/// - `interceptor/XplOrmInterceptor.java` L21+：event → entityName → List<IEvalAction>
///   三层映射 + `isEmpty` 面 + `setActions(event, actions)` 按 OrmConstants 事件词分发；
///   XPL 求值引擎 = 宿主注入闭包（repo 纪律：闭裁决，真实 XPL 编译不落本包）。
/// - `factory/XplOrmInterceptorLoader.java` L32-63：扫描 modules 的
///   `/moduleId/orm/app.orm-interceptor.xml`，按 event/entity 分组聚合后
///   **逐 entity 按 order 排序**（OrderedComparator.instance()）再落 actions。
///
/// 投影边界：真实 XPL DSL 解析（DslModelParser/VFS 扫描）= 宿主域——本包只接收
/// 已展开的 `InterceptorAction` 条目流并复现 loader 的分组+排序+分发语义。
///
/// INV-I1：拦截器按 order 升序分发（包内插入排序——lesson-14/ISS-0053：合同面
///   禁用平台 sort，nsr1 sortutil 先例同族）；同 order 保持登记序（稳定序）。
/// INV-I2：pre 族（PreSave/PreUpdate/PreDelete/PreFlush）首个非 Continue 即短路，
///   后续拦截器不执行（MultiOrmInterceptor L47-56 逐位对应）。
/// INV-I3：post 族（PostSave/PostUpdate/PostDelete/PostLoad/PostReset/PostFlush）
///   恒全部执行、不短路（MultiOrmInterceptor L74+ void 逐位对应）。
/// INV-I4：拦截器异常沿链上行不吞（上游异常即分发失败，无 CONTINUE 化）。
/// INV-I5：XPL 形态 = `XplOrmInterceptor`：event → entity → 按 order 排序的动作
///   闭包表；`is_empty` 逐层判定（上游 hasActions L39-48 同构）；entity 维度精确
///   匹配（含 "" 通配实体 = 全实体动作，loader 无 entity 区分位的最小投影）。

///|
/// ORM 拦截器事件族（IOrmInterceptor.java L14-50 方法面投影）
#derive(Eq, Debug)
pub(all) enum OrmEvent {
  PreSave
  PostSave
  PreUpdate
  PostUpdate
  PreDelete
  PostDelete
  PostLoad
  PostReset
  PreFlush
  PostFlush
}

///|
/// ProcessResult 投影：pre 族拦截器返回 Continue 继续 / Stop 短路
#derive(Eq, Debug)
pub(all) enum ProcessOutcome {
  Continue
  Stop
}

///|
/// 单拦截器：order 优先级 + 处理闭包（entity 名进，ProcessOutcome 出；
/// post 族闭包返回值被分发器忽略——INV-I3）
pub(all) struct OrmInterceptor {
  order : Int32
  name : String
  handle : (OrmEvent, String) -> ProcessOutcome raise BizError
}

///|
/// 包内稳定插入排序（INV-I1：合同面禁用平台 sort，lesson-14 同族）
fn[T] insertion_sort_by(arr : Array[T], key : (T) -> Int32) -> Array[T] {
  let out = arr.copy()
  for i = 1; i < out.length(); i = i + 1 {
    let item = out[i]
    let k = key(item)
    let mut j = i - 1
    while j >= 0 && key(out[j]) > k {
      out[j + 1] = out[j]
      j = j - 1
    }
    out[j + 1] = item
  }
  out
}

///|
/// pre 族分发（INV-I1/I2/I4）：按 order 升序逐个调用，首个 Stop 即返回 false
/// （后续拦截器不执行）；异常沿链上行。全部 Continue 返回 true。
pub fn dispatch_pre_event(
  interceptors : Array[OrmInterceptor],
  event : OrmEvent,
  entity_name : String,
) -> Bool raise BizError {
  let sorted = insertion_sort_by(interceptors, fn(i) { i.order })
  for ic in sorted {
    match (ic.handle)(event, entity_name) {
      Stop => return false
      Continue => ()
    }
  }
  true
}

///|
/// post 族分发（INV-I1/I3/I4）：按 order 升序恒全部执行，返回值忽略不短路。
pub fn dispatch_post_event(
  interceptors : Array[OrmInterceptor],
  event : OrmEvent,
  entity_name : String,
) -> Unit raise BizError {
  let sorted = insertion_sort_by(interceptors, fn(i) { i.order })
  for ic in sorted {
    let _ = (ic.handle)(event, entity_name)
  }
}

///|
/// XPL 单动作：order + 求值闭包（XPL 引擎 = 宿主注入，本包只承载编排）
pub(all) struct XplAction {
  order : Int32
  run : (String) -> Unit raise BizError
}

///|
/// XplOrmInterceptor 投影（XplOrmInterceptor.java L21 形）：event → entity →
/// 已按 order 排序的动作闭包表。由 `load_xpl_interceptor` 构造（loader 投影），
/// 不暴露字面构造（分组装载序 = 语义的一部分，INV-I5）。
pub struct XplOrmInterceptor {
  priv actions : Map[String, Map[String, Array[XplAction]]]
}

///|
/// 事件名 → OrmConstants 事件词（PRE_SAVE 等）投影：本侧以事件 enum 直键，
/// loader 词面（"preSave"/"postSave"…）在此归一。
fn event_key(event : OrmEvent) -> String {
  match event {
    PreSave => "preSave"
    PostSave => "postSave"
    PreUpdate => "preUpdate"
    PostUpdate => "postUpdate"
    PreDelete => "preDelete"
    PostDelete => "postDelete"
    PostLoad => "postLoad"
    PostReset => "postReset"
    PreFlush => "preFlush"
    PostFlush => "postFlush"
  }
}

///|
/// XplOrmInterceptorLoader.loadInterceptor 投影（L32-63）：把展开后的
/// action 条目流按 event → entity 分组，**逐 entity 按 order 稳定排序**
/// （OrderedComparator 位）；entity 维度保留声明序聚合（多模块同 entity 动作
/// 依条目流顺序，与上游 modules.forEach 聚合序同构）。
pub fn load_xpl_interceptor(
  entries : Array[InterceptorAction],
) -> XplOrmInterceptor {
  let grouped : Map[String, Map[String, Array[XplAction]]] = Map([])
  for e in entries {
    let emap = match grouped.get(event_key(e.event)) {
      Some(m) => m
      None => {
        let m : Map[String, Array[XplAction]] = Map([])
        grouped[event_key(e.event)] = m
        m
      }
    }
    let list = match emap.get(e.entity) {
      Some(l) => l
      None => {
        let l : Array[XplAction] = []
        emap[e.entity] = l
        l
      }
    }
    list.push(XplAction::{ order: e.order, run: e.run, })
  }
  for _, emap in grouped {
    for _, list in emap {
      let sorted = insertion_sort_by(list, fn(a) { a.order })
      let mut i = 0
      for a in sorted {
        list[i] = a
        i = i + 1
      }
    }
  }
  { actions: grouped, }
}

///|
/// InterceptorAction：loader 输入条目面（OrmInterceptorActionModel 投影：
/// event/entity/order/source；source = XPL 求值闭包 = 宿主注入）
pub(all) struct InterceptorAction {
  event : OrmEvent
  entity : String
  order : Int32
  run : (String) -> Unit raise BizError
}

///|
/// isEmpty（XplOrmInterceptor.isEmpty L39-48 同构：逐层非空判定）
pub fn XplOrmInterceptor::is_empty(self : XplOrmInterceptor) -> Bool {
  for _, emap in self.actions {
    for _, list in emap {
      if list.length() > 0 {
        return false
      }
    }
  }
  true
}

///|
/// XPL 拦截器事件分发：该 event+entity 名下动作按已排序序执行（闭包异常上行）。
/// 返回 Continue/Stop：pre 族无动作或全部执行完 = Continue；动作闭包返回 Stop
/// 语义由包装器翻译——XPL 动作本身为 void（IEvalAction 无返回），XplOrmInterceptor
/// 作为 IOrmInterceptor 实现时 pre* 恒 CONTINUE（上游 XplOrmInterceptor 未覆写
/// pre* 返回面）→ 本分发恒 Continue；仅做动作编排。
pub fn XplOrmInterceptor::dispatch(
  self : XplOrmInterceptor,
  event : OrmEvent,
  entity_name : String,
) -> Unit raise BizError {
  match self.actions.get(event_key(event)) {
    None => ()
    Some(emap) =>
      match emap.get(entity_name) {
        Some(list) =>
          for a in list {
            (a.run)(entity_name)
          }
        None => ()
      }
  }
}

///|
/// 聚合为通用 OrmInterceptor（MultiOrmInterceptor 单元素形态）：pre 族经
/// dispatch 编排后恒 Continue（上游 XplOrmInterceptor 无 pre* 短路覆写）。
pub fn XplOrmInterceptor::to_interceptor(
  self : XplOrmInterceptor,
  order : Int32,
) -> OrmInterceptor {
  {
    order,
    name: "xpl-orm-interceptor",
    handle: fn(event, entity) -> ProcessOutcome raise BizError {
      let _ = entity
      XplOrmInterceptor::dispatch(self, event, entity)
      Continue
    },
  }
}
