import Foundation
import Combine

@MainActor
final class PendingChangesStore: ObservableObject {
    @Published private(set) var pendingIDs: Set<UUID> = []
    private let key = "pending_sync_ids"

    init() { load() }

    var pendingCount: Int { pendingIDs.count }

    func enqueue(_ id: UUID) {
        pendingIDs.insert(id)
        persist()
    }

    func dequeue(_ id: UUID) {
        pendingIDs.remove(id)
        persist()
    }

    func dequeueAll(_ ids: [UUID]) {
        ids.forEach { pendingIDs.remove($0) }
        persist()
    }

    private func persist() {
        let strings = pendingIDs.map(\.uuidString)
        UserDefaults.standard.set(strings, forKey: key)
    }

    private func load() {
        let strings = UserDefaults.standard.stringArray(forKey: key) ?? []
        pendingIDs = Set(strings.compactMap { UUID(uuidString: $0) })
    }
}
