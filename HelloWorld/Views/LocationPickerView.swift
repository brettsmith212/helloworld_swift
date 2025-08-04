//
//  LocationPickerView.swift
//  HelloWorld
//

import SwiftUI
import MapKit
import CoreLocation

struct LocationPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var locationManager = LocationManager()
    
    let note: Note?
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    )
    
    var body: some View {
        NavigationStack {
            VStack {
                Map(coordinateRegion: $region, annotationItems: annotations) { annotation in
                    MapPin(coordinate: annotation.coordinate, tint: .blue)
                }
                .frame(height: 300)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                VStack(spacing: 16) {
                    if let location = locationManager.location {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "location")
                                    .foregroundStyle(.blue)
                                Text(locationManager.locationName ?? "Current Location")
                                    .font(.headline)
                                Spacer()
                            }
                            
                            Text("Lat: \(location.coordinate.latitude, specifier: "%.6f"), Lng: \(location.coordinate.longitude, specifier: "%.6f")")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .background(.gray.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        
                        Button("Use This Location") {
                            saveLocation()
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    } else {
                        VStack(spacing: 12) {
                            if locationManager.isLoading {
                                ProgressView("Getting location...")
                            } else {
                                Image(systemName: "location.slash")
                                    .font(.title2)
                                    .foregroundStyle(.secondary)
                                
                                Text("Location not available")
                                    .font(.headline)
                                
                                Button("Try Again") {
                                    locationManager.requestLocation()
                                }
                                .buttonStyle(.bordered)
                            }
                        }
                        .padding()
                    }
                }
                .padding()
                
                Spacer()
            }
            .navigationTitle("Add Location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                setupInitialLocation()
                locationManager.requestLocation()
            }
            .onChange(of: locationManager.location) { _, newLocation in
                if let location = newLocation {
                    region.center = location.coordinate
                }
            }
        }
    }
    
    private var annotations: [LocationAnnotation] {
        if let location = locationManager.location {
            return [LocationAnnotation(coordinate: location.coordinate)]
        } else if let note = note, let coordinate = note.coordinate {
            return [LocationAnnotation(coordinate: coordinate)]
        }
        return []
    }
    
    private func setupInitialLocation() {
        if let note = note, let coordinate = note.coordinate {
            region.center = coordinate
        }
    }
    
    private func saveLocation() {
        guard let note = note,
              let location = locationManager.location else { return }
        
        note.updateLocation(location, name: locationManager.locationName)
        dismiss()
    }
}

struct LocationAnnotation: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
}

#Preview {
    LocationPickerView(note: nil)
}
