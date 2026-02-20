import SwiftUI
import SwiftData
import MapKit

struct MileageTrackerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Trip.date, order: .reverse) private var trips: [Trip]
    @State private var locationService = LocationService()
    @State private var showManualEntry = false
    @State private var showTripSummary = false
    @State private var completedTrip: Trip?
    @State private var tripPurpose = ""
    @State private var tripClassification: TripClassification = .business
    @State private var filterClassification: TripClassification? = nil
    @Query private var profiles: [UserProfile]

    private var mileageRate: Double { profiles.first?.mileageRate ?? 0.70 }

    private var businessTrips: [Trip] {
        trips.filter { $0.classificationRaw == "business" }
    }

    private var totalBusinessMiles: Double {
        businessTrips.reduce(0) { $0 + $1.distanceMiles }
    }

    private var filteredTrips: [Trip] {
        guard let filter = filterClassification else { return trips }
        return trips.filter { $0.classification == filter }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                trackerSection
                statsSection
                tripLogSection
            }
            .padding()
        }
        .navigationTitle("Mileage")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showManualEntry = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Add trip manually")
            }
        }
        .sheet(isPresented: $showManualEntry) {
            ManualTripEntryView()
        }
        .sheet(isPresented: $showTripSummary) {
            if let trip = completedTrip {
                TripSummarySheet(trip: trip, purpose: $tripPurpose, classification: $tripClassification, mileageRate: mileageRate) {
                    trip.purpose = tripPurpose
                    trip.classification = tripClassification
                    try? modelContext.save()
                    showTripSummary = false
                }
            }
        }
        .onAppear {
            locationService.requestPermission()
        }
    }

    private var trackerSection: some View {
        VStack(spacing: 20) {
            if locationService.isTracking {
                Text("Tracking... 🚗")
                    .font(.headline)
                    .foregroundStyle(.moneyGreen)

                Text(String(format: "%.1f mi", locationService.currentDistance))
                    .font(.system(size: 56, weight: .black, design: .rounded))
                    .foregroundStyle(.moneyGreen)

                Text(locationService.formattedElapsedTime)
                    .font(.title3.monospacedDigit())
                    .foregroundStyle(.warmGray)

                if !locationService.routeLatitudes.isEmpty {
                    miniMap
                }

                Button {
                    stopTrip()
                } label: {
                    Text("Stop")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 120, height: 120)
                        .background(Color.coralAlert)
                        .clipShape(Circle())
                }
                .accessibilityLabel("Stop tracking trip")
            } else {
                Text("Ready to track")
                    .font(.headline)
                    .foregroundStyle(.warmGray)

                Button {
                    locationService.startTracking()
                } label: {
                    Text("Start")
                        .font(.title.bold())
                        .foregroundStyle(.white)
                        .frame(width: 140, height: 140)
                        .background(Color.moneyGreen)
                        .clipShape(Circle())
                        .shadow(color: .moneyGreen.opacity(0.4), radius: 20)
                }
                .accessibilityLabel("Start tracking trip")
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }

    @ViewBuilder
    private var miniMap: some View {
        let coords = zip(locationService.routeLatitudes, locationService.routeLongitudes)
            .map { CLLocationCoordinate2D(latitude: $0, longitude: $1) }
        if let last = coords.last {
            Map {
                MapPolyline(coordinates: coords)
                    .stroke(.moneyGreen, lineWidth: 3)
                Marker("Current", coordinate: last)
                    .tint(.moneyGreen)
            }
            .frame(height: 180)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private var statsSection: some View {
        VStack(spacing: 8) {
            HStack {
                VStack {
                    Text(String(format: "%.0f", totalBusinessMiles))
                        .font(.title2.bold())
                        .foregroundStyle(.moneyGreen)
                    Text("Business Miles")
                        .font(.caption)
                        .foregroundStyle(.warmGray)
                }
                .frame(maxWidth: .infinity)
                VStack {
                    Text(CurrencyFormatter.format(totalBusinessMiles * mileageRate))
                        .font(.title2.bold())
                        .foregroundStyle(.successTeal)
                    Text("Mileage Deduction")
                        .font(.caption)
                        .foregroundStyle(.warmGray)
                }
                .frame(maxWidth: .infinity)
                VStack {
                    Text("\(trips.count)")
                        .font(.title2.bold())
                    Text("Total Trips")
                        .font(.caption)
                        .foregroundStyle(.warmGray)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .cardStyle()
    }

    private var tripLogSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Trip Log")
                    .font(.headline)
                Spacer()
                Menu {
                    Button("All") { filterClassification = nil }
                    Button("Business") { filterClassification = .business }
                    Button("Personal") { filterClassification = .personal }
                } label: {
                    Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
                }
                .accessibilityLabel("Filter trips")
            }

            if filteredTrips.isEmpty {
                EmptyStateView(emoji: "🚗", title: "No trips yet", message: "Start tracking to log your first trip")
            } else {
                ForEach(filteredTrips) { trip in
                    TripRow(trip: trip, mileageRate: mileageRate)
                }
            }
        }
    }

    private func stopTrip() {
        let result = locationService.stopTracking()
        let trip = Trip(
            date: Date(),
            startLatitude: result.startLat,
            startLongitude: result.startLon,
            purpose: "",
            classification: .business
        )
        trip.endTime = Date()
        trip.endLatitude = result.endLat
        trip.endLongitude = result.endLon
        trip.distanceMiles = result.distance
        trip.routeLatitudes = result.latitudes
        trip.routeLongitudes = result.longitudes
        trip.startTime = locationService.startTime ?? Date()
        modelContext.insert(trip)
        completedTrip = trip
        tripPurpose = ""
        tripClassification = .business
        showTripSummary = true
    }
}

struct TripRow: View {
    let trip: Trip
    var mileageRate: Double = 0.70
    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f
    }()

    var body: some View {
        HStack {
            Circle()
                .fill(trip.classification == .business ? Color.moneyGreen : Color.warmGray)
                .frame(width: 8, height: 8)
            VStack(alignment: .leading) {
                Text(trip.purpose.isEmpty ? (trip.classification == .business ? "Business Trip" : "Personal Trip") : trip.purpose)
                    .font(.subheadline)
                Text(dateFormatter.string(from: trip.date))
                    .font(.caption)
                    .foregroundStyle(.warmGray)
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text(String(format: "%.1f mi", trip.distanceMiles))
                    .font(.subheadline.bold())
                if trip.classification == .business {
                    Text(CurrencyFormatter.format(trip.distanceMiles * mileageRate))
                        .font(.caption)
                        .foregroundStyle(.successTeal)
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(trip.classification == .business ? "Business" : "Personal") trip, \(String(format: "%.1f", trip.distanceMiles)) miles")
    }
}

struct TripSummarySheet: View {
    let trip: Trip
    @Binding var purpose: String
    @Binding var classification: TripClassification
    var mileageRate: Double = 0.70
    let onSave: () -> Void

    let purposes = ["Client meeting", "Delivery", "Rideshare", "Errand", "Other"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Trip Complete! 🎉")
                    .font(.title.bold())

                VStack(spacing: 12) {
                    HStack {
                        Text("Distance")
                        Spacer()
                        Text(String(format: "%.1f mi", trip.distanceMiles))
                            .bold()
                    }
                    if let start = trip.startAddress {
                        HStack {
                            Text("From")
                            Spacer()
                            Text(start)
                                .foregroundStyle(.warmGray)
                        }
                    }
                    HStack {
                        Text("Estimated Deduction")
                        Spacer()
                        Text(CurrencyFormatter.format(trip.distanceMiles * mileageRate))
                            .bold()
                            .foregroundStyle(.successTeal)
                    }
                }
                .cardStyle()

                Picker("Classification", selection: $classification) {
                    Text("Business").tag(TripClassification.business)
                    Text("Personal").tag(TripClassification.personal)
                }
                .pickerStyle(.segmented)
                .accessibilityLabel("Trip classification")

                VStack(alignment: .leading, spacing: 8) {
                    Text("Purpose")
                        .font(.headline)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(purposes, id: \.self) { p in
                                ChipView(label: p, emoji: "", isSelected: purpose == p) {
                                    purpose = p
                                }
                            }
                        }
                    }
                    TextField("Or type a purpose...", text: $purpose)
                        .textFieldStyle(.roundedBorder)
                        .accessibilityLabel("Trip purpose")
                }

                Spacer()

                Button {
                    onSave()
                } label: {
                    Text("Save Trip")
                        .primaryButton()
                }
                .accessibilityLabel("Save trip")
            }
            .padding()
            .navigationTitle("Trip Summary")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct ManualTripEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date()
    @State private var distance: Double = 0
    @State private var purpose = ""
    @State private var classification: TripClassification = .business
    @State private var startAddress = ""
    @State private var endAddress = ""

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Date", selection: $date, displayedComponents: .date)
                    .accessibilityLabel("Trip date")
                TextField("Start Location", text: $startAddress)
                    .accessibilityLabel("Start location")
                TextField("End Location", text: $endAddress)
                    .accessibilityLabel("End location")
                HStack {
                    Text("Distance (miles)")
                    Spacer()
                    TextField("0", value: $distance, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                        .accessibilityLabel("Distance in miles")
                }
                TextField("Purpose", text: $purpose)
                    .accessibilityLabel("Trip purpose")
                Picker("Classification", selection: $classification) {
                    Text("Business").tag(TripClassification.business)
                    Text("Personal").tag(TripClassification.personal)
                }
                .accessibilityLabel("Trip classification")
            }
            .navigationTitle("Manual Trip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .accessibilityLabel("Cancel")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let trip = Trip(date: date, purpose: purpose, classification: classification, isManual: true)
                        trip.distanceMiles = distance
                        trip.startAddress = startAddress.isEmpty ? nil : startAddress
                        trip.endAddress = endAddress.isEmpty ? nil : endAddress
                        modelContext.insert(trip)
                        try? modelContext.save()
                        dismiss()
                    }
                    .disabled(distance <= 0)
                    .accessibilityLabel("Save trip")
                }
            }
        }
    }
}
