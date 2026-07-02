import SwiftUI

struct MoreView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink {
                    GlobalSearchView()
                } label: {
                    Label("Search", systemImage: "magnifyingglass")
                }

                NavigationLink {
                    ImportantDatesListView()
                } label: {
                    Label("Important Dates", systemImage: "gift")
                }

                NavigationLink {
                    CategoryManagementView()
                } label: {
                    Label("Categories", systemImage: "tag")
                }

                NavigationLink {
                    SettingsView()
                } label: {
                    Label("Settings", systemImage: "gearshape")
                }
            }
            .navigationTitle("More")
        }
    }
}

#Preview {
    MoreView()
}
