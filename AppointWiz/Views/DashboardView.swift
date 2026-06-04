//
//  DashboardView.swift
//  AppointWiz
//

import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.appPalette) private var palette
    @Query(sort: \Appointment.startTime) private var appointments: [Appointment]
    @Query private var clients: [Client]
    @Query private var businesses: [BusinessProfile]

    @State private var revenuePeriod: RevenuePeriod = .month

    private var business: BusinessProfile? { businesses.first }
    private var currencySymbol: String {
        CurrencySymbols.symbol(for: business?.currency ?? "HKD")
    }

    enum RevenuePeriod: String, CaseIterable {
        case today, week, month, year
        var label: String {
            switch self {
            case .today: return "Today"
            case .week: return "Week"
            case .month: return "Month"
            case .year: return "Year"
            }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    revenueFilters
                    statsGrid
                    upcomingSection
                    activitySection
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(palette.background)
            #if os(iOS)
            .toolbar(.hidden, for: .navigationBar)
            #endif
        }
    }

    private var header: some View {
        let greeting: String = {
            if let first = business?.firstName, !first.isEmpty { return "Hi, \(first)! 👋" }
            return "Dashboard"
        }()

        return HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting)
                    .font(.title.bold())
                    .foregroundStyle(palette.foreground)
                Text(Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                    .font(.subheadline)
                    .foregroundStyle(palette.mutedForeground)
            }
            Spacer()
            profileBubble
        }
        .padding(.top, 8)
    }

    @ViewBuilder
    private var profileBubble: some View {
        Group {
            if business?.photoData != nil {
                StoredImageView(data: business?.photoData)
            } else {
                let initials = [business?.firstName, business?.lastName]
                    .compactMap { $0?.first }
                    .map { String($0).uppercased() }
                    .joined()
                Text(initials.isEmpty ? String(business?.name.prefix(1) ?? "B").uppercased() : initials)
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(palette.primary)
            }
        }
        .frame(width: 44, height: 44)
        .clipShape(Circle())
    }

    private var revenueFilters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(RevenuePeriod.allCases, id: \.self) { period in
                    FilterChip(title: period.label, isSelected: revenuePeriod == period) {
                        revenuePeriod = period
                    }
                }
            }
        }
    }

    private var statsGrid: some View {
        let stats = AppDataService.dashboardStats(appointments: appointments, clientCount: clients.count)
        let revenue: Double = {
            switch revenuePeriod {
            case .today: return stats.revenueToday
            case .week: return stats.revenueThisWeek
            case .month: return stats.revenueThisMonth
            case .year: return stats.revenueThisYear
            }
        }()

        return LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            statCard(title: "Revenue", value: AppFormatters.currency(revenue, symbol: currencySymbol), subtitle: "\(revenuePeriod.label) total", icon: "dollarsign")
            statCard(title: "Today", value: "\(stats.todayAppointments)", subtitle: "\(stats.thisWeekAppointments) this week", icon: "calendar")
            statCard(
                title: "Pending",
                value: "\(stats.pendingCount)",
                subtitle: pipelineSubtitle(stats: stats),
                icon: "clock",
                valueColor: Color(hex: "#F59E0B")
            )
            statCard(title: "Clients", value: "\(stats.totalClients)", subtitle: "\(stats.completedCount) visits done", icon: "person.2")
        }
    }

    private func pipelineSubtitle(stats: DashboardStats) -> String {
        let forecast = AppFormatters.currency(stats.pipelineRevenue, symbol: currencySymbol)
        let bookings = stats.pendingCount + stats.confirmedCount
        if bookings == 0 {
            return "\(forecast) forecast pipeline"
        }
        return "\(forecast) forecast · \(bookings) pending & confirmed"
    }

    private func statCard(title: String, value: String, subtitle: String, icon: String, valueColor: Color? = nil) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(palette.mutedForeground)
                Spacer()
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(palette.primary)
            }
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(valueColor ?? palette.foreground)
            Text(subtitle)
                .font(.caption2)
                .foregroundStyle(palette.mutedForeground)
        }
        .appCard()
    }

    private var upcomingSection: some View {
        let upcoming = AppDataService.upcomingAppointments(appointments, limit: 6)
        return VStack(alignment: .leading, spacing: 12) {
            Text("Upcoming")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.foreground)

            if upcoming.isEmpty {
                Text("No upcoming appointments")
                    .font(.subheadline)
                    .foregroundStyle(palette.mutedForeground)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            } else {
                ForEach(upcoming) { apt in
                    NavigationLink(value: apt) {
                        upcomingRow(apt)
                    }
                    .buttonStyle(.plain)
                }
                NavigationLink {
                    AppointmentsListView()
                } label: {
                    HStack {
                        Text("View all appointments")
                            .font(.subheadline.weight(.semibold))
                        Image(systemName: "arrow.right")
                            .font(.caption)
                    }
                    .foregroundStyle(palette.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
            }
        }
        .navigationDestination(for: Appointment.self) { apt in
            AppointmentDetailView(appointment: apt)
        }
    }

    private func upcomingRow(_ apt: Appointment) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(apt.startTime.formatted(date: .omitted, time: .shortened))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.primary)
                Text(AppFormatters.shortDate(apt.startTime))
                    .font(.caption2)
                    .foregroundStyle(palette.mutedForeground)
            }
            .frame(width: 60, alignment: .leading)

            Circle()
                .fill(Color(hex: apt.service?.color ?? "#9CA3AF"))
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 2) {
                Text(apt.client?.displayName ?? "Client")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.foreground)
                Text(apt.service?.name ?? "Service")
                    .font(.caption)
                    .foregroundStyle(palette.mutedForeground)
            }
            Spacer()
            Text(AppFormatters.currency(apt.price, symbol: currencySymbol))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.primary)
        }
        .appCard()
    }

    private var activitySection: some View {
        let activity = AppDataService.recentActivity(appointments, limit: 8)
        return VStack(alignment: .leading, spacing: 12) {
            Text("Recent Activity")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.foreground)

            if activity.isEmpty {
                Text("No recent activity")
                    .font(.subheadline)
                    .foregroundStyle(palette.mutedForeground)
            } else {
                ForEach(activity) { item in
                    HStack(alignment: .top, spacing: 12) {
                        Circle()
                            .fill(palette.primary)
                            .frame(width: 8, height: 8)
                            .padding(.top, 5)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.description)
                                .font(.subheadline)
                                .foregroundStyle(palette.foreground)
                            if let name = item.clientName {
                                Text(name)
                                    .font(.caption)
                                    .foregroundStyle(palette.primary)
                            }
                            Text(AppFormatters.timeAgo(item.timestamp))
                                .font(.caption2)
                                .foregroundStyle(palette.mutedForeground)
                        }
                    }
                    .padding(.vertical, 6)
                }
            }
        }
    }
}
