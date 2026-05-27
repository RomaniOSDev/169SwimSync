//
//  DashboardView.swift
//  169SwimSync
//

import SwiftUI

/// Legacy alias — main home screen is `HomeView`.
struct DashboardView: View {
    @ObservedObject var viewModel: SwimSyncViewModel

    var body: some View {
        HomeView(viewModel: viewModel)
    }
}
