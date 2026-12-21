import Foundation
import Observation

@Observable
@MainActor
final class DiscoveryStore {
  private(set) var completedIds: Set<String> = []

  var completedCount: Int { completedIds.count }
  var totalCount: Int { DiscoveryData.all.count }
  var progress: Double {
    guard totalCount > 0 else { return 0 }
    return Double(completedCount) / Double(totalCount)
  }

  var progressLabel: String {
    "\(completedCount) of \(totalCount) completed"
  }

  init() {
    completedIds = Set(AppStorageService.loadDiscoveryCompleted())
  }

  func isCompleted(_ id: String) -> Bool {
    completedIds.contains(id)
  }

  func toggle(_ id: String) {
    if completedIds.contains(id) {
      completedIds.remove(id)
    } else {
      completedIds.insert(id)
    }
    persist()
  }

  private func persist() {
    AppStorageService.saveDiscoveryCompleted(Array(completedIds).sorted())
  }
}
