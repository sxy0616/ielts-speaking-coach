import Foundation

struct Question: Identifiable, Codable, Hashable {
    let id: String
    let part: Int
    let topic: String
    let text: String
    let sampleAnswer: String

    var partTitle: String {
        "Part \(part)"
    }
}
