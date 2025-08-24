import SwiftUI
import CoreLocation

// Main view for the compass app
struct CompassView: View {
    // State object to manage location and heading updates
    @StateObject private var locationViewModel = LocationViewModel()
    // Environment variable to detect orientation changes
    @Environment(\.verticalSizeClass) var verticalSizeClass

    var body: some View {
        ZStack {
            // Background color
            Color.black.edgesIgnoringSafeArea(.all)

            // Conditionally apply layout based on orientation
            if verticalSizeClass == .compact {
                // Landscape layout
                HStack(alignment: .center) {
                    Spacer()
                    HeadingView(
                        headingDirection: locationViewModel.headingDirection,
                        heading: locationViewModel.heading
                    )
                    Spacer()
                    CompassWithIndicatorView(heading: $locationViewModel.heading)
                    Spacer()
                    GPSInfoView(
                        latitude: locationViewModel.latitude,
                        longitude: locationViewModel.longitude,
                        altitude: locationViewModel.altitude
                    )
                    Spacer()
                }
                .padding()
            } else {
                // Portrait layout
                VStack(spacing: 40) {
                    Spacer()
                    
                    HeadingView(
                        headingDirection: locationViewModel.headingDirection,
                        heading: locationViewModel.heading
                    )
                    
                    CompassWithIndicatorView(heading: $locationViewModel.heading)

                    GPSInfoView(
                        latitude: locationViewModel.latitude,
                        longitude: locationViewModel.longitude,
                        altitude: locationViewModel.altitude
                    )
                    
                    Spacer()
                }
                .padding()
            }
        }
        .onAppear {
            locationViewModel.startUpdating()
        }
    }
}

// Reusable view for the heading text (e.g., "NW 315°")
struct HeadingView: View {
    var headingDirection: String
    var heading: Double
    
    var body: some View {
        VStack(spacing: 5) {
            Text(headingDirection)
                .font(.system(size: 48, weight: .bold))
                .foregroundColor(.white)
            Text("\(Int(heading))°")
                .font(.system(size: 24, weight: .light))
                .foregroundColor(.gray)
        }
    }
}

// Reusable view for the compass dial and the red indicator dot
struct CompassWithIndicatorView: View {
    @Binding var heading: Double
    
    var body: some View {
        ZStack {
            CompassDialView(heading: $heading)

            // Red indicator dot at the top, outside the dial
            Circle()
                .fill(Color.red)
                .frame(width: 10, height: 10)
                .shadow(color: .red.opacity(0.5), radius: 5)
                .offset(y: -165) // Position it just outside the main dial
        }
    }
}

// Reusable view for the GPS coordinates and altitude
struct GPSInfoView: View {
    var latitude: Double
    var longitude: Double
    var altitude: Double
    
    var body: some View {
        VStack(spacing: 10) {
            // Latitude and Longitude
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Latitude")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text(String(format: "%.4f", latitude))
                        .font(.headline)
                        .foregroundColor(.white)
                }
                VStack(alignment: .leading, spacing: 5) {
                    Text("Longitude")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text(String(format: "%.4f", longitude))
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }
            
            // Altitude
            VStack(alignment: .center, spacing: 5) {
                Text("Altitude")
                    .font(.caption)
                    .foregroundColor(.gray)
                Text(String(format: "%.1f m", altitude))
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.15))
        .cornerRadius(20)
    }
}


// A view that represents the compass dial
struct CompassDialView: View {
    @Binding var heading: Double
    private let tickCount = 36 // 360 degrees / 10 degrees per tick

    var body: some View {
        ZStack {
            // Base of the compass
            Circle()
                .fill(Color.gray.opacity(0.1))
                .frame(width: 300, height: 300)
                .overlay(
                    Circle().stroke(Color.gray, lineWidth: 0.5)
                )

            // Tick marks for degrees
            ForEach(0..<tickCount * 2, id: \.self) { i in
                let isMajorTick = i % (tickCount / 6) == 0 // Every 30 degrees
                Rectangle()
                    .fill(isMajorTick ? Color.white.opacity(0.8) : Color.gray)
                    .frame(width: 1, height: isMajorTick ? 15 : 7)
                    .offset(y: -142.5)
                    .rotationEffect(.degrees(Double(i) * 5)) // 360 / (36*2) = 5
            }

            // Cardinal directions
            ForEach(["N", "E", "S", "W"], id: \.self) { direction in
                Text(direction)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(direction == "N" ? .red : .white)
                    .offset(y: -120)
                    .rotationEffect(.degrees(headingForDirection(direction)))
            }
            
            // Compass needle pointing up (static relative to the dial)
            // The entire ZStack rotates, so the needle always points to North
            VStack(spacing: 0) {
                 Polygon(sides: 3) // Triangle shape
                    .fill(Color.red)
                    .frame(width: 15, height: 15)
                Rectangle()
                    .fill(Color.red)
                    .frame(width: 2, height: 95) // Shortened the needle
            }
            .offset(y: -55) // Adjusted the offset
            .shadow(color: .red.opacity(0.5), radius: 10, x: 0, y: 0)


        }
        .rotationEffect(.degrees(-heading))
        .animation(.spring(), value: heading)
    }
    
    // Helper to get the degree for each cardinal direction
    private func headingForDirection(_ direction: String) -> Double {
        switch direction {
        case "N": return 0
        case "E": return 90
        case "S": return 180
        case "W": return 270
        default: return 0
        }
    }
}

// Custom Triangle Shape
struct Polygon: Shape {
    let sides: Int
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.width / 2, y: rect.height / 2)
        let radius = rect.width / 2
        
        let angle = (360.0 / Double(sides)) * .pi / 180.0
        
        for i in 0..<sides {
            let x = center.x + CGFloat(cos(angle * Double(i) - .pi / 2)) * CGFloat(radius)
            let y = center.y + CGFloat(sin(angle * Double(i) - .pi / 2)) * CGFloat(radius)
            
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        return path
    }
}


// ViewModel to manage location and heading updates
class LocationViewModel: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    
    // Published properties to update the UI
    @Published var heading: Double = 0.0
    @Published var latitude: Double = 0.0
    @Published var longitude: Double = 0.0
    @Published var altitude: Double = 0.0

    // Computed property to get the cardinal direction
    var headingDirection: String {
        let directions = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let index = Int((heading + 22.5) / 45.0) & 7
        return directions[index]
    }

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
    }

    // Start location and heading updates
    func startUpdating() {
        if CLLocationManager.headingAvailable() {
            locationManager.startUpdatingHeading()
        }
        locationManager.startUpdatingLocation()
    }

    // Delegate method for heading updates
    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        DispatchQueue.main.async {
            self.heading = newHeading.trueHeading
        }
    }
    
    // Delegate method for location updates
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        DispatchQueue.main.async {
            self.latitude = location.coordinate.latitude
            self.longitude = location.coordinate.longitude
            self.altitude = location.altitude
        }
    }
    
    // Delegate method for authorization changes
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            startUpdating()
        }
    }
}

struct CompassView_Previews: PreviewProvider {
    static var previews: some View {
        // Preview in landscape
        CompassView()
            .previewInterfaceOrientation(.landscapeLeft)
    }
}

