[std](README.md) / **log**

# std.log

atomic structured logging with explicit record and sink contracts

Source: [`src/log.mach`](../../src/log.mach)

Uses types from [`std.chrono.time`](chrono/time.md), [`std.io.writer`](io/writer.md), [`std.log.record`](log/record.md), [`std.log.sink`](log/sink.md), [`std.sync.mutex`](sync/mutex.md).

| Type | | |
| :--- | :--- | :--- |
| [`Line`](#line) | `rec` | memory for lines longer than MAX_RECORD_BYTES, which loggers use one at a time |
| [`Logger`](#logger) | `rec` | the sink, the borrowed clock context and the line must outlive the logger |
| [`Made`](#made) | `def` | a made logger, or why it could not be made |

| Functions | |
| :--- | :--- |
| [`line_make`](#line_make) | describe memory for long lines |
| [`logger`](#logger-1) | make a logger that writes records at min_level and above to output |
| [`logger_with_format`](#logger_with_format) | make a logger that writes its records in a format |
| [`logger_with_line`](#logger_with_line) | make a logger for a sink that takes records longer than MAX_RECORD_BYTES |
| [`logger_set_level`](#logger_set_level) | change the logger's minimum level, ignored for a nil logger or a level past OFF |
| [`emit`](#emit) | encode and publish one record |
| [`write_at`](#write_at) | publish one record stamped with a caller-supplied time, sampling no clock |
| [`write`](#write) | stamp and publish |
| [`set_level`](#set_level) | messages below this level are suppressed before timestamp sampling |
| [`set_writer`](#set_writer) | the writer ctx is borrowed and must outlive every subsequent global log call the pair changes under out_lock, so a concurrent log call sees the old pair or the new one |
| [`debug_report`](#debug_report) | write a message at DEBUG through the global writer and report the outcome |
| [`info_report`](#info_report) | write a message at INFO through the global writer and report the outcome |
| [`warn_report`](#warn_report) | write a message at WARN through the global writer and report the outcome |
| [`error_report`](#error_report) | write a message at ERROR through the global writer and report the outcome |
| [`debug`](#debug) | write a message at DEBUG through the global writer, discarding the report |
| [`info`](#info) | write a message at INFO through the global writer, discarding the report |
| [`warn`](#warn) | write a message at WARN through the global writer, discarding the report |
| [`error`](#error) | write a message at ERROR through the global writer, discarding the report |

---

## Types

### Line

```mach
pub rec Line {
    data: *u8;
    cap:  usize;
    lock: std.sync.mutex.Mutex;
}
```

memory for lines longer than MAX_RECORD_BYTES, which loggers use one at a time

it has a stable address and outlives every logger made with it

| Field | Type | |
| :--- | :--- | :--- |
| `data` | `*u8` | the bytes, borrowed |
| `cap` | `usize` | how many there are, and so the longest line |
| `lock` | `std.sync.mutex.Mutex` | held while a line is in data |

### Logger

```mach
pub rec Logger {
    output:    *std.log.sink.Sink;
    clock:     std.log.record.Clock;
    min_level: i64;
    format:    std.log.record.Format;
    line:      *Line;
}
```

the sink, the borrowed clock context and the line must outlive the logger

| Field | Type | |
| :--- | :--- | :--- |
| `output` | `*std.log.sink.Sink` | the sink records are published to |
| `clock` | `std.log.record.Clock` | where each record is stamped from |
| `min_level` | `i64` | records below it are not published |
| `format` | `std.log.record.Format` | how records are written, logfmt unless the logger is made otherwise |
| `line` | `*Line` | where records longer than MAX_RECORD_BYTES are encoded, nil when the sink takes none |

### Made

```mach
pub def Made: res[Logger, std.log.sink.SinkError]
```

a made logger, or why it could not be made

## Functions

### line_make

```mach
pub fun line_make(data: *u8, cap: usize) Line
```

describe memory for long lines

| Parameter | |
| :--- | :--- |
| `data` | the bytes, borrowed |
| `cap` | how many there are, and so the longest line |
| **returns** | the line memory |

### logger

```mach
pub fun logger(output: *std.log.sink.Sink, clock: std.log.record.Clock, min_level: std.log.record.Level) Made
```

make a logger that writes records at min_level and above to output

| Parameter | |
| :--- | :--- |
| `output` | the sink, which must outlive the logger |
| `clock` | the clock records are stamped with, borrowed for the logger's life |
| `min_level` | the least level written |
| **returns** | the logger. invalid for a nil sink, an invalid clock or a level past OFF, contract for a sink whose contract is inconsistent |

### logger_with_format

```mach
pub fun logger_with_format(output: *std.log.sink.Sink, clock: std.log.record.Clock, min_level: std.log.record.Level, format: std.log.record.Format) Made
```

make a logger that writes its records in a format

| Parameter | |
| :--- | :--- |
| `output` | the sink, which must outlive the logger |
| `clock` | the clock records are stamped with, borrowed for the logger's life |
| `min_level` | the least level written |
| `format` | how records are written |
| **returns** | the logger, or a refusal as logger gives. invalid also for an unknown format, and contract for a sink that truncates records to less than min_truncated gives for the format, or that takes records longer than MAX_RECORD_BYTES |

### logger_with_line

```mach
pub fun logger_with_line(output: *std.log.sink.Sink, clock: std.log.record.Clock, min_level: std.log.record.Level, format: std.log.record.Format, line: *Line) Made
```

make a logger for a sink that takes records longer than MAX_RECORD_BYTES

a shorter record is encoded on its writer's stack, as in any logger. a longer one
goes into line, so threads that write long records wait for each other

| Parameter | |
| :--- | :--- |
| `output` | the sink, which must outlive the logger |
| `clock` | the clock records are stamped with, borrowed for the logger's life |
| `min_level` | the least level written |
| `format` | how records are written |
| `line` | memory for the longest record the sink takes, borrowed for the logger's life and free to be shared with others. nil for none |
| **returns** | the logger, or a refusal as logger_with_format gives. contract also for a line shorter than the sink's max_record where that is more than MAX_RECORD_BYTES |

### logger_set_level

```mach
pub fun logger_set_level(log: *Logger, level: std.log.record.Level)
```

change the logger's minimum level, ignored for a nil logger or a level past OFF

| Parameter | |
| :--- | :--- |
| `log` | the logger to change |
| `level` | records below this level are suppressed from now on |

### emit

```mach
pub fun emit(log: *Logger, entry: *std.log.record.Record) std.log.sink.WriteReport
```

encode and publish one record. the report's offered count is the full
record's size and truncated tells whether the sink saw a shortened line

| Parameter | |
| :--- | :--- |
| `log` | the logger |
| `entry` | the record |
| **returns** | what became of it |

### write_at

```mach
pub fun write_at(log: *Logger, timestamp: std.chrono.time.Time, level: std.log.record.Level, message: str, fields: *std.log.record.Field, field_count: usize) std.log.sink.WriteReport
```

publish one record stamped with a caller-supplied time, sampling no clock

| Parameter | |
| :--- | :--- |
| `log` | the logger to write through |
| `timestamp` | the time recorded in the line, at the logger clock's precision |
| `level` | the record's level |
| `message` | the record's message |
| `fields` | the record's fields, borrowed for the call |
| `field_count` | how many fields are at fields |
| **returns** | the write report emit gives, failed with invalid for a nil logger |

### write

```mach
pub fun write(log: *Logger, level: std.log.record.Level, message: str, fields: *std.log.record.Field, field_count: usize) std.log.sink.WriteReport
```

stamp and publish. a clock that cannot be sampled fails the write and
publishes nothing, since a record is never given a time it did not have

| Parameter | |
| :--- | :--- |
| `log` | the logger |
| `level` | the record's level |
| `message` | its message |
| `fields` | structured fields, borrowed for the call |
| `field_count` | entries in fields |
| **returns** | what became of it |

### set_level

```mach
pub fun set_level(level: std.log.record.Level)
```

messages below this level are suppressed before timestamp sampling

| Parameter | |
| :--- | :--- |
| `level` | the lowest level the global log keeps |

### set_writer

```mach
pub fun set_writer(output: *std.io.writer.Writer)
```

the writer ctx is borrowed and must outlive every subsequent global log call
the pair changes under out_lock, so a concurrent log call sees the old pair or the new one

| Parameter | |
| :--- | :--- |
| `output` | the writer the global log publishes to |

### debug_report

```mach
pub fun debug_report(message: str) std.log.sink.WriteReport
```

write a message at DEBUG through the global writer and report the outcome

| Parameter | |
| :--- | :--- |
| `message` | the message to log |
| **returns** | the write report, suppressed below the global level, failed when the clock cannot be sampled or the record cannot be encoded, rejected with too_large past MAX_RECORD_BYTES, otherwise the outcome of one write to the global writer or standard error |

### info_report

```mach
pub fun info_report(message: str) std.log.sink.WriteReport
```

write a message at INFO through the global writer and report the outcome

| Parameter | |
| :--- | :--- |
| `message` | the message to log |
| **returns** | the write report, suppressed below the global level, failed when the clock cannot be sampled or the record cannot be encoded, rejected with too_large past MAX_RECORD_BYTES, otherwise the outcome of one write to the global writer or standard error |

### warn_report

```mach
pub fun warn_report(message: str) std.log.sink.WriteReport
```

write a message at WARN through the global writer and report the outcome

| Parameter | |
| :--- | :--- |
| `message` | the message to log |
| **returns** | the write report, suppressed below the global level, failed when the clock cannot be sampled or the record cannot be encoded, rejected with too_large past MAX_RECORD_BYTES, otherwise the outcome of one write to the global writer or standard error |

### error_report

```mach
pub fun error_report(message: str) std.log.sink.WriteReport
```

write a message at ERROR through the global writer and report the outcome

| Parameter | |
| :--- | :--- |
| `message` | the message to log |
| **returns** | the write report, suppressed below the global level, failed when the clock cannot be sampled or the record cannot be encoded, rejected with too_large past MAX_RECORD_BYTES, otherwise the outcome of one write to the global writer or standard error |

### debug

```mach
pub fun debug(message: str)
```

write a message at DEBUG through the global writer, discarding the report

| Parameter | |
| :--- | :--- |
| `message` | the message to log |

### info

```mach
pub fun info(message: str)
```

write a message at INFO through the global writer, discarding the report

| Parameter | |
| :--- | :--- |
| `message` | the message to log |

### warn

```mach
pub fun warn(message: str)
```

write a message at WARN through the global writer, discarding the report

| Parameter | |
| :--- | :--- |
| `message` | the message to log |

### error

```mach
pub fun error(message: str)
```

write a message at ERROR through the global writer, discarding the report

| Parameter | |
| :--- | :--- |
| `message` | the message to log |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `MAX_RECORD_BYTES` | `val` | [`std.log.record.MAX_RECORD_BYTES`](log/record.md#constants) | the longest line a logger writes with no memory given to it |
| `MIN_TRUNCATED_BYTES` | `val` | [`std.log.record.MIN_TRUNCATED_BYTES`](log/record.md#constants) | the least line limit encode takes to truncate, for each format |
| `MIN_TRUNCATED_JSON_BYTES` | `val` | [`std.log.record.MIN_TRUNCATED_JSON_BYTES`](log/record.md#constants) |  |
| `min_truncated` | `fun` | [`std.log.record.min_truncated`](log/record.md#min_truncated) | the least limit a record can be truncated to |
| `Level` | `def` | [`std.log.record.Level`](log/record.md#level) | severity, OFF above every level a record logs at |
| `DEBUG` | `val` | [`std.log.record.DEBUG`](log/record.md#constants) |  |
| `INFO` | `val` | [`std.log.record.INFO`](log/record.md#constants) |  |
| `WARN` | `val` | [`std.log.record.WARN`](log/record.md#constants) |  |
| `ERROR` | `val` | [`std.log.record.ERROR`](log/record.md#constants) |  |
| `OFF` | `val` | [`std.log.record.OFF`](log/record.md#constants) |  |
| `Precision` | `def` | [`std.log.record.Precision`](log/record.md#precision) | how finely a timestamp is written |
| `PRECISION_SECONDS` | `val` | [`std.log.record.PRECISION_SECONDS`](log/record.md#constants) |  |
| `PRECISION_MILLIS` | `val` | [`std.log.record.PRECISION_MILLIS`](log/record.md#constants) |  |
| `PRECISION_MICROS` | `val` | [`std.log.record.PRECISION_MICROS`](log/record.md#constants) |  |
| `PRECISION_NANOS` | `val` | [`std.log.record.PRECISION_NANOS`](log/record.md#constants) |  |
| `ClockOwnership` | `def` | [`std.log.record.ClockOwnership`](log/record.md#clockownership) | whether a clock holds a context |
| `CLOCK_CONTEXT_NONE` | `val` | [`std.log.record.CLOCK_CONTEXT_NONE`](log/record.md#constants) |  |
| `CLOCK_CONTEXT_BORROWED` | `val` | [`std.log.record.CLOCK_CONTEXT_BORROWED`](log/record.md#constants) |  |
| `NowFun` | `def` | [`std.log.record.NowFun`](log/record.md#nowfun) | a clock source samples the current time or reports why it could not |
| `ClockError` | `tag` | [`std.log.record.ClockError`](log/record.md#clockerror) | every way a sample can fail |
| `Sample` | `def` | [`std.log.record.Sample`](log/record.md#sample) | the outcome of one sample, normalized to the clock's precision |
| `Clock` | `rec` | [`std.log.record.Clock`](log/record.md#clock) | the clock context is borrowed and must outlive every logger using it |
| `FieldKind` | `def` | [`std.log.record.FieldKind`](log/record.md#fieldkind) | which member of a field's value is set |
| `FIELD_I64` | `val` | [`std.log.record.FIELD_I64`](log/record.md#constants) |  |
| `FIELD_U64` | `val` | [`std.log.record.FIELD_U64`](log/record.md#constants) |  |
| `FIELD_BOOL` | `val` | [`std.log.record.FIELD_BOOL`](log/record.md#constants) |  |
| `FIELD_BYTES` | `val` | [`std.log.record.FIELD_BYTES`](log/record.md#constants) |  |
| `FIELD_STRING` | `val` | [`std.log.record.FIELD_STRING`](log/record.md#constants) |  |
| `FIELD_ERROR` | `val` | [`std.log.record.FIELD_ERROR`](log/record.md#constants) |  |
| `Bytes` | `rec` | [`std.log.record.Bytes`](log/record.md#bytes) | a borrowed run of bytes |
| `Field` | `rec` | [`std.log.record.Field`](log/record.md#field) | keys and borrowed string or byte values must outlive record encoding |
| `Record` | `rec` | [`std.log.record.Record`](log/record.md#record) | the timestamp is owned by value while message and fields are borrowed |
| `Format` | `def` | [`std.log.record.Format`](log/record.md#format) | how a record is written, always on one line |
| `FORMAT_LOGFMT` | `val` | [`std.log.record.FORMAT_LOGFMT`](log/record.md#constants) | pairs of `key=value` |
| `FORMAT_JSON` | `val` | [`std.log.record.FORMAT_JSON`](log/record.md#constants) | one object, with the level in lowercase and bytes that are not UTF-8 replaced |
| `OversizePolicy` | `def` | [`std.log.record.OversizePolicy`](log/record.md#oversizepolicy) | what encode does with a record past its limit |
| `OVERSIZE_REJECT` | `val` | [`std.log.record.OVERSIZE_REJECT`](log/record.md#constants) |  |
| `OVERSIZE_TRUNCATE` | `val` | [`std.log.record.OVERSIZE_TRUNCATE`](log/record.md#constants) |  |
| `EncodeError` | `tag` | [`std.log.record.EncodeError`](log/record.md#encodeerror) | every way an encoding can fail; nothing is emitted on any of them |
| `EncodeStatus` | `tag` | [`std.log.record.EncodeStatus`](log/record.md#encodestatus) | the outcome of one encoding |
| `Encoded` | `rec` | [`std.log.record.Encoded`](log/record.md#encoded) | len is the bytes emitted; required is the full record's size whenever the record was valid enough to measure, zero otherwise |
| `system_clock` | `fun` | [`std.log.record.system_clock`](log/record.md#system_clock) | a clock reading the system time, with no context |
| `clock` | `fun` | [`std.log.record.clock`](log/record.md#clock-1) | a clock over a caller's source, borrowing its context |
| `clock_valid` | `fun` | [`std.log.record.clock_valid`](log/record.md#clock_valid) | tell whether a clock can be sampled |
| `clock_now` | `fun` | [`std.log.record.clock_now`](log/record.md#clock_now) | sample the clock; a failed clock is never zero time |
| `record_at` | `fun` | [`std.log.record.record_at`](log/record.md#record_at) | build a record stamped with a given time, truncated to the precision |
| `field_i64` | `fun` | [`std.log.record.field_i64`](log/record.md#field_i64) | a field carrying a signed integer |
| `field_u64` | `fun` | [`std.log.record.field_u64`](log/record.md#field_u64) | a field carrying an unsigned integer |
| `field_bool` | `fun` | [`std.log.record.field_bool`](log/record.md#field_bool) | a field carrying a boolean |
| `field_bytes` | `fun` | [`std.log.record.field_bytes`](log/record.md#field_bytes) | a field carrying raw bytes, rendered as hex |
| `field_string` | `fun` | [`std.log.record.field_string`](log/record.md#field_string) | a field carrying a terminated string, rendered quoted |
| `field_error` | `fun` | [`std.log.record.field_error`](log/record.md#field_error) | a field carrying an io error |
| `level_name` | `fun` | [`std.log.record.level_name`](log/record.md#level_name) | the name a level renders as in a logfmt record |
| `encode_record` | `fun` | [`std.log.record.encode`](log/record.md#encode) | encode one record as logfmt into caller-owned storage, as encode_as does |
| `encode_record_as` | `fun` | [`std.log.record.encode_as`](log/record.md#encode_as) | encode one record into caller-owned storage |
| `SinkError` | `tag` | [`std.log.sink.SinkError`](log/sink.md#sinkerror) | every way a sink, a logger or one publication can fail |
| `Created` | `def` | [`std.log.sink.Created`](log/sink.md#created) | a made sink, or why it could not be made |
| `Operation` | `def` | [`std.log.sink.Operation`](log/sink.md#operation) | a state operation's outcome |
| `Aborted` | `def` | [`std.log.sink.Aborted`](log/sink.md#aborted) | an abort's outcome: how many undelivered records are the caller's |
| `Taken` | `def` | [`std.log.sink.Taken`](log/sink.md#taken) | a record read back from an aborted queue: its length, or none when all are read |
| `WriteStatus` | `tag` | [`std.log.sink.WriteStatus`](log/sink.md#writestatus) | the outcome of one publication |
| `WriteReport` | `rec` | [`std.log.sink.WriteReport`](log/sink.md#writereport) | offered is the full logical size before truncation persisted is the byte count confirmed by the adapter |
| `Delivery` | `def` | [`std.log.sink.Delivery`](log/sink.md#delivery) | whether a publication is written by its caller or handed to a queue |
| `DELIVERY_DIRECT` | `val` | [`std.log.sink.DELIVERY_DIRECT`](log/sink.md#constants) |  |
| `DELIVERY_BOUNDED_QUEUED` | `val` | [`std.log.sink.DELIVERY_BOUNDED_QUEUED`](log/sink.md#constants) |  |
| `OverloadPolicy` | `def` | [`std.log.sink.OverloadPolicy`](log/sink.md#overloadpolicy) | what a full queue does with another record |
| `OVERLOAD_REJECT_NEW` | `val` | [`std.log.sink.OVERLOAD_REJECT_NEW`](log/sink.md#constants) |  |
| `OVERLOAD_DROP_NEW` | `val` | [`std.log.sink.OVERLOAD_DROP_NEW`](log/sink.md#constants) |  |
| `OVERLOAD_BLOCK` | `val` | [`std.log.sink.OVERLOAD_BLOCK`](log/sink.md#constants) |  |
| `AdapterKind` | `def` | [`std.log.sink.AdapterKind`](log/sink.md#adapterkind) | what a sink writes to |
| `ADAPTER_CONSOLE` | `val` | [`std.log.sink.ADAPTER_CONSOLE`](log/sink.md#constants) |  |
| `ADAPTER_PIPE` | `val` | [`std.log.sink.ADAPTER_PIPE`](log/sink.md#constants) |  |
| `ADAPTER_FILE` | `val` | [`std.log.sink.ADAPTER_FILE`](log/sink.md#constants) |  |
| `ADAPTER_CUSTOM` | `val` | [`std.log.sink.ADAPTER_CUSTOM`](log/sink.md#constants) |  |
| `Contract` | `rec` | [`std.log.sink.Contract`](log/sink.md#contract) | target_atomic_limit is zero when the target offers no cross-process limit every direct adapter still serializes callbacks within this process |
| `PublishFun` | `def` | [`std.log.sink.PublishFun`](log/sink.md#publishfun) | a custom sink's publish callback: its context and the encoded record |
| `Sink` | `rec` | [`std.log.sink.Sink`](log/sink.md#sink) | sink ctx is borrowed and must outlive every publish publish callbacks must consume or copy the borrowed bytes before returning |
| `Direct` | `rec` | [`std.log.sink.Direct`](log/sink.md#direct) | direct sinks must remain at a stable address and must not be copied in use reinitialization requires every current publication to stop first existing sinks retarget to the new adapter but retain their copied contract and must be discarded direct owns no resources and requires no destruction |
| `QUEUED_OVERHEAD` | `val` | [`std.log.sink.QUEUED_OVERHEAD`](log/sink.md#constants) | bytes a record takes in a queued sink's storage beside its own |
| `QueuedRecord` | `rec` | [`std.log.sink.QueuedRecord`](log/sink.md#queuedrecord) | the storage queued and queued_with_config take for one record, as long as the longest they accept, and one record queued_close_abort hands back |
| `QueueStats` | `rec` | [`std.log.sink.QueueStats`](log/sink.md#queuestats) | a snapshot of a queued sink's counters |
| `Queued` | `rec` | [`std.log.sink.Queued`](log/sink.md#queued) | queued and its caller-owned storage remain stable through join |
| `report` | `fun` | [`std.log.sink.report`](log/sink.md#report) | assemble a write report |
| `persisted` | `fun` | [`std.log.sink.persisted`](log/sink.md#persisted) | a report for a publication the adapter fully confirmed |
| `partial` | `fun` | [`std.log.sink.partial`](log/sink.md#partial) | a report for a publication the adapter confirmed only in part |
| `failed` | `fun` | [`std.log.sink.failed`](log/sink.md#failed) | a report for a publication that failed |
| `rejected` | `fun` | [`std.log.sink.rejected`](log/sink.md#rejected) | a report for a publication nothing accepted, leaving the record with the caller |
| `dropped` | `fun` | [`std.log.sink.dropped`](log/sink.md#dropped) | a report for a record a queue discarded under OVERLOAD_DROP_NEW |
| `enqueued` | `fun` | [`std.log.sink.enqueued`](log/sink.md#enqueued) | a report for a record a queue accepted for later publication |
| `suppressed` | `fun` | [`std.log.sink.suppressed`](log/sink.md#suppressed) | a report for a record below the level that was never encoded |
| `cause` | `fun` | [`std.log.sink.cause`](log/sink.md#cause) | the cause carried by a report, or none for the cases that have no failure |
| `report_write` | `fun` | [`std.log.sink.report_write`](log/sink.md#report_write) | fold a writer outcome into a report: the persisted prefix is kept and the writer's failure is the cause |
| `contract_valid` | `fun` | [`std.log.sink.contract_valid`](log/sink.md#contract_valid) | tell whether a delivery contract is consistent |
| `queued_contract` | `fun` | [`std.log.sink.queued_contract`](log/sink.md#queued_contract) | describe the delivery contract of a queue that holds a number of records |
| `sink_make` | `fun` | [`std.log.sink.make`](log/sink.md#make) | construct a sink from an implementation and a validated contract |
| `sink_publish` | `fun` | [`std.log.sink.publish`](log/sink.md#publish) | publish one encoded record through a sink and check the adapter kept its contract |
| `direct_custom` | `fun` | [`std.log.sink.custom`](log/sink.md#custom) | ctx is borrowed and must outlive direct and every sink created from it the custom callback is serialized by direct before each invocation |
| `direct_writer` | `fun` | [`std.log.sink.from_writer`](log/sink.md#from_writer) | the writer value is copied while its ctx remains borrowed for every sink created from direct io writers report a failed call or a partial successful call |
| `direct_console` | `fun` | [`std.log.sink.console`](log/sink.md#console) | consoles guarantee one in-process callback but no cross-process byte limit |
| `direct_file` | `fun` | [`std.log.sink.file`](log/sink.md#file) | the caller owns the file handle and closes it only after sink use stops regular files guarantee one in-process callback but no cross-process limit |
| `direct_pipe` | `fun` | [`std.log.sink.pipe`](log/sink.md#pipe) | linux pipe writes through 4096 bytes are cross-process atomic darwin exposes the posix minimum of 512 bytes through this contract windows anonymous byte pipes publish once but expose no portable byte limit the caller owns the pipe handle and closes it only after sink use stops |
| `pipe_target_atomic_limit` | `fun` | [`std.log.sink.pipe_target_atomic_limit`](log/sink.md#pipe_target_atomic_limit) | the byte count a pipe write is atomic across processes on the build target |
| `queued_sink_bytes` | `fun` | [`std.log.sink.queued_bytes`](log/sink.md#queued_bytes) | initialize a queued sink in place, over bytes: it holds as many records as fit |
| `queued_sink` | `fun` | [`std.log.sink.queued`](log/sink.md#queued-1) | queued_with_config with the default worker thread configuration *(deprecated: use queued_bytes, which stores each record at its own length)* |
| `queued_sink_with_config` | `fun` | [`std.log.sink.queued_with_config`](log/sink.md#queued_with_config) | initialize a queued sink in place, over slots: it holds a number of records, and takes a slot of MAX_RECORD_BYTES for each however short they are *(deprecated: use queued_bytes, which stores each record at its own length)* |
| `queued_close_drain` | `fun` | [`std.log.sink.queued_close_drain`](log/sink.md#queued_close_drain) | stop accepting records |
| `queued_abort` | `fun` | [`std.log.sink.queued_abort`](log/sink.md#queued_abort) | stop accepting and publishing records |
| `queued_take` | `fun` | [`std.log.sink.queued_take`](log/sink.md#queued_take) | read the oldest record an abort left, and remove it |
| `queued_close_abort` | `fun` | [`std.log.sink.queued_close_abort`](log/sink.md#queued_close_abort) | abort transfers every record still queued to caller storage in fifo order *(deprecated: use queued_abort, and queued_take for each record)* |
| `queued_join` | `fun` | [`std.log.sink.queued_join`](log/sink.md#queued_join) | wait for the worker after close |
| `queued_stats` | `fun` | [`std.log.sink.queued_stats`](log/sink.md#queued_stats) | snapshot a queued sink's counters |
| `queued_thread_error` | `fun` | [`std.log.sink.queued_thread_error`](log/sink.md#queued_thread_error) | the native code of the worker's join failure, 0 when the join succeeded or has not run, ERROR_INVALID for a sink that was never made |
| `queued_dnit` | `fun` | [`std.log.sink.queued_dnit`](log/sink.md#queued_dnit) | release the queue after a completed join |

