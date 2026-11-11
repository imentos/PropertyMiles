//
//  MainTabView.swift
//  RealEstateMileageTracker
//
//  Created by Kuo, Ray on 3/8/26.
//

import SwiftUI
import CoreLocation
import StoreKit

struct MainTabView: View {
    private enum Tab { case trips, locations, reports, settings }

    @EnvironmentObject private var tripStore: TripStore
    @EnvironmentObject private var tripManager: TripManager
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.requestReview) private var requestReview
    @State private var selectedTab: Tab = .trips
    @State private var isTripListVisible = false
    @State private var awaitingForeground = true

    var body: some View {
        TabView(selection: $selectedTab) {
            TripsView(isListVisible: $isTripListVisible)
                .tabItem {
                    Label("Trips", systemImage: "car")
                }
                .tag(Tab.trips)

            LocationNicknamesView()
                .tabItem {
                    Label("Locations", systemImage: "map")
                }
                .tag(Tab.locations)

            ReportsView()
                .tabItem {
                    Label("Reports", systemImage: "chart.bar")
                }
                .tag(Tab.reports)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(Tab.settings)
        }
        .task(id: scenePhase) {
            if scenePhase == .background {
                awaitingForeground = true
            } else if scenePhase == .active && awaitingForeground {
                awaitingForeground = false
                guard selectedTab == .trips, isTripListVisible,
                      ReviewPromptPolicy().consumePendingMilestone() else { return }
                requestReview()
            }
        }
        .onAppear {
            // Link tripStore to tripManager for place matching
            tripManager.tripStore = tripStore
            
            // Request location permission on first launch
            if tripManager.locationPermissionStatus == .notDetermined {
                tripManager.requestLocationPermission()
            }
            // Auto-start tracking if already authorized
            else if tripManager.locationPermissionStatus == .authorizedAlways && !tripManager.isTracking {
                print("🚀 Starting tracking from MainTabView (already authorized)")
                tripManager.startTracking()
            }
        }
    }
}

#Preview {
    MainTabView()
}
