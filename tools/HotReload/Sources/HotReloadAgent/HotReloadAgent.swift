// Hot reload shim around InjectionLite.
//
// InjectionLite only prints prose to stdout. This shim turns its events into
// one JSON line per event in a host-readable log file ($HOTRELOAD_LOG), so an
// agent can tell whether a save reloaded, failed to compile, or was ignored.
// It also posts `HotReloadStatus` notifications that the app's debug-only
// status pill listens for (by name, so the app never links this code).
//
// Events: launched, watching, compiling, compiled, reloaded, failed, skipped.

import Foundation
import InjectionLite

@_cdecl("hotreload_agent_start")
public func hotreloadAgentStart() {
    HotReloadAgent.shared.start()
}

final class HotReloadAgent: @unchecked Sendable {
    static let shared = HotReloadAgent()

    static let statusNotification = Notification.Name("HotReloadStatus")
    static let injectionNotification = Notification.Name("INJECTION_BUNDLE_NOTIFICATION")
    /// FIONREAD (_IOR('f', 127, int)); the C macro isn't imported into Swift.
    static let fionread: UInt = 0x4004_667F

    private let lock = NSLock()
    private let writeQueue = DispatchQueue(label: "HotReloadAgent.write")
    private var logHandle: FileHandle?

    // State for the reload in progress. Guarded by `lock`.
    private var currentFile: String?
    private var compileStart: TimeInterval = 0
    private var compileMs: Double?
    private var errorLines: [String] = []
    private var readerBusy = false
    private var readerFD: Int32 = -1

    func start() {
        let env = ProcessInfo.processInfo.environment
        guard let logPath = env["HOTRELOAD_LOG"], !logPath.isEmpty else { return }

        FileManager.default.createFile(atPath: logPath, contents: nil)
        logHandle = FileHandle(forWritingAtPath: logPath)
        logHandle?.seekToEndOfFile()

        teeStandardOutput()

        Recompiler.onCompilationEvent = { [weak self] file, status, detail in
            self?.compilationEvent(file: file, status: status, detail: detail)
        }

        NotificationCenter.default.addObserver(
            forName: Self.injectionNotification, object: nil, queue: nil
        ) { [weak self] _ in
            self?.reloaded()
        }

        emit(["event": "launched", "pid": Int(getpid()), "root": env["INJECTION_PROJECT_ROOT"] ?? ""])
    }

    // MARK: - InjectionLite hooks

    private func compilationEvent(file: String, status: String, detail: String?) {
        switch status {
        case "compiling":
            lock.withLock {
                currentFile = file
                compileStart = Date.timeIntervalSinceReferenceDate
                compileMs = nil
                errorLines = []
            }
            emit(["event": "compiling", "file": file])
        case "compiled":
            let ms = Double(detail?.replacingOccurrences(of: "ms", with: "") ?? "")
            lock.withLock { compileMs = ms }
            emit(["event": "compiled", "file": file, "compile_ms": ms ?? NSNull()])
        case "failed":
            // InjectionLite prints the compiler errors just before this
            // callback. Wait (briefly) until the tee thread has parsed them,
            // so the failed event carries file:line errors from this compile.
            drainStandardOutput()
            failed(file: file, reason: detail ?? "compilation error")
        default:
            break
        }
    }

    private func reloaded() {
        let (file, start, compileMs) = lock.withLock { (currentFile, compileStart, self.compileMs) }
        guard let file else { return }
        let totalMs = (Date.timeIntervalSinceReferenceDate - start) * 1000
        emit([
            "event": "reloaded", "file": file,
            "ms": Int(totalMs.rounded()), "compile_ms": compileMs ?? NSNull(),
        ])
        postStatus(["ok": true, "file": file, "ms": Int(totalMs.rounded())])
        lock.withLock { currentFile = nil }
    }

    private func failed(file: String, reason: String) {
        let errors = lock.withLock { () -> [String] in
            defer { currentFile = nil }
            return errorLines
        }
        emit(["event": "failed", "file": file, "reason": reason, "errors": errors])
        postStatus(["ok": false, "file": file, "error": errors.first ?? reason])
    }

    // MARK: - stdout parsing

    /// Lines printed by InjectionLite that the shim turns into events.
    private func handle(line: String) {
        if line.contains("Watching for source changes under") {
            emit(["event": "watching", "message": line])
        } else if line.contains(": error: ") {
            lock.withLock { errorLines.append(Self.trimmed(line)) }
        } else if line.contains("Could not locate command for") {
            // The file isn't in the last build log (new file, or the app was
            // built without scripts/hotreload). Report it so waiters don't hang.
            let file = line.components(separatedBy: "Could not locate command for ").last?
                .components(separatedBy: ". ").first.map { URL(fileURLWithPath: $0).lastPathComponent }
            emit(["event": "skipped", "file": file ?? "", "reason": "no compile command in build log; rebuild"])
        } else if line.contains("❌ Linking failed") {
            let file = lock.withLock { currentFile } ?? ""
            failed(file: file, reason: "linking failed")
        }
    }

    private static func trimmed(_ line: String) -> String {
        line.trimmingCharacters(in: .whitespaces)
    }

    /// Route stdout through a pipe so InjectionLite's prose can be parsed,
    /// while still passing every byte through to the original stdout.
    /// Block until everything written to stdout so far has been parsed.
    private func drainStandardOutput() {
        fflush(stdout)
        guard readerFD >= 0 else { return }
        let deadline = Date().addingTimeInterval(0.3)
        while Date() < deadline {
            var pending: Int32 = 0
            let busy = lock.withLock { readerBusy }
            if ioctl(readerFD, Self.fionread, &pending) == 0, pending == 0, !busy {
                // The reader may have just taken the last bytes; let it finish.
                usleep(5_000)
                if !lock.withLock({ readerBusy }) { return }
            }
            usleep(2_000)
        }
    }

    private func teeStandardOutput() {
        let original = dup(STDOUT_FILENO)
        var fds: [Int32] = [0, 0]
        guard original >= 0, pipe(&fds) == 0 else { return }
        dup2(fds[1], STDOUT_FILENO)
        close(fds[1])
        setvbuf(stdout, nil, _IOLBF, 0)

        let reader = fds[0]
        readerFD = reader
        let thread = Thread { [weak self] in
            var pending = Data()
            var buffer = [UInt8](repeating: 0, count: 4096)
            while true {
                let count = read(reader, &buffer, buffer.count)
                if count <= 0 { break }
                self?.lock.withLock { self?.readerBusy = true }
                defer { self?.lock.withLock { self?.readerBusy = false } }
                _ = buffer.withUnsafeBytes { write(original, $0.baseAddress, count) }
                pending.append(contentsOf: buffer[0..<count])
                while let newline = pending.firstIndex(of: UInt8(ascii: "\n")) {
                    let lineData = pending[pending.startIndex..<newline]
                    pending.removeSubrange(pending.startIndex...newline)
                    if let line = String(data: lineData, encoding: .utf8) {
                        self?.handle(line: line)
                    }
                }
            }
        }
        thread.name = "HotReloadAgent.stdout"
        thread.start()
    }

    // MARK: - Output

    private func emit(_ fields: [String: Any]) {
        var record = fields
        record["ts"] = Date().timeIntervalSince1970
        guard let data = try? JSONSerialization.data(withJSONObject: record, options: [.sortedKeys]) else { return }
        writeQueue.async { [logHandle] in
            logHandle?.write(data + Data("\n".utf8))
        }
    }

    private func postStatus(_ info: [String: Any]) {
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: Self.statusNotification, object: nil, userInfo: info)
        }
    }
}
