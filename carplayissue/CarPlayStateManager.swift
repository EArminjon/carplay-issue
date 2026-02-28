import Foundation
import Combine

class CarPlayStateManager: ObservableObject {
    static let shared = CarPlayStateManager()

    @Published var elementCount: Int = 8
    @Published var lastElementUpdated: Date? = nil
    @Published var firstElementUpdated: Date? = nil

    private init() {}

    func addElement() {
        elementCount += 1
    }

    func removeElement() {
        guard elementCount > 1 else { return }
        elementCount -= 1
    }

    func triggerLastElementUpdate() {
        lastElementUpdated = Date()
    }

    func triggerFirstElementUpdate() {
        firstElementUpdated = Date()
    }
}

