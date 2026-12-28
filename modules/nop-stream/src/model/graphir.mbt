/// GraphIR model structs — projection of upstream
/// nop-stream-core/src/main/java/io/nop/stream/core/model/graph/ (17 files)
/// plus core/model pure contracts (JoinType/JoinMatch/JoinSideRecord).
/// Pure data: no operator instances, no executable objects; user logic is
/// retained as reference strings (bean names / xpl sources) inside params.

///|
/// GraphIR.runtimeFace requirements pure enum — mirrors upstream
/// GraphRequirement (21 values, declaration order is the canonical sort order).
pub(all) enum GraphRequirement {
  StatefulProcessing
  KeyedStateProcessing
  SplittableSource
  BundleFinalization
  StableInput
  TimeSortedInput
  StrictExactlyOnce
  EffectivelyOnce
  AtLeastOnce
  DurableCheckpoint
  IncrementalCheckpoint
  UnalignedCheckpoint
  TwoPhaseCommitSink
  StagedAtomicCommitSink
  OutboxEpochLogSink
  DistributedExecution
  RemoteStateService
  RescalableState
  ProtocolLevelMetrics
  SampledDataTracing
}

///|
/// Declaration-order ordinal (upstream enum ordinal — canonical sort key).
pub fn GraphRequirement::ordinal(self : GraphRequirement) -> Int32 {
  match self {
    StatefulProcessing => 0
    KeyedStateProcessing => 1
    SplittableSource => 2
    BundleFinalization => 3
    StableInput => 4
    TimeSortedInput => 5
    StrictExactlyOnce => 6
    EffectivelyOnce => 7
    AtLeastOnce => 8
    DurableCheckpoint => 9
    IncrementalCheckpoint => 10
    UnalignedCheckpoint => 11
    TwoPhaseCommitSink => 12
    StagedAtomicCommitSink => 13
    OutboxEpochLogSink => 14
    DistributedExecution => 15
    RemoteStateService => 16
    RescalableState => 17
    ProtocolLevelMetrics => 18
    SampledDataTracing => 19
  }
}

///|
pub fn GraphRequirement::name(self : GraphRequirement) -> String {
  match self {
    StatefulProcessing => "STATEFUL_PROCESSING"
    KeyedStateProcessing => "KEYED_STATE_PROCESSING"
    SplittableSource => "SPLITTABLE_SOURCE"
    BundleFinalization => "BUNDLE_FINALIZATION"
    StableInput => "STABLE_INPUT"
    TimeSortedInput => "TIME_SORTED_INPUT"
    StrictExactlyOnce => "STRICT_EXACTLY_ONCE"
    EffectivelyOnce => "EFFECTIVELY_ONCE"
    AtLeastOnce => "AT_LEAST_ONCE"
    DurableCheckpoint => "DURABLE_CHECKPOINT"
    IncrementalCheckpoint => "INCREMENTAL_CHECKPOINT"
    UnalignedCheckpoint => "UNALIGNED_CHECKPOINT"
    TwoPhaseCommitSink => "TWO_PHASE_COMMIT_SINK"
    StagedAtomicCommitSink => "STAGED_ATOMIC_COMMIT_SINK"
    OutboxEpochLogSink => "OUTBOX_EPOCH_LOG_SINK"
    DistributedExecution => "DISTRIBUTED_EXECUTION"
    RemoteStateService => "REMOTE_STATE_SERVICE"
    RescalableState => "RESCALABLE_STATE"
    ProtocolLevelMetrics => "PROTOCOL_LEVEL_METRICS"
    SampledDataTracing => "SAMPLED_DATA_TRACING"
  }
}

///|
/// GraphStateScope — durable-state ownership axis (5 values).
#derive(Eq, Debug)
pub(all) enum GraphStateScope {
  Keyed
  Operator
  Enumerator
  Reader
  Participant
}

///|
pub fn GraphStateScope::name(self : GraphStateScope) -> String {
  match self {
    Keyed => "KEYED"
    Operator => "OPERATOR"
    Enumerator => "ENUMERATOR"
    Reader => "READER"
    Participant => "PARTICIPANT"
  }
}

///|
pub fn parse_state_scope(name : String) -> GraphStateScope raise GraphIRError {
  match name {
    "KEYED" => Keyed
    "OPERATOR" => Operator
    "ENUMERATOR" => Enumerator
    "READER" => Reader
    "PARTICIPANT" => Participant
    _ =>
      raise EInvalidState(
        "GraphIR state decl contract: unknown scope '\{name}' (known values: key/operator/enumerator/reader/participant)",
      )
  }
}

///|
/// WI13 equi-join semantics declared by a join spec (core/model JoinType).
#derive(Eq, Debug)
pub(all) enum JoinType {
  Inner
  Left
  Right
  Full
}

///|
/// Outer semantics: left/right/full require unmatched-record completion.
pub fn JoinType::is_outer(self : JoinType) -> Bool {
  match self {
    Inner => false
    _ => true
  }
}

///|
/// WI13: one equi-join output — cross-side pair or outer completion with the
/// missing side None (D1=(a) final-value semantics: emit once, no retracts).
pub(all) struct JoinMatch[L, R] {
  left : L?
  right : R?
}

///|
/// WI13: one side-tagged record entering the equi-join. equi_key is the
/// pre-computed composite key (evaluated once by the DSL builder); matched is
/// the per-buffer-entry bookkeeping bit guarding single-emit outer completion.
pub(all) struct JoinSideRecord[T] {
  left : Bool
  equi_key : Jv
  payload : T
  mut matched : Bool
}

///|
/// IR structural typed-fail surface (upstream StreamException carriers in
/// GraphIRContracts / GraphIRFingerprint fail-closed paths).
pub(all) suberror GraphIRError {
  EInvalidRequirement(String)
  EInvalidState(String)
  EFailClosed(String)
}

///|
pub const IR_VERSION : Int32 = 2

///|
pub(all) struct EdgePartitioning {
  mut ty : String
  mut key_expr : String?
}

///|
pub(all) struct KeyingSpec {
  mut key_expr : String
  mut max_parallelism : Int32
}

///|
pub(all) struct WindowSpec {
  mut ty : String
  mut config : Map[String, Jv]
  mut emit : String
  mut allowed_lateness_ms : Int64?
  mut watermark : Map[String, Jv]
}

///|
pub(all) struct JoinSpec {
  mut window_ms : Int64?
  mut timeout_ms : Int64?
}

///|
pub(all) struct GraphStateDecl {
  mut name : String
  mut kind : String
  mut scope : String?
  mut owner : String?
  mut key_schema : String?
  mut value_schema : String?
  mut ttl_ms : Int64?
}

///|
pub(all) struct GraphPatternSpec {
  mut id : String
  mut operator_id : String?
  mut spec : Map[String, Jv]
  mut output : String?
}

///|
pub(all) struct GraphSourceSpec {
  mut id : String
  mut connector : String?
  mut params : Map[String, Jv]
  mut parallelism : Int32
  mut shardable : Bool
  mut outputs : Array[String]
}

///|
pub(all) struct GraphSinkSpec {
  mut id : String
  mut connector : String?
  mut params : Map[String, Jv]
  mut parallelism : Int32
  mut input : String?
  mut participant : Bool
  mut commit_protocol : String?
}

///|
/// IR operator node: kind is a declarative kind name; params retain bean/xpl
/// references as strings; identity = id; named streams via outputs/inputs.
pub(all) struct GraphNode {
  mut id : String
  mut kind : String?
  mut params : Map[String, Jv]
  mut shardable : Bool?
  mut keying : KeyingSpec?
  mut window : WindowSpec?
  mut join : JoinSpec?
  mut states : Array[String]
  mut parallelism : Int32
  mut parallelism_locked : Bool
  mut participant : Bool
  mut outputs : Array[String]
  mut input : String?
  mut inputs : Array[String]
}

///|
/// Named edge; partitioning is an edge attribute (no keyBy virtual nodes).
pub(all) struct GraphStream {
  mut id : String
  mut from_operator : String
  mut to_operator : String
  mut partitioning : EdgePartitioning?
  mut schema : String?
  mut output_tag : String?
  mut flow_control_policy : String?
  mut queue_capacity : Int32?
  mut receive_window : Int32?
  mut packet_size : Int32?
}

///|
/// GraphIR — the single source of truth for nop-stream semantics. Same
/// semantics normalize to a byte-identical canonical form (v2, IR_VERSION).
pub(all) struct GraphIR {
  mut version : Int32
  mut operators : Array[GraphNode]
  mut streams : Array[GraphStream]
  mut sources : Array[GraphSourceSpec]
  mut sinks : Array[GraphSinkSpec]
  mut states : Array[GraphStateDecl]
  mut requirements : Array[GraphRequirement]
  mut patterns : Array[GraphPatternSpec]
  mut lifecycle : Map[String, Jv]?
}

///|
pub fn GraphIR::new() -> GraphIR {
  {
    version: IR_VERSION,
    operators: [],
    streams: [],
    sources: [],
    sinks: [],
    states: [],
    requirements: [],
    patterns: [],
    lifecycle: None,
  }
}

///|
pub fn GraphNode::new(id : String, kind : String?) -> GraphNode {
  {
    id,
    kind,
    params: Map([]),
    shardable: None,
    keying: None,
    window: None,
    join: None,
    states: [],
    parallelism: 1,
    parallelism_locked: false,
    participant: false,
    outputs: [],
    input: None,
    inputs: [],
  }
}

///|
pub fn GraphStream::new(id : String, from : String, to : String) -> GraphStream {
  {
    id,
    from_operator: from,
    to_operator: to,
    partitioning: None,
    schema: None,
    output_tag: None,
    flow_control_policy: None,
    queue_capacity: None,
    receive_window: None,
    packet_size: None,
  }
}
