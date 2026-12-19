import Foundation

struct ActivityRecord: Identifiable, Codable {
    let id = UUID()
    let number: Int
    let title: String
    let comment: String
    let startTime: Date
    let endTime: Date

    var duration: String {
        let seconds = Int(endTime.timeIntervalSince(startTime))
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60

        if hours > 0 {
            return "\(hours) hr \(minutes) min"
        } else {
            return "\(minutes) min"
        }
    }
}
