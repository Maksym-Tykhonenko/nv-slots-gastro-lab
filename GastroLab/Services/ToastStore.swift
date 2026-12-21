import Foundation
import Observation

@Observable
@MainActor
final class ToastStore {
  private(set) var message: String?
  private var clearTask: Task<Void, Never>?

  func show(_ text: String, duration: Duration = .seconds(1.6)) {
    clearTask?.cancel()
    message = text
    clearTask = Task {
      try? await Task.sleep(for: duration)
      guard !Task.isCancelled else { return }
      message = nil
    }
  }

  func dismiss() {
    clearTask?.cancel()
    message = nil
  }
}
