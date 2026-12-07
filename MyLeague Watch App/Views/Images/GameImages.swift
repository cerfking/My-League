//
//  GameImages.swift
//  MyLeague Watch App
//
//  Created by Sebastian on 12/6/26.
//

import LeagueCore
import SwiftUI

/// Round profile icon. The caller sets the size.
struct ProfileIcon: View {
    let iconID: Int
    @Environment(\.dataDragon) private var dataDragon

    var body: some View {
        RemoteImage(url: dataDragon.profileIcon(iconID)) { image in
            image.resizable().scaledToFit()
        } placeholder: {
            Circle().fill(.gray.opacity(0.4))
        }
        .clipShape(.circle)
        .overlay(Circle().stroke(.white.opacity(0.7), lineWidth: 1.5))
        .accessibilityHidden(true)
    }
}

/// Round champion icon. Scaled up slightly to crop the square art's
/// built-in border, the same trick the iPhone app uses.
struct ChampionIcon: View {
    let championKey: String
    @Environment(\.dataDragon) private var dataDragon

    var body: some View {
        RemoteImage(url: dataDragon.championIcon(championKey)) { image in
            image.resizable().scaledToFit().scaleEffect(1.1)
        } placeholder: {
            Color.gray.opacity(0.4)
        }
        .clipShape(.circle)
        .accessibilityHidden(true)
    }
}

/// Full-screen champion art behind a page, tinted with the result color.
/// Until the image arrives (or if it can't load), the tint alone is shown.
struct ChampionArtBackground: View {
    enum Style {
        /// The art is the point: darkened only behind the clock at the top
        /// and behind the text block at the bottom.
        case hero
        /// Text runs from top to bottom, so the art is dimmed everywhere.
        /// The top is dark too, because watchOS draws the clock and the
        /// title there, and some art (Lux, for one) is nearly white.
        case behindText
    }

    let championKey: String
    let tint: Color
    var style: Style = .behindText

    @Environment(\.isLuminanceReduced) private var isLuminanceReduced

    var body: some View {
        Color.clear
            .overlay(alignment: .top) {
                RemoteImage(url: DataDragon.loadingArt(championKey)) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color.clear
                }
            }
            .clipped()
            .overlay { scrim }
            // In Always-On the art is gone (see RemoteImage) and the tint is
            // a faint wash, so the screen stays mostly black.
            .background(tint.gradient.opacity(isLuminanceReduced ? 0.3 : 1))
            .accessibilityHidden(true)
    }

    @ViewBuilder private var scrim: some View {
        switch style {
        case .hero:
            // Clear in the middle where the face usually is; a dark,
            // result-colored band from just above the text downward.
            LinearGradient(
                stops: [
                    .init(color: .black.opacity(0.5), location: 0),
                    .init(color: .clear, location: 0.2),
                    .init(color: .clear, location: 0.36),
                    .init(color: tint.mix(with: .black, by: 0.55).opacity(0.85), location: 0.58),
                    .init(color: .black.opacity(0.94), location: 1),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        case .behindText:
            ZStack {
                tint.opacity(0.25)
                LinearGradient(
                    colors: [.black.opacity(0.55), .black.opacity(0.55), .black.opacity(0.9)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
    }
}

/// One item slot. Riot uses 0 for an empty slot.
struct ItemIcon: View {
    let itemID: Int
    @Environment(\.dataDragon) private var dataDragon

    var body: some View {
        Group {
            if itemID == 0 {
                Color.white.opacity(0.15)
            } else {
                RemoteImage(url: dataDragon.itemIcon(itemID)) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    Color.gray.opacity(0.4)
                }
            }
        }
        .clipShape(.rect(cornerRadius: 5))
        .accessibilityHidden(true)
    }
}

/// The map icon from the iPhone app's assets, picked by Riot's game mode.
struct MapIcon: View {
    let gameMode: String

    var body: some View {
        Group {
            switch gameMode {
            case "CLASSIC", "ARAM", "CHERRY":
                Image(gameMode).renderingMode(.template).resizable().scaledToFit()
            default:
                Image(systemName: "map").resizable().scaledToFit()
            }
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    NavigationStack {
        VStack {
            ProfileIcon(iconID: 29).frame(width: 34, height: 34)
            HStack {
                ChampionIcon(championKey: "Ahri").frame(width: 34, height: 34)
                ItemIcon(itemID: 3089).frame(width: 26, height: 26)
                ItemIcon(itemID: 0).frame(width: 26, height: 26)
                MapIcon(gameMode: "ARAM").frame(width: 16, height: 16)
            }
        }
        .containerBackground(for: .navigation) {
            ChampionArtBackground(championKey: "Ahri", tint: .blue)
        }
    }
}
