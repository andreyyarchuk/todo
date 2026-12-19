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
        let startMinute = Int(startTime.timeIntervalSince1970 / 60)
        let endMinute = Int(endTime.timeIntervalSince1970 / 60)
        let totalMinutes = max(0, endMinute - startMinute)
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
