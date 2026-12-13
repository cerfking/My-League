//
//  LeagueWidgetBundle.swift
//  LeagueWidget
//
//  Created by Sebastian on 5/19/24.
//

import WidgetKit
import SwiftUI

@main
struct LeagueWidgetBundle: WidgetBundle {
    var body: some Widget {
        LeagueWidget()
        SessionTimerLiveActivity()
    }
}
