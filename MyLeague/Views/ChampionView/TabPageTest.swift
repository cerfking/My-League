import SwiftUI



struct CustomTabBar: View {
    @Binding var selectedTab: Int

    var body: some View {
        HStack {
            Spacer()
            TabBarItem(index: 0, selectedTab: $selectedTab, title: "ChampionInfo-String")
            Spacer()
            TabBarItem(index: 1, selectedTab: $selectedTab, title: "ChampionAchievement-String")
            Spacer()
           
        }
        .padding()
       
    }
}

struct TabBarItem: View {
    let index: Int
    @Binding var selectedTab: Int
    let title: String

    var body: some View {
        VStack {
            Text(String(format: NSLocalizedString(title, comment: "")))
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(selectedTab == index ? Color(uiColor: .label) : Color(uiColor: .tertiaryLabel))
                .padding(.vertical, 10)
                .onTapGesture {
                    selectedTab = index
                }
        
        }
    }
}




