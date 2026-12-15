import Foundation
import Darwin

/// A one-way, local display surface. No server, agent grant or transcript export.
@MainActor final class BrainzQuestionHints {
    struct Card: Codable {
        let id: UUID
        let title: String
        let excerpt: String
    }
    struct Packet: Codable {
        let brain: String
        let session: UUID
        let cards: [Card]
    }

    private let brain: () -> URL?
    private let deliver: (Packet) -> Void
    private var owner: URL?
    private var session = UUID()
    private var cards: [(source: String, card: Card)] = []
    private var heartbeat: Task<Void, Never>?

    convenience init() {
        self.init(brain: {
            let settings = SettingsStore.shared
            guard settings.meetingContextStream, settings.brainzQuestionCards else { return nil }
            return BrainWorkspace.discover(pickedPath: settings.brainFolderPath)?.resolvingSymlinksInPath()
        }, deliver: Self.send)
    }

    init(brain: @escaping () -> URL?, deliver: @escaping (Packet) -> Void) {
        self.brain = brain
        self.deliver = deliver
    }

    var enabled: Bool { brain() != nil }

    func show(_ match: MeetingContextCard) {
        guard let folder = brain(), !match.item.excluded, !match.excerpt.isEmpty else { return }
        if owner != folder { clear() }
        if match.item.kind == "brainNote" {
            let file = URL(fileURLWithPath: match.item.sourcePath).resolvingSymlinksInPath()
            guard file.path.hasPrefix(folder.path + "/") else { return }
        } else if match.item.kind == "meeting" {
            guard !match.item.summary.isEmpty else { return }
        } else if match.item.kind != "note" { return }
        guard !cards.contains(where: { $0.source == match.id }) else { return }
        owner = folder
        cards.insert((match.id, Card(id: UUID(), title: String(match.item.title.prefix(80)),
                                     excerpt: String(match.excerpt.prefix(160)))), at: 0)
        cards = Array(cards.prefix(3))
        publish()
        if heartbeat == nil {
            heartbeat = Task { [weak self] in
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(5))
                    guard let self, !Task.isCancelled else { return }
                    guard self.brain() == self.owner else { self.clear(); return }
                    self.publish()
                }
            }
        }
    }

    func dismiss(_ source: String) {
        cards.removeAll { $0.source == source }
        if cards.isEmpty { clear() } else { publish() }
    }

    func clear() {
        heartbeat?.cancel()
        heartbeat = nil
        cards.removeAll()
        publish()
        owner = nil
        session = UUID()
    }

    private func publish() {
        guard let owner else { return }
        // Foundation can shorten /private/tmp to /tmp. Match Rust's canonical path bytes.
        guard let path = realpath(owner.path, nil) else { return }
        defer { free(path) }
        deliver(Packet(brain: BrainNote.id(forPath: String(cString: path)), session: session, cards: cards.map(\.card)))
    }

    /// Datagram delivery is best effort when Brainz is closed. Never spool to disk.
    private static func send(_ packet: Packet) {
        let path = FileManager.default.temporaryDirectory.appendingPathComponent("brainz-call-v1.sock").path
        var info = stat()
        guard lstat(path, &info) == 0, info.st_uid == getuid(),
              info.st_mode & S_IFMT == S_IFSOCK, info.st_mode & 0o077 == 0,
              let data = try? JSONEncoder().encode(packet), data.count <= 4096 else { return }
        let socketFD = socket(AF_UNIX, SOCK_DGRAM, 0)
        guard socketFD >= 0 else { return }
        defer { close(socketFD) }
        var address = sockaddr_un()
        address.sun_family = sa_family_t(AF_UNIX)
        address.sun_len = UInt8(MemoryLayout<sockaddr_un>.size)
        let bytes = path.utf8CString
        guard bytes.count <= MemoryLayout.size(ofValue: address.sun_path) else { return }
        withUnsafeMutableBytes(of: &address.sun_path) { buffer in
            bytes.withUnsafeBytes { buffer.copyBytes(from: $0) }
        }
        data.withUnsafeBytes { buffer in
            withUnsafePointer(to: &address) { pointer in
                pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                    _ = sendto(socketFD, buffer.baseAddress, buffer.count, MSG_DONTWAIT, $0, socklen_t(MemoryLayout<sockaddr_un>.size))
                }
            }
        }
    }
}
