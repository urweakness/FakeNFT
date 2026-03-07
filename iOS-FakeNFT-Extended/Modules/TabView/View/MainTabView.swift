import SwiftUI

struct MainTabView<Content: View>: View {
	let content: (Tab) -> Content
	@Binding var tab: Tab
	
    var body: some View {
		TabView(selection: $tab) {
			ForEach(Tab.allCases) { tab in
				SwiftUI.Tab(
					value: tab,
					content: { content(tab) },
					label: tab.label
				)
			}
        }
    }
}

#if DEBUG
#Preview {
	MainTabView(content: { $0.label() }, tab: .constant(.catalog))
}
#endif
