import Logging
import NIOConcurrencyHelpers

struct MyLogHandler: LogHandler {
    var metadata: Logger.Metadata = [:]
    var logLevel: Logger.Level = .trace
    let storage: LoggerStorage

    func log(
        level: Logger.Level,
        message: Logger.Message,
        metadata: Logger.Metadata?,
        source: String,
        file: String,
        function: String,
        line: UInt
    ) {
        self.storage.append(
            level: level, message: message, metadata: self.metadata.merging(metadata ?? [:]) { $1 })
    }

    subscript(metadataKey key: String) -> Logger.Metadata.Value? {
        get {
            self.metadata[key]
        }
        set {
            self.metadata[key] = newValue
        }
    }
}

final class LoggerStorage: Sendable {
    struct Message {
        var level: Logger.Level
        var message: String
        var metadata: [String: String]
    }

    private let _logs = NIOLockedValueBox<[Message]>([])

    var logs: [Message] {
        get { self._logs.withLockedValue { $0 } }
        set { self._logs.withLockedValue { $0 = newValue } }
    }

    func append(level: Logger.Level, message: Logger.Message, metadata: Logger.Metadata?) {
        self._logs.withLockedValue {
            $0.append(
                Message(
                    level: level,
                    message: message.description,
                    metadata: metadata?.mapValues { $0.description } ?? [:]
                )
            )
        }
    }
}
