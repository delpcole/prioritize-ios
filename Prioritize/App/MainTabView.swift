import SwiftUI

struct MainTabView: View {
    var body: some View {
        // Built with the classic TabView/.tabItem API (rather than iOS 18's `Tab` builder)
        // so the app stays compatible with the iOS 17 deployment target set in project.yml.
        TabView {
            AgendaView()
                .tabItem { Label("Agenda", systemImage: "list.bullet.clipboard") }

            CalendarMonthView()
                .tabItem { Label("Calendar", systemImage: "calendar") }

            TaskListView()
                .tabItem { Label("Tasks", systemImage: "checkmark.circle") }

            ExpensesHomeView()
                .tabItem { Label("Bills", systemImage: "dollarsign.circle") }

            MoreView()
                .tabItem { Label("More", systemImage: "ellipsis.circle") }
        }
    }
}
