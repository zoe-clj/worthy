import Foundation
import UserNotifications

/// 零成本本地美妆临期提醒调度器
enum NotificationManager {
    static func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            return false
        }
    }
    
    static func scheduleExpiryReminders(for item: Item) {
        cancelReminders(for: item.id)
        
        guard item.space == .beauty,
              item.status == .active,
              let expiryDate = item.effectiveExpiryDate else {
            return
        }
        
        let leadDaysList = [30, 7]
        for leadDays in leadDaysList {
            guard let triggerDate = Calendar.current.date(byAdding: .day, value: -leadDays, to: expiryDate),
                  triggerDate > Date() else {
                continue
            }
            
            var comps = Calendar.current.dateComponents([.year, .month, .day], from: triggerDate)
            comps.hour = 10
            comps.minute = 0
            
            let content = UNMutableNotificationContent()
            content.title = "本物 · 临期提醒"
            content.body = "「\(item.displayTitle)」距离过期还有 \(leadDays) 天，记得趁新鲜用完哦。"
            content.sound = .default
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            let identifier = reminderID(for: item.id, leadDays: leadDays)
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request)
        }
    }
    
    static func cancelReminders(for itemID: UUID) {
        let ids = [30, 7].map { reminderID(for: itemID, leadDays: $0) }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }
    
    private static func reminderID(for itemID: UUID, leadDays: Int) -> String {
        "worthy.expiry.\(itemID.uuidString).\(leadDays)d"
    }
}
