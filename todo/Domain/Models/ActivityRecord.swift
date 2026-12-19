import Foundation

struct ActivityRecord: Identifiable, Codable, Equatable {
    let id = UUID()
    let number: Int
    let title: String
    let comment: String
    let startTime: Date
    let endTime: Date

    var duration: String {
        Self.formatDuration(from: startTime, to: endTime)
    }

    static func formatDuration(from startTime: Date, to endTime: Date) -> String {
        let seconds = max(0, Int(endTime.timeIntervalSince(startTime)))
        let totalMinutes = seconds == 0 ? 0 : max(1, seconds / 60)
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60

        if hours > 0 {
            return "\(hours) hr \(minutes) min"
        } else if minutes > 0 {
            return "\(minutes) min"
        } else {
            return "0 min"
        }
    }
}
