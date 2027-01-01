import AppKit

struct NowItem: Decodable, Equatable {
    var title = "", app = "", artist = "", album = ""
    var duration = 0.0, elapsed = 0.0, rate = 0.0, at = 0.0
    var playing = false
    var can: [Int] = []
}

final class NowFeed {
    static let shared = NowFeed()
    enum Order: Int { case toggle = 2, next = 4, previous = 5, seek = 24 }
    struct Cover: Decodable { var cover: String; var of: String }

    private(set) var isAlive = false
    private var process: Process?
    private var mouth: FileHandle?
    private var held = Data()
    private var failures = 0
    private static let loader = """
    use DynaLoader;
    my $lib = DynaLoader::dl_load_file($ARGV[0], 0) or exit 4;
    my $entry = DynaLoader::dl_find_symbol($lib, "moshi_now") or exit 5;
    DynaLoader::dl_install_xsub("main::start", $entry);
    start();
    """

    func start() {
        guard process == nil, failures < 4, let lib = Bundle.main.url(forResource: "now", withExtension: "dylib") else { return }
        let p = Process(), out = Pipe(), into = Pipe()
        _ = fcntl(into.fileHandleForWriting.fileDescriptor, F_SETNOSIGPIPE, 1)
        p.executableURL = URL(fileURLWithPath: "/usr/bin/perl"); p.arguments = ["-e", Self.loader, lib.path]
        p.environment = [:]; p.standardOutput = out; p.standardInput = into; p.standardError = FileHandle.nullDevice
        out.fileHandleForReading.readabilityHandler = { [weak self] h in
            let d = h.availableData
            if d.isEmpty { h.readabilityHandler = nil; return }
            DispatchQueue.main.async { self?.take(d) }
        }
        p.terminationHandler = { [weak self] _ in DispatchQueue.main.async { self?.ended() } }
        held = Data()
        guard (try? p.run()) != nil else { failures = 4; return }
        process = p; mouth = into.fileHandleForWriting
    }
    private func ended() {
        process = nil; mouth = nil; failures += 1
        if isAlive { isAlive = false; Music.shared.lost() }
    }
    func stop() { failures = 0; try? mouth?.close(); mouth = nil }

    func order(_ o: Order, _ value: Double = 0) {
        let line = o == .seek ? "seek \(value)\n" : "do \(o.rawValue)\n"
        try? mouth?.write(contentsOf: Data(line.utf8))
    }

    private func take(_ d: Data) {
        held.append(d)
        while let cut = held.firstIndex(of: 10) {
            let line = Data(held[held.startIndex..<cut]); held = Data(held[held.index(after: cut)...])
            if let c = try? JSONDecoder().decode(Cover.self, from: line) {
                if let bytes = Data(base64Encoded: c.cover), let image = NSImage(data: bytes) { Music.shared.cover(image, of: c.of) }
                continue
            }
            isAlive = true; failures = 0
            Music.shared.take(line == Data("{}".utf8) ? nil : try? JSONDecoder().decode(NowItem.self, from: line))
        }
    }
}
