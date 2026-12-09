//
//  PlaceholderContent.swift
//  MyLeague
//
//  Created by Sebastian on 5/13/24.
//

import SwiftUI

/// The sheet for one ability or passive: its icon, name and stats, what it
/// does, then a clip of it in a game. Reads top to bottom in one scroll view.
struct PlaceholderContent: View {
    @Binding var isPresented: Bool
    @State var viewModel: SpellDetailsViewViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header

                if let description {
                    Text(description)
                        .font(.subheadline)
                        .lineSpacing(4)
                }

                VideoViewRepresented(mediaUrl: $viewModel.videoURL)
                    .aspectRatio(3 / 2, contentMode: .fit)
                    .background(.quaternary)
                    .clipShape(.rect(cornerRadius: 16))
            }
            .padding(24)
        }
    }

    private var header: some View {
        HStack(spacing: 16) {
            icon
                .frame(width: 64, height: 64)
                .clipShape(.rect(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 4) {
                if let name {
                    Text(name)
                        .font(.title3)
                        .bold()
                }
                if let spell = viewModel.spell {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Cooldown-String\(spell.cooldownBurn)")
                        Text("Cost-String\(spell.costBurn)")
                        Text("Range-String\(spell.rangeBurn)")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
        }
    }

    @ViewBuilder
    private var icon: some View {
        if let spell = viewModel.spell {
            SpellView(spell: spell)
        } else if let passive = viewModel.passive {
            PassiveView(passive: passive)
        }
    }

    private var name: String? {
        viewModel.spell?.name ?? viewModel.passive?.name
    }

    private var description: String? {
        (viewModel.spell?.description ?? viewModel.passive?.description)?
            .replacingBrTags()
            .toPlainText()
    }
}
