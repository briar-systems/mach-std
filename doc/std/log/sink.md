[std](../README.md) / [log](README.md) / **sink**

# std.log.sink

serialized record sinks with direct atomic publication

Source: [`src/log/sink.mach`](../../../src/log/sink.mach)

Uses types from [`std.io.stream`](../io/stream.md), [`std.io.writer`](../io/writer.md), [`std.log.record`](record.md), [`std.sync.channel`](../sync/channel.md), [`std.sync.condition`](../sync/condition.md), [`std.sync.mutex`](../sync/mutex.md), [`std.sync.thread`](../sync/thread.md).

| Type | | |
| :--- | :--- | :--- |
| [`SinkError`](#sinkerror) | `tag` | every way a sink, a logger or one publication can fail |
| [`Created`](#created) | `def` | a made sink, or why it could not be made |
| [`Operation`](#operation) | `def` | a state operation's outcome |
| [`Aborted`](#aborted) | `def` | an abort's outcome: the undelivered records transferred to the caller |
| [`WriteStatus`](#writestatus) | `tag` | the outcome of one publication |
| [`WriteReport`](#writereport) | `rec` | offered is the full logical size before truncation persisted is the byte count confirmed by the adapter |
| [`Delivery`](#delivery) | `def` | whether a publication is written by its caller or handed to a queue |
| [`OverloadPolicy`](#overloadpolicy) | `def` | what a full queue does with another record |
| [`AdapterKind`](#adapterkind) | `def` | what a sink writes to |
| [`Contract`](#contract) | `rec` | target_atomic_limit is zero when the target offers no cross-process limit every direct adapter still serializes callbacks within this process |
| [`PublishFun`](#publishfun) | `def` | a custom sink's publish callback: its context and the encoded record |
| [`Sink`](#sink) | `rec` | sink ctx is borrowed and must outlive every publish publish callbacks must consume or copy the borrowed bytes before returning |
| [`Direct`](#direct) | `rec` | direct sinks must remain at a stable address and must not be copied in use reinitialization requires every current publication to stop first existing sinks retarget to the new adapter but retain their copied contract and must be discarded direct owns no resources and requires no destruction |
| [`QueuedRecord`](#queuedrecord) | `rec` | one encoded record held in a queued sink's storage |
| [`QueueStats`](#queuestats) | `rec` | a snapshot of a queued sink's counters |
| [`Queued`](#queued) | `rec` | queued and its caller-owned records remain stable through join |

| Functions | |
| :--- | :--- |
| [`message`](#message) | a static description of a failed sink, logger or publication |
| [`report`](#report) | assemble a write report |
| [`persisted`](#persisted) | a report for a publication the adapter fully confirmed |
| [`partial`](#partial) | a report for a publication the adapter confirmed only in part |
| [`failed`](#failed) | a report for a publication that failed |
| [`rejected`](#rejected) | a report for a publication nothing accepted, leaving the record with the caller |
| [`dropped`](#dropped) | a report for a record a queue discarded under OVERLOAD_DROP_NEW |
| [`enqueued`](#enqueued) | a report for a record a queue accepted for later publication |
| [`suppressed`](#suppressed) | a report for a record below the level that was never encoded |
| [`cause`](#cause) | the cause carried by a report, or none for the cases that have no failure |
| [`report_write`](#report_write) | fold a writer outcome into a report: the persisted prefix is kept and the writer's failure is the cause |
| [`contract_valid`](#contract_valid) | tell whether a delivery contract is consistent |
| [`queued_contract`](#queued_contract) | describe a bounded queued delivery contract |
| [`make`](#make) | construct a sink from an implementation and a validated contract |
| [`publish`](#publish) | publish one encoded record through a sink and check the adapter kept its contract |
| [`custom`](#custom) | ctx is borrowed and must outlive direct and every sink created from it the custom callback is serialized by direct before each invocation |
| [`from_writer`](#from_writer) | the writer value is copied while its ctx remains borrowed for every sink created from direct io writers report a failed call or a partial successful call |
| [`console`](#console) | consoles guarantee one in-process callback but no cross-process byte limit |
| [`file`](#file) | the caller owns the file handle and closes it only after sink use stops regular files guarantee one in-process callback but no cross-process limit |
| [`pipe_target_atomic_limit`](#pipe_target_atomic_limit) | the byte count a pipe write is atomic across processes on the build target |
| [`pipe`](#pipe) | linux pipe writes through 4096 bytes are cross-process atomic darwin exposes the posix minimum of 512 bytes through this contract windows anonymous byte pipes publish once but expose no portable byte limit the caller owns the pipe handle and closes it only after sink use stops |
| [`queued_with_config`](#queued_with_config) | initialize the queued sink in place: queued is address-bound and stays uninitialized after any refusal, with the channel released |
| [`queued`](#queued-1) | initialize a queued sink in place with the default worker thread configuration |
| [`queued_close_drain`](#queued_close_drain) | stop accepting records |
| [`queued_close_abort`](#queued_close_abort) | abort transfers every record still queued to caller storage in fifo order |
| [`queued_join`](#queued_join) | wait for the worker after close |
| [`queued_stats`](#queued_stats) | snapshot a queued sink's counters |
| [`queued_thread_error`](#queued_thread_error) | the native code of the worker's join failure, 0 when the join succeeded or has not run, ERROR_INVALID for a sink that was never made |
| [`queued_dnit`](#queued_dnit) | release the queue after a completed join |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `DELIVERY_DIRECT` | `Delivery` | `0` |  |
| `DELIVERY_BOUNDED_QUEUED` | `Delivery` | `1` |  |
| `OVERLOAD_REJECT_NEW` | `OverloadPolicy` | `0` |  |
| `OVERLOAD_DROP_NEW` | `OverloadPolicy` | `1` |  |
| `OVERLOAD_BLOCK` | `OverloadPolicy` | `2` |  |
| `ADAPTER_CONSOLE` | `AdapterKind` | `0` |  |
| `ADAPTER_PIPE` | `AdapterKind` | `1` |  |
| `ADAPTER_FILE` | `AdapterKind` | `2` |  |
| `ADAPTER_CUSTOM` | `AdapterKind` | `3` |  |

## Types

### SinkError

```mach
pub tag SinkError: u8 {
    invalid;
    contract;
    malformed;
    clock:     std.log.record.ClockError;
    encode:    std.log.record.EncodeError;
    too_large: usize;
    write:     WriteError;
    queue_full;
    queue_closed;
    open;
    unjoined;
    busy;
    queue:  std.sync.channel.StateError;
    thread: std.sync.thread.ThreadError;
}
```

every way a sink, a logger or one publication can fail

| Case | Payload | |
| :--- | :--- | :--- |
| `invalid` |  | a nil, uninitialized or malformed argument, or a sink that was never made |
| `contract` |  | the delivery contract's parameters are inconsistent |
| `malformed` |  | an adapter's report broke the delivery contract |
| `clock` | `std.log.record.ClockError` | the logger's clock could not be sampled. nothing was published |
| `encode` | `std.log.record.EncodeError` | the record could not be encoded. nothing was published |
| `too_large` | `usize` | the record exceeds the contract's max_record. payload is its size and nothing was published |
| `write` | `WriteError` | the adapter's write failed. payload carries the persisted prefix and the cause |
| `queue_full` |  | the bounded queue had no capacity under OVERLOAD_REJECT_NEW |
| `queue_closed` |  | the queue no longer accepts records |
| `open` |  | the queue must be closed before it is joined |
| `unjoined` |  | the queue must be joined before it is destroyed |
| `busy` |  | joiners are still waiting on the queue |
| `queue` | `std.sync.channel.StateError` | the queue refused a state operation |
| `thread` | `std.sync.thread.ThreadError` | the worker could not be spawned or joined |

### Created

```mach
pub def Created: res[Sink, SinkError]
```

a made sink, or why it could not be made

### Operation

```mach
pub def Operation: err[SinkError]
```

a state operation's outcome

### Aborted

```mach
pub def Aborted: res[usize, SinkError]
```

an abort's outcome: the undelivered records transferred to the caller

### WriteStatus

```mach
pub tag WriteStatus: u8 {
    persisted;
    partial:  SinkError;
    failed:   SinkError;
    rejected: SinkError;
    dropped;
    enqueued;
    suppressed;
}
```

the outcome of one publication. the cases that failed carry their cause

| Case | Payload | |
| :--- | :--- | :--- |
| `persisted` |  | every offered byte was confirmed by the adapter |
| `partial` | `SinkError` | the adapter confirmed a prefix and then stalled or failed |
| `failed` | `SinkError` | the adapter failed. the confirmed prefix may be zero |
| `rejected` | `SinkError` | nothing was accepted (too large, queue full or closed, or an encoding refusal). the caller retains the record |
| `dropped` |  | the queue discarded the record under OVERLOAD_DROP_NEW |
| `enqueued` |  | the queue accepted the record for later publication |
| `suppressed` |  | the record was below the level and never encoded |

### WriteReport

```mach
pub rec WriteReport {
    status:    WriteStatus;
    offered:   usize;
    persisted: usize;
    truncated: bool;
}
```

offered is the full logical size before truncation
persisted is the byte count confirmed by the adapter

| Field | Type | |
| :--- | :--- | :--- |
| `status` | `WriteStatus` | how the publication ended |
| `offered` | `usize` | bytes of the whole record |
| `persisted` | `usize` | bytes the adapter confirmed |
| `truncated` | `bool` | the record was shortened |

### Delivery

```mach
pub def Delivery: u8
```

whether a publication is written by its caller or handed to a queue

### OverloadPolicy

```mach
pub def OverloadPolicy: u8
```

what a full queue does with another record

### AdapterKind

```mach
pub def AdapterKind: u8
```

what a sink writes to

### Contract

```mach
pub rec Contract {
    delivery:            Delivery;
    max_record:          usize;
    oversize:            std.log.record.OversizePolicy;
    adapter:             AdapterKind;
    target_atomic_limit: usize;
    queue_capacity:      usize;
    overload:            OverloadPolicy;
    batch:               usize;
}
```

target_atomic_limit is zero when the target offers no cross-process limit
every direct adapter still serializes callbacks within this process

| Field | Type | |
| :--- | :--- | :--- |
| `delivery` | `Delivery` | direct or queued |
| `max_record` | `usize` | bytes a record may take |
| `oversize` | `std.log.record.OversizePolicy` | what happens to a longer one |
| `adapter` | `AdapterKind` | what the sink writes to |
| `target_atomic_limit` | `usize` | bytes the target keeps whole across processes, 0 for none |
| `queue_capacity` | `usize` | records a queued sink holds |
| `overload` | `OverloadPolicy` | what a full queue does |
| `batch` | `usize` | bytes of whole records a queue may hand over in one publication, 0 for a record at a time |

### PublishFun

```mach
pub def PublishFun: fun(ptr, *u8, usize) WriteReport
```

a custom sink's publish callback: its context and the encoded record

### Sink

```mach
pub rec Sink {
    ctx:        ptr;
    fn_publish: PublishFun;
    contract:   Contract;
}
```

sink ctx is borrowed and must outlive every publish
publish callbacks must consume or copy the borrowed bytes before returning

| Field | Type | |
| :--- | :--- | :--- |
| `ctx` | `ptr` | what fn_publish takes |
| `fn_publish` | `PublishFun` | publishes one record, or as many whole ones as contract.batch allows |
| `contract` | `Contract` | what the sink promises |

### Direct

```mach
pub rec Direct {
    lock:        std.sync.mutex.Mutex;
    adapter_ctx: ptr;
    fn_write:    PublishFun;
    writer:      std.io.writer.Writer;
    initialized: bool;
}
```

direct sinks must remain at a stable address and must not be copied in use
reinitialization requires every current publication to stop first
existing sinks retarget to the new adapter but retain their copied contract and must be discarded
direct owns no resources and requires no destruction

| Field | Type | |
| :--- | :--- | :--- |
| `lock` | `std.sync.mutex.Mutex` | serializes the callback |
| `adapter_ctx` | `ptr` | what fn_write takes |
| `fn_write` | `PublishFun` | the adapter's publish |
| `writer` | `std.io.writer.Writer` | the writer a writer adapter feeds |
| `initialized` | `bool` | an adapter has been set |

### QueuedRecord

```mach
pub rec QueuedRecord {
    data: [record.MAX_RECORD_BYTES]u8;
    len:  usize;
}
```

one encoded record held in a queued sink's storage

| Field | Type | |
| :--- | :--- | :--- |
| `data` | `[record.MAX_RECORD_BYTES]u8` | the record's bytes |
| `len` | `usize` | how many bytes of data are used |

### QueueStats

```mach
pub rec QueueStats {
    enqueued:  usize;
    persisted: usize;
    partial:   usize;
    failed:    usize;
    rejected:  usize;
    dropped:   usize;
    aborted:   usize;
    last:      WriteReport;
}
```

a snapshot of a queued sink's counters

| Field | Type | |
| :--- | :--- | :--- |
| `enqueued` | `usize` | records the queue accepted |
| `persisted` | `usize` | records the downstream sink fully persisted |
| `partial` | `usize` | records the downstream sink persisted only in part |
| `failed` | `usize` | records the downstream sink failed or refused |
| `rejected` | `usize` | records the queue refused |
| `dropped` | `usize` | records the queue discarded under OVERLOAD_DROP_NEW |
| `aborted` | `usize` | records handed back by queued_close_abort |
| `last` | `WriteReport` | the report of the latest downstream publication, which covers every record written in it |

### Queued

```mach
pub rec Queued {
    queue:       std.sync.channel.Channel[QueuedRecord];
    downstream:  *Sink;
    worker:      std.sync.thread.Thread;
    overload:    OverloadPolicy;
    enqueued:    i64;
    persisted:   i64;
    partial:     i64;
    failed:      i64;
    rejected:    i64;
    dropped:     i64;
    aborted:     i64;
    last:        WriteReport;
    lock:        std.sync.mutex.Mutex;
    state_lock:  std.sync.mutex.Mutex;
    joined:      std.sync.condition.Condition;
    initialized: bool;
    join_state:  i64;
    join_error:  std.sync.thread.ThreadError;
}
```

queued and its caller-owned records remain stable through join

| Field | Type | |
| :--- | :--- | :--- |
| `queue` | `std.sync.channel.Channel[QueuedRecord]` | records awaiting the worker |
| `downstream` | `*Sink` | the sink the worker publishes to |
| `worker` | `std.sync.thread.Thread` | the worker thread |
| `overload` | `OverloadPolicy` | what a full queue does |
| `enqueued` | `i64` | records accepted |
| `persisted` | `i64` | records written whole |
| `partial` | `i64` | records written in part |
| `failed` | `i64` | records the downstream failed |
| `rejected` | `i64` | records refused |
| `dropped` | `i64` | records dropped for room |
| `aborted` | `i64` | records given up unpublished |
| `last` | `WriteReport` | the latest publication's report |
| `lock` | `std.sync.mutex.Mutex` | guards the counters and last |
| `state_lock` | `std.sync.mutex.Mutex` | guards the join state |
| `joined` | `std.sync.condition.Condition` | signalled when the join settles |
| `initialized` | `bool` | queued_with_config succeeded |
| `join_state` | `i64` | how far the join has got |
| `join_error` | `std.sync.thread.ThreadError` | why the join failed |

## Functions

### message

```mach
pub fun message(e: SinkError) str
```

a static description of a failed sink, logger or publication

| Parameter | |
| :--- | :--- |
| `e` | the error |
| **returns** | static text |

### report

```mach
pub fun report(status: WriteStatus, offered: usize, persisted: usize, truncated: bool) WriteReport
```

assemble a write report

| Parameter | |
| :--- | :--- |
| `status` | the outcome |
| `offered` | the full logical size of the record |
| `persisted` | the bytes the adapter confirmed |
| `truncated` | whether the sink saw a shortened line |
| **returns** | the report |

### persisted

```mach
pub fun persisted(bytes: usize) WriteReport
```

a report for a publication the adapter fully confirmed

| Parameter | |
| :--- | :--- |
| `bytes` | the size offered and persisted |
| **returns** | the report |

### partial

```mach
pub fun partial(offered: usize, persisted_bytes: usize, error: SinkError) WriteReport
```

a report for a publication the adapter confirmed only in part

| Parameter | |
| :--- | :--- |
| `offered` | the full size offered |
| `persisted_bytes` | the confirmed prefix |
| `error` | why the rest was not persisted |
| **returns** | the report |

### failed

```mach
pub fun failed(offered: usize, persisted_bytes: usize, error: SinkError) WriteReport
```

a report for a publication that failed

| Parameter | |
| :--- | :--- |
| `offered` | the full size offered |
| `persisted_bytes` | the confirmed prefix, which may be zero |
| `error` | the cause |
| **returns** | the report |

### rejected

```mach
pub fun rejected(offered: usize, error: SinkError) WriteReport
```

a report for a publication nothing accepted, leaving the record with the caller

| Parameter | |
| :--- | :--- |
| `offered` | the full size offered |
| `error` | why it was refused |
| **returns** | the report, with nothing persisted |

### dropped

```mach
pub fun dropped(offered: usize) WriteReport
```

a report for a record a queue discarded under OVERLOAD_DROP_NEW

| Parameter | |
| :--- | :--- |
| `offered` | the full size offered |
| **returns** | the report, with nothing persisted |

### enqueued

```mach
pub fun enqueued(offered: usize) WriteReport
```

a report for a record a queue accepted for later publication

| Parameter | |
| :--- | :--- |
| `offered` | the full size offered |
| **returns** | the report, with nothing persisted yet |

### suppressed

```mach
pub fun suppressed() WriteReport
```

a report for a record below the level that was never encoded

| Parameter | |
| :--- | :--- |
| **returns** | the report, with nothing offered or persisted |

### cause

```mach
pub fun cause(r: WriteReport) opt[SinkError]
```

the cause carried by a report, or none for the cases that have no failure

| Parameter | |
| :--- | :--- |
| `r` | the report |
| **returns** | its failure, or none |

### report_write

```mach
pub fun report_write(len: usize, outcome: res[usize, WriteError]) WriteReport
```

fold a writer outcome into a report: the persisted prefix is kept and the
writer's failure is the cause. a short accept is the stalled prefix

| Parameter | |
| :--- | :--- |
| `len` | bytes of the record |
| `outcome` | what the writer answered |
| **returns** | the report |

### contract_valid

```mach
pub fun contract_valid(contract: Contract) bool
```

tell whether a delivery contract is consistent

| Parameter | |
| :--- | :--- |
| `contract` | the contract to check |
| **returns** | true when every enum is known, max_record is nonzero, within MAX_RECORD_BYTES and can hold a truncated line under OVERSIZE_TRUNCATE, batch is within MAX_RECORD_BYTES, and queue_capacity is zero exactly for direct delivery |

### queued_contract

```mach
pub fun queued_contract(max_record: usize, oversize: std.log.record.OversizePolicy, capacity: usize, overload: OverloadPolicy, adapter: AdapterKind, target_atomic_limit: usize) res[Contract, SinkError]
```

describe a bounded queued delivery contract

| Parameter | |
| :--- | :--- |
| `max_record` | bytes a record may take |
| `oversize` | what happens to a longer one |
| `capacity` | records the queue holds |
| `overload` | what a full queue does |
| `adapter` | what the downstream writes to |
| `target_atomic_limit` | bytes the target keeps whole, 0 for none |
| **returns** | the contract, or why it is refused |

### make

```mach
pub fun make(ctx: ptr, fn_publish: PublishFun, contract: Contract) Created
```

construct a sink from an implementation and a validated contract

| Parameter | |
| :--- | :--- |
| `ctx` | what fn_publish takes |
| `fn_publish` | publishes one record |
| `contract` | what the sink promises |
| **returns** | the sink, or why it is refused |

### publish

```mach
pub fun publish(sink: *Sink, data: *u8, len: usize) WriteReport
```

publish one encoded record through a sink and check the adapter kept its contract

| Parameter | |
| :--- | :--- |
| `sink` | the sink to publish through |
| `data` | the record's bytes, borrowed for the call |
| `len` | the byte count |
| **returns** | the report, failed with invalid for an unusable sink or data, rejected with too_large past the contract's max_record, failed with malformed when the adapter's report breaks the contract |

### custom

```mach
pub fun custom(direct: *Direct, ctx: ptr, fn_write: PublishFun, max_record: usize, oversize: std.log.record.OversizePolicy, target_atomic_limit: usize) Created
```

ctx is borrowed and must outlive direct and every sink created from it
the custom callback is serialized by direct before each invocation

| Parameter | |
| :--- | :--- |
| `direct` | the state to initialize |
| `ctx` | what fn_write takes |
| `fn_write` | publishes one record |
| `max_record` | bytes a record may take |
| `oversize` | what happens to a longer one |
| `target_atomic_limit` | bytes the target keeps whole, 0 for none |
| **returns** | the sink over direct, or why it is refused |

### from_writer

```mach
pub fun from_writer(direct: *Direct, output: std.io.writer.Writer, max_record: usize, oversize: std.log.record.OversizePolicy, target_atomic_limit: usize) Created
```

the writer value is copied while its ctx remains borrowed for every sink created from direct
io writers report a failed call or a partial successful call

| Parameter | |
| :--- | :--- |
| `direct` | the state to initialize |
| `output` | the writer to feed |
| `max_record` | bytes a record may take |
| `oversize` | what happens to a longer one |
| `target_atomic_limit` | bytes the target keeps whole, 0 for none |
| **returns** | the sink over direct, or why it is refused |

### console

```mach
pub fun console(direct: *Direct, stderr: bool, max_record: usize, oversize: std.log.record.OversizePolicy) Created
```

consoles guarantee one in-process callback but no cross-process byte limit

| Parameter | |
| :--- | :--- |
| `direct` | the state to initialize |
| `stderr` | standard error rather than standard output |
| `max_record` | bytes a record may take |
| `oversize` | what happens to a longer one |
| **returns** | the sink over direct, or why it is refused |

### file

```mach
pub fun file(direct: *Direct, output: std.io.stream.File, max_record: usize, oversize: std.log.record.OversizePolicy) Created
```

the caller owns the file handle and closes it only after sink use stops
regular files guarantee one in-process callback but no cross-process limit

| Parameter | |
| :--- | :--- |
| `direct` | the state to initialize |
| `output` | the open file |
| `max_record` | bytes a record may take |
| `oversize` | what happens to a longer one |
| **returns** | the sink over direct, or why it is refused |

### pipe_target_atomic_limit

```mach
pub fun pipe_target_atomic_limit() usize
```

the byte count a pipe write is atomic across processes on the build target

| Parameter | |
| :--- | :--- |
| **returns** | 512 on darwin, 0 on windows where no portable limit exists, 4096 on every other target |

### pipe

```mach
pub fun pipe(direct: *Direct, output: std.io.stream.File, max_record: usize, oversize: std.log.record.OversizePolicy) Created
```

linux pipe writes through 4096 bytes are cross-process atomic
darwin exposes the posix minimum of 512 bytes through this contract
windows anonymous byte pipes publish once but expose no portable byte limit
the caller owns the pipe handle and closes it only after sink use stops

| Parameter | |
| :--- | :--- |
| `direct` | the state to initialize |
| `output` | the pipe's write end |
| `max_record` | bytes a record may take |
| `oversize` | what happens to a longer one |
| **returns** | the sink over direct, or why it is refused |

### queued_with_config

```mach
pub fun queued_with_config(queued: *Queued, storage: *QueuedRecord, capacity: usize, downstream: *Sink, max_record: usize, oversize: std.log.record.OversizePolicy, overload: OverloadPolicy, config: *std.sync.thread.Config) Created
```

initialize the queued sink in place: queued is address-bound and stays
uninitialized after any refusal, with the channel released

the downstream sink and every borrowed adapter context outlive queued join
downstream publication failure is recorded and does not stop queue service

the worker publishes every record that is waiting at once, as far as the
downstream's contract allows a batch. while records come faster than that it lets
them gather for about half a millisecond, as finely as the host's timers allow,
or until the queue is half full

| Parameter | |
| :--- | :--- |
| `queued` | the sink state to initialize |
| `storage` | capacity record slots |
| `capacity` | records the queue holds |
| `downstream` | the sink the worker publishes to |
| `max_record` | bytes a record may take |
| `oversize` | what happens to a longer one |
| `overload` | what a full queue does |
| `config` | how the worker thread is made |
| **returns** | the sink over queued, or why it is refused |

### queued

```mach
pub fun queued(queued: *Queued, storage: *QueuedRecord, capacity: usize, downstream: *Sink, max_record: usize, oversize: std.log.record.OversizePolicy, overload: OverloadPolicy) Created
```

initialize a queued sink in place with the default worker thread configuration

| Parameter | |
| :--- | :--- |
| `queued` | the queue to initialize, which must stay at a stable address through join |
| `storage` | caller-owned storage for capacity records, which must outlive join |
| `capacity` | how many records the queue holds |
| `downstream` | the direct sink the worker publishes to, borrowed through join |
| `max_record` | the largest record accepted, at most the downstream's max_record |
| `oversize` | what to do with a record past max_record |
| `overload` | what to do when the queue is full |
| **returns** | the queued sink, or why it could not be made (see queued_with_config) |

### queued_close_drain

```mach
pub fun queued_close_drain(queued: *Queued) Operation
```

stop accepting records. the worker drains what was enqueued. idempotent

| Parameter | |
| :--- | :--- |
| `queued` | the queued sink |
| **returns** | how the close went |

### queued_close_abort

```mach
pub fun queued_close_abort(queued: *Queued, rejected_storage: *QueuedRecord, rejected_capacity: usize) Aborted
```

abort transfers every record still queued to caller storage in fifo order

records the worker has already taken, up to a batch of them, are published

| Parameter | |
| :--- | :--- |
| `queued` | the queued sink |
| `rejected_storage` | receives the records |
| `rejected_capacity` | how many records it holds |
| **returns** | the records transferred, or invalid when the storage cannot hold them (the queue keeps them) |

### queued_join

```mach
pub fun queued_join(queued: *Queued) Operation
```

wait for the worker after close. concurrent joins share one native join and
a failed join is replayed to every later caller
downstream callbacks must not join their own queue

| Parameter | |
| :--- | :--- |
| `queued` | the queued sink |
| **returns** | how the join went |

### queued_stats

```mach
pub fun queued_stats(queued: *Queued) QueueStats
```

snapshot a queued sink's counters

| Parameter | |
| :--- | :--- |
| `queued` | the queue to read |
| **returns** | the counters, all zero with a failed invalid last report for a nil queue, one never made or one already released |

### queued_thread_error

```mach
pub fun queued_thread_error(queued: *Queued) i64
```

the native code of the worker's join failure, 0 when the join succeeded or
has not run, ERROR_INVALID for a sink that was never made

| Parameter | |
| :--- | :--- |
| `queued` | the queued sink |
| **returns** | the native code, 0 or ERROR_INVALID |

### queued_dnit

```mach
pub fun queued_dnit(queued: *Queued) Operation
```

release the queue after a completed join. refused while joiners wait

| Parameter | |
| :--- | :--- |
| `queued` | the queued sink |
| **returns** | how the release went |

