import AsyncHTTPClient
import Logging

let request = HTTPClientRequest(url: "https://tools-httpstatus.pickup-services.com/200")
let loggerStorage = LoggerStorage()
var logger = Logger(label: "test", factory: { _ in MyLogHandler(storage: loggerStorage) })
logger.logLevel = .trace
let response = try await HTTPClient.shared.execute(request, timeout: .seconds(30), )

let request404 = HTTPClientRequest(url: "https://tools-httpstatus.pickup-services.com/404")
let response404 = try await HTTPClient.shared.execute(request404, timeout: .seconds(30))

let request500 = HTTPClientRequest(url: "https://tools-httpstatus.pickup-services.com/500")
let response500 = try await HTTPClient.shared.execute(request500, timeout: .seconds(30))

print(loggerStorage.logs.isEmpty)
