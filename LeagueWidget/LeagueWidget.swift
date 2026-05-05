//
//  LeagueWidget.swift
//  LeagueWidget
//
//  Created by Sebastian on 5/19/24.
//

import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    private let placeholderImageURLString = "https://t3.ftcdn.net/jpg/02/48/42/64/360_F_248426448_NVKLywWqArG2ADUxDq6QprtIzsF82dMF.jpg"

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> Void) {
        let topChampionImageURLString = AppGroupStorage.shared.topChampionImageURL.isEmpty
            ? placeholderImageURLString
            : AppGroupStorage.shared.topChampionImageURL

        let imageURL = URL(string: topChampionImageURLString)!
              
//        let profileImageURL = URL(string: "https://ddragon.leagueoflegends.com/cdn/14.10.1/img/profileicon/1.png")!
        
        let summonerProfileIconURLString = AppGroupStorage.shared.summonerProfileIconURL.isEmpty
            ? placeholderImageURLString
            : AppGroupStorage.shared.summonerProfileIconURL

        let summonerProfileIconURL = URL(string: summonerProfileIconURLString)!
             // let profileImageData = try? Data(contentsOf: profileImageURL)
              
            
            //  completion(entry)
        Task {
            let imageData = await fetchImageData(from: imageURL)
            let profileImageData = await fetchImageData(from: summonerProfileIconURL)
            let entry = SimpleEntry(date: Date(), imageData: imageData, profileImageData: profileImageData, summonerLevel: AppGroupStorage.shared.summonerLevel, gameName: AppGroupStorage.shared.gameName)
            completion(entry)
        }
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> Void) {
        Task {
                    var entries: [SimpleEntry] = []
                    let topChampionImageURLString = AppGroupStorage.shared.topChampionImageURL.isEmpty
                        ? placeholderImageURLString
                        : AppGroupStorage.shared.topChampionImageURL
                    let imageURL = URL(string: topChampionImageURLString)!
                    let imageData = await fetchImageData(from: imageURL)
                    
                    let summonerProfileIconURLString = AppGroupStorage.shared.summonerProfileIconURL.isEmpty
                        ? placeholderImageURLString
                        : AppGroupStorage.shared.summonerProfileIconURL
                    let summonerProfileIconURL = URL(string: summonerProfileIconURLString)!
                    let summonerProfileIconData = await fetchImageData(from: summonerProfileIconURL)
                    
                    let currentDate = Date()
//                    for minuteOffset in 0 ..< 5 {
//                        let entryDate = Calendar.current.date(byAdding: .minute, value: minuteOffset, to: currentDate)!
//                        let entry = SimpleEntry(date: entryDate, imageData: imageData, profileImageData: summonerProfileIconData)
//                        entries.append(entry)
//                    }
            let entry = SimpleEntry(date: currentDate, imageData: imageData, profileImageData: summonerProfileIconData, summonerLevel: AppGroupStorage.shared.summonerLevel, gameName: AppGroupStorage.shared.gameName)
                    entries.append(entry)

                    let timeline = Timeline(entries: entries, policy: .never)
                    completion(timeline)
                }
    }
    
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), imageData: nil, profileImageData: nil, summonerLevel: "", gameName: "")
    }
    
    private func fetchImageData(from url: URL) async -> Data? {
           do {
               let (data, _) = try await URLSession.shared.data(from: url)
               return data
           } catch {
               print("Error fetching image data: \(error)")
               return nil
           }
       }
    
  

    
}
    
  


struct SimpleEntry: TimelineEntry {
    let date: Date
    //  let configuration: ConfigurationAppIntent
    let imageData: Data?
    //  let summoner: SummonerDTO?
    let profileImageData: Data?
    let summonerLevel: String
    let gameName: String
}

struct LeagueWidgetEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        ZStack(alignment: .leading) {
            if let imageData = entry.imageData, let uiImage = UIImage(data: imageData) {
                          Image(uiImage: uiImage)
                              .resizable()
                              .aspectRatio(contentMode: .fill)
                             
                            
                            
                              .mask(LinearGradient(gradient: Gradient(stops: [
                                                                 .init(color: .clear, location: 0),
                                                                 .init(color: .clear, location: 0.15),
                                                                 .init(color: .black, location: 1)
                                                               
                                                             ]), startPoint: .leading, endPoint: .trailing))
            }
            VStack {
                if let profileImageData = entry.profileImageData, let uiImage = UIImage(data: profileImageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 60, height: 60)
                        .clipShape(/*@START_MENU_TOKEN@*/Circle()/*@END_MENU_TOKEN@*/)
                }
                
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .frame(width:25, height:15)
                        .foregroundColor(.gray)
                    Text(entry.summonerLevel)
                        .foregroundStyle(.white)
                        .bold()
                        .font(.caption2)
                }
                .offset(y: -10)
                Text(entry.gameName)

                    .foregroundStyle(.white)
                    .bold()
                    .font(.footnote)
                   
            }
            .padding()

        }
       
 
    }
}

struct LeagueWidget: Widget {
    let kind: String = "LeagueWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            LeagueWidgetEntryView(entry: entry)
                .containerBackground(.black, for: .widget)
            
            
        }
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled() // Here
    }
}

//extension ConfigurationAppIntent {
//    fileprivate static var smiley: ConfigurationAppIntent {
//        let intent = ConfigurationAppIntent()
//        intent.favoriteEmoji = "😀"
//        return intent
//    }
//    
//    fileprivate static var starEyes: ConfigurationAppIntent {
//        let intent = ConfigurationAppIntent()
//        intent.favoriteEmoji = "🤩"
//        return intent
//    }
//}

#Preview(as: .systemMedium) {
    LeagueWidget()
} timeline: {
    SimpleEntry(date: .now, imageData: nil, profileImageData: nil, summonerLevel: "30", gameName: "Summoner")
    SimpleEntry(date: .now, imageData: nil, profileImageData: nil, summonerLevel: "30", gameName: "Summoner")
}
