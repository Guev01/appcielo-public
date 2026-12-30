import SwiftUI

public struct ConstellationCatalogView: View {
    private enum CatalogFilter: String, CaseIterable, Identifiable {
        case all = "Todos"
        case constellations = "Constelaciones"
        case planets = "Planetas"
        case showers = "Lluvias"

        var id: String { rawValue }
    }

    @ObservedObject var viewModel: SkyViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedFilter: CatalogFilter = .all
    @State private var onlyVisible: Bool = false

    public init(viewModel: SkyViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        let sortedPlanets = sortedAndFilteredPlanets()
        let sortedConstellations = sortedAndFilteredConstellations()
        let sortedShowers = sortedAndFilteredShowers()
        let visiblePlanetsCount = sortedPlanets.filter { $0.coord.altitudeDeg >= 0 }.count
        let visibleConstellationsCount = sortedConstellations.filter { $0.coord.altitudeDeg >= 0 }.count
        let visibleShowersCount = sortedShowers.filter { $0.coord.altitudeDeg >= 0 }.count

        let showPlanetsSection = (selectedFilter == .all || selectedFilter == .planets) && !sortedPlanets.isEmpty
        let showShowersSection = (selectedFilter == .all || selectedFilter == .showers) && !sortedShowers.isEmpty
        let showConstellationsSection = (selectedFilter == .all || selectedFilter == .constellations) && !sortedConstellations.isEmpty

        NavigationStack {
            VStack(spacing: 0) {
                VStack(spacing: 8) {
                    Picker("Categoría", selection: $selectedFilter) {
                        ForEach(CatalogFilter.allCases) { filter in
                            Text(filter.rawValue).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)

                    HStack {
                        Button {
                            onlyVisible.toggle()
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: onlyVisible ? "eye.fill" : "eye")
                                    .font(.caption.weight(.semibold))
                                Text("Solo visibles")
                                    .font(.caption.weight(.semibold))
                            }
                            .foregroundColor(onlyVisible ? .cyan : .white.opacity(0.8))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                onlyVisible
                                    ? Color.cyan.opacity(0.18)
                                    : Color(red: 0.07, green: 0.10, blue: 0.18),
                                in: Capsule()
                            )
                            .overlay(
                                Capsule()
                                    .stroke(onlyVisible ? Color.cyan.opacity(0.85) : Color.white.opacity(0.16), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)

                        Spacer()
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color(red: 0.03, green: 0.05, blue: 0.10))

                List {
                    if !showPlanetsSection && !showShowersSection && !showConstellationsSection {
                        ContentUnavailableView(
                            onlyVisible ? "Sin objetos visibles" : (selectedFilter == .showers ? "Sin lluvias activas" : "Sin resultados"),
                            systemImage: onlyVisible ? "eye.slash" : "sparkles",
                            description: Text(
                                onlyVisible
                                    ? "No hay objetos sobre el horizonte con el filtro actual."
                                    : (selectedFilter == .showers
                                        ? "No hay lluvias de estrellas activas para la fecha seleccionada."
                                        : "No se encontraron objetos celestes para \"\(viewModel.searchQuery)\".")
                            )
                        )
                        .listRowBackground(Color.clear)
                    } else {
                        if showShowersSection {
                            Section("Lluvias activas (\(visibleShowersCount) visibles)") {
                                ForEach(sortedShowers, id: \.shower.id) { item in
                                    showerRow(item.shower, coord: item.coord)
                                        .listRowBackground(Color(red: 0.07, green: 0.10, blue: 0.18))
                                }
                            }
                        }

                        if showPlanetsSection {
                            Section("Planetas (\(visiblePlanetsCount) visibles)") {
                                ForEach(sortedPlanets, id: \.planet.id) { item in
                                    planetRow(item.planet, coord: item.coord, position: item.position)
                                        .listRowBackground(Color(red: 0.07, green: 0.10, blue: 0.18))
                                }
                            }
                        }

                        if showConstellationsSection {
                            Section("Constelaciones (\(visibleConstellationsCount) visibles)") {
                                ForEach(sortedConstellations, id: \.constellation.id) { item in
                                    constellationRow(item.constellation, coord: item.coord)
                                        .listRowBackground(Color(red: 0.07, green: 0.10, blue: 0.18))
                                }
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color(red: 0.03, green: 0.05, blue: 0.10).ignoresSafeArea())
            }
            .background(Color(red: 0.03, green: 0.05, blue: 0.10).ignoresSafeArea())
            .navigationTitle("Catálogo Celeste")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $viewModel.searchQuery, prompt: "Buscar constelación, planeta o lluvia...")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if viewModel.hasGuidedTarget {
                        Button("Limpiar guía") {
                            viewModel.clearGuidedTarget()
                        }
                        .foregroundColor(.orange)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                    .foregroundColor(.cyan)
                }
            }
        }
    }

    // MARK: - Ordenamiento y filtrado

    private func sortedAndFilteredPlanets() -> [(planet: PlanetEntry, coord: HorizontalCoord, position: PlanetPosition?)] {
        let items = viewModel.filteredPlanets.compactMap { planet -> (planet: PlanetEntry, coord: HorizontalCoord, position: PlanetPosition?)? in
            let position = viewModel.planetPosition(for: planet)
            let coord = position?.coord ?? viewModel.horizontalCoord(for: planet) ?? HorizontalCoord(azimuthDeg: 0, altitudeDeg: -90)
            if onlyVisible && coord.altitudeDeg < 0 {
                return nil
            }
            return (planet, coord, position)
        }
        return items.sorted { $0.coord.altitudeDeg > $1.coord.altitudeDeg }
    }

    private func sortedAndFilteredConstellations() -> [(constellation: ConstellationEntry, coord: HorizontalCoord)] {
        let items = viewModel.filteredConstellations.compactMap { constellation -> (constellation: ConstellationEntry, coord: HorizontalCoord)? in
            let coord = viewModel.horizontalCoord(for: constellation)
            if onlyVisible && coord.altitudeDeg < 0 {
                return nil
            }
            return (constellation, coord)
        }
        return items.sorted { $0.coord.altitudeDeg > $1.coord.altitudeDeg }
    }

    private func sortedAndFilteredShowers() -> [(shower: MeteorShowerEntry, coord: HorizontalCoord)] {
        let items = viewModel.filteredActiveMeteorShowers.compactMap { shower -> (shower: MeteorShowerEntry, coord: HorizontalCoord)? in
            let coord = viewModel.horizontalCoord(for: shower)
            if onlyVisible && coord.altitudeDeg < 0 {
                return nil
            }
            return (shower, coord)
        }
        return items.sorted { $0.coord.altitudeDeg > $1.coord.altitudeDeg }
    }

    // MARK: - Filas

    private func showerRow(_ shower: MeteorShowerEntry, coord: HorizontalCoord) -> some View {
        let isVisible = coord.altitudeDeg >= 0
        let isSelected = viewModel.selectedMeteorShower?.id == shower.id
        let cardinal = AstronomyMath.cardinalDirection(for: coord.azimuthDeg)

        return HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(red: 0.72, green: 0.58, blue: 1.0).opacity(0.22))
                    .frame(width: 34, height: 34)
                Image(systemName: "sparkles")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color(red: 0.86, green: 0.78, blue: 1.0))
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(shower.spanishName)
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("(\(shower.name))")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }

                HStack(spacing: 6) {
                    Text("ZHR \(shower.zhr)")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(Color(red: 0.86, green: 0.78, blue: 1.0))
                    Text("•")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.4))
                    Text(String(format: "%.0f km/s", shower.velocityKmS))
                        .font(.caption.monospacedDigit())
                        .foregroundColor(.white.opacity(0.75))
                }

                Text(String(format: "%@ • %@ • Alt %+.0f°", isVisible ? "Visible" : "Bajo horizonte", cardinal, coord.altitudeDeg))
                    .font(.caption2.weight(.medium))
                    .foregroundColor(isVisible ? .green : .orange.opacity(0.9))
            }

            Spacer(minLength: 8)

            Button {
                viewModel.selectMeteorShower(shower)
                dismiss()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "location.north.fill")
                    Text(isSelected ? "Guiando" : "Guiar")
                }
                .font(.caption.weight(.bold))
                .foregroundColor(.black)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(isSelected ? Color.green : Color.cyan, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }

    private func planetRow(_ planet: PlanetEntry, coord: HorizontalCoord, position: PlanetPosition?) -> some View {
        let altitudeDeg = coord.altitudeDeg
        let isVisible = altitudeDeg >= 0
        let isSelected = viewModel.selectedPlanet?.id == planet.id
        let distanceText = position.map { String(format: "%.2f UA", $0.distanceAU) } ?? "—"
        let magnitude = position?.magnitude ?? planet.baseMagnitude
        let cardinal = AstronomyMath.cardinalDirection(for: coord.azimuthDeg)
        let visibility = planetVisibilityInfo(altitudeDeg: altitudeDeg, magnitude: magnitude)

        return HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(red: planet.colorRed, green: planet.colorGreen, blue: planet.colorBlue).opacity(0.22))
                    .frame(width: 34, height: 34)
                Text(planet.symbol)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color(red: planet.colorRed, green: planet.colorGreen, blue: planet.colorBlue))
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(planet.spanishName)
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("(\(planet.name))")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }

                HStack(spacing: 6) {
                    Text(visibility.label)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(visibility.color)

                    if isVisible {
                        Text("•")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.4))
                        Text(String(format: "mag %+.1f", magnitude))
                            .font(.caption.monospacedDigit())
                            .foregroundColor(.white.opacity(0.75))
                    }
                }

                HStack(spacing: 6) {
                    Text(distanceText)
                        .font(.caption2.monospacedDigit())
                        .foregroundColor(.white.opacity(0.7))

                    Text("•")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.4))

                    Text(String(format: "%@ • Alt %+.0f°", cardinal, altitudeDeg))
                        .font(.caption2.monospacedDigit())
                        .foregroundColor(.white.opacity(0.75))
                }
            }

            Spacer(minLength: 8)

            Button {
                viewModel.selectPlanet(planet)
                dismiss()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "location.north.fill")
                    Text(isSelected ? "Guiando" : "Guiar")
                }
                .font(.caption.weight(.bold))
                .foregroundColor(.black)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(isSelected ? Color.green : Color.cyan, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }

    private func planetVisibilityInfo(altitudeDeg: Double, magnitude: Double) -> (label: String, color: Color) {
        guard altitudeDeg >= 0 else {
            return ("Bajo horizonte", .orange.opacity(0.9))
        }
        if magnitude <= 5.5 {
            return ("A simple vista", .green)
        } else if magnitude <= 6.5 {
            return ("Con binoculares", .cyan)
        } else {
            return ("Con telescopio", Color(red: 0.78, green: 0.65, blue: 1.0))
        }
    }

    private func constellationRow(_ constellation: ConstellationEntry, coord: HorizontalCoord) -> some View {
        let isVisible = coord.altitudeDeg >= 0
        let isSelected = viewModel.selectedConstellation?.id == constellation.id
        let distanceFormatted = Int(round(constellation.distanceLightYears)).formatted(.number.grouping(.automatic))

        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(constellation.spanishName)
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("(\(constellation.name))")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }

                HStack(spacing: 8) {
                    Text("\(distanceFormatted) años luz")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.75))

                    Text("•")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.4))

                    Text(String(format: "%@ (Alt %+.0f°)", isVisible ? "Visible" : "Bajo horizonte", coord.altitudeDeg))
                        .font(.caption.weight(.medium))
                        .foregroundColor(isVisible ? .green : .orange.opacity(0.9))
                }
            }

            Spacer(minLength: 8)

            Button {
                viewModel.selectConstellation(constellation)
                dismiss()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "location.north.fill")
                    Text(isSelected ? "Guiando" : "Guiar")
                }
                .font(.caption.weight(.bold))
                .foregroundColor(.black)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(isSelected ? Color.green : Color.cyan, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }
}
