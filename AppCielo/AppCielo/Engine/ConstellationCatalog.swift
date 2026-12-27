import Foundation

public struct ConstellationSegment: Sendable, Hashable {
    public let fromId: String
    public let toId: String

    public init(fromId: String, toId: String) {
        self.fromId = fromId
        self.toId = toId
    }
}

public struct ConstellationEntry: Identifiable, Sendable, Hashable {
    public let id: String
    public let name: String
    public let spanishName: String
    public let centerRAHours: Double
    public let centerDecDeg: Double
    public let distanceLightYears: Double
    public let stars: [StarEntry]
    public let segments: [ConstellationSegment]

    public init(
        id: String,
        name: String,
        spanishName: String,
        centerRAHours: Double,
        centerDecDeg: Double,
        distanceLightYears: Double,
        stars: [StarEntry],
        segments: [ConstellationSegment]
    ) {
        self.id = id
        self.name = name
        self.spanishName = spanishName
        self.centerRAHours = centerRAHours
        self.centerDecDeg = centerDecDeg
        self.distanceLightYears = distanceLightYears
        self.stars = stars
        self.segments = segments
    }
}

public enum ConstellationCatalog {
    public static let all: [ConstellationEntry] = [
        // 1. Orión
        ConstellationEntry(
            id: "orion",
            name: "Orion",
            spanishName: "Orión",
            centerRAHours: 5.55,
            centerDecDeg: 2.0,
            distanceLightYears: 1344,
            stars: [
                StarEntry(id: "ori_betelgeuse", name: "Betelgeuse", spanishName: "Betelgeuse", raHours: 5.9195, decDeg: 7.4071, magnitude: 0.42, distanceLightYears: 548),
                StarEntry(id: "ori_bellatrix", name: "Bellatrix", spanishName: "Bellatrix", raHours: 5.4189, decDeg: 6.3497, magnitude: 1.64, distanceLightYears: 250),
                StarEntry(id: "ori_mintaka", name: "Mintaka", spanishName: "Mintaka", raHours: 5.5334, decDeg: -0.2991, magnitude: 2.23, distanceLightYears: 1200),
                StarEntry(id: "ori_alnilam", name: "Alnilam", spanishName: "Alnilam", raHours: 5.6036, decDeg: -1.2019, magnitude: 1.69, distanceLightYears: 2000),
                StarEntry(id: "ori_alnitak", name: "Alnitak", spanishName: "Alnitak", raHours: 5.6793, decDeg: -1.9426, magnitude: 1.77, distanceLightYears: 1260),
                StarEntry(id: "ori_saiph", name: "Saiph", spanishName: "Saiph", raHours: 5.7959, decDeg: -9.6696, magnitude: 2.09, distanceLightYears: 650),
                StarEntry(id: "ori_rigel", name: "Rigel", spanishName: "Rigel", raHours: 5.2423, decDeg: -8.2016, magnitude: 0.13, distanceLightYears: 863),
                StarEntry(id: "ori_meissa", name: "Meissa", spanishName: "Meissa", raHours: 5.5856, decDeg: 9.9342, magnitude: 3.33, distanceLightYears: 1100)
            ],
            segments: [
                ConstellationSegment(fromId: "ori_meissa", toId: "ori_betelgeuse"),
                ConstellationSegment(fromId: "ori_meissa", toId: "ori_bellatrix"),
                ConstellationSegment(fromId: "ori_betelgeuse", toId: "ori_bellatrix"),
                ConstellationSegment(fromId: "ori_betelgeuse", toId: "ori_alnitak"),
                ConstellationSegment(fromId: "ori_bellatrix", toId: "ori_mintaka"),
                ConstellationSegment(fromId: "ori_mintaka", toId: "ori_alnilam"),
                ConstellationSegment(fromId: "ori_alnilam", toId: "ori_alnitak"),
                ConstellationSegment(fromId: "ori_mintaka", toId: "ori_rigel"),
                ConstellationSegment(fromId: "ori_alnitak", toId: "ori_saiph"),
                ConstellationSegment(fromId: "ori_rigel", toId: "ori_saiph")
            ]
        ),

        // 2. Osa Mayor
        ConstellationEntry(
            id: "ursa_major",
            name: "Ursa Major",
            spanishName: "Osa Mayor",
            centerRAHours: 12.15,
            centerDecDeg: 55.0,
            distanceLightYears: 81,
            stars: [
                StarEntry(id: "uma_dubhe", name: "Dubhe", spanishName: "Dubhe", raHours: 11.0621, decDeg: 61.7510, magnitude: 1.79, distanceLightYears: 123),
                StarEntry(id: "uma_merak", name: "Merak", spanishName: "Merak", raHours: 11.0307, decDeg: 56.3824, magnitude: 2.37, distanceLightYears: 79),
                StarEntry(id: "uma_phecda", name: "Phecda", spanishName: "Phecda", raHours: 11.8972, decDeg: 53.6948, magnitude: 2.44, distanceLightYears: 83),
                StarEntry(id: "uma_megrez", name: "Megrez", spanishName: "Megrez", raHours: 12.2570, decDeg: 57.0326, magnitude: 3.31, distanceLightYears: 80),
                StarEntry(id: "uma_alioth", name: "Alioth", spanishName: "Alioth", raHours: 12.9005, decDeg: 55.9598, magnitude: 1.77, distanceLightYears: 83),
                StarEntry(id: "uma_mizar", name: "Mizar", spanishName: "Mizar", raHours: 13.3987, decDeg: 54.9254, magnitude: 2.27, distanceLightYears: 78),
                StarEntry(id: "uma_alkaid", name: "Alkaid", spanishName: "Alkaid", raHours: 13.7923, decDeg: 49.3133, magnitude: 1.86, distanceLightYears: 104)
            ],
            segments: [
                ConstellationSegment(fromId: "uma_dubhe", toId: "uma_merak"),
                ConstellationSegment(fromId: "uma_merak", toId: "uma_phecda"),
                ConstellationSegment(fromId: "uma_phecda", toId: "uma_megrez"),
                ConstellationSegment(fromId: "uma_megrez", toId: "uma_dubhe"),
                ConstellationSegment(fromId: "uma_megrez", toId: "uma_alioth"),
                ConstellationSegment(fromId: "uma_alioth", toId: "uma_mizar"),
                ConstellationSegment(fromId: "uma_mizar", toId: "uma_alkaid")
            ]
        ),

        // 3. Osa Menor
        ConstellationEntry(
            id: "ursa_minor",
            name: "Ursa Minor",
            spanishName: "Osa Menor",
            centerRAHours: 15.0,
            centerDecDeg: 78.0,
            distanceLightYears: 433,
            stars: [
                StarEntry(id: "umi_polaris", name: "Polaris", spanishName: "Polar", raHours: 2.5303, decDeg: 89.2641, magnitude: 1.98, distanceLightYears: 433),
                StarEntry(id: "umi_yildun", name: "Yildun", spanishName: "Yildun", raHours: 17.5369, decDeg: 86.5864, magnitude: 4.35, distanceLightYears: 172),
                StarEntry(id: "umi_eps", name: "Epsilon UMi", spanishName: "Épsilon UMi", raHours: 16.7662, decDeg: 82.0373, magnitude: 4.23, distanceLightYears: 303),
                StarEntry(id: "umi_zeta", name: "Zeta UMi", spanishName: "Zeta UMi", raHours: 15.7343, decDeg: 77.7945, magnitude: 4.32, distanceLightYears: 380),
                StarEntry(id: "umi_eta", name: "Eta UMi", spanishName: "Eta UMi", raHours: 16.2918, decDeg: 75.7553, magnitude: 4.95, distanceLightYears: 97),
                StarEntry(id: "umi_pherkad", name: "Pherkad", spanishName: "Pherkad", raHours: 15.3455, decDeg: 71.8340, magnitude: 3.05, distanceLightYears: 487),
                StarEntry(id: "umi_kochab", name: "Kochab", spanishName: "Kochab", raHours: 14.8451, decDeg: 74.1555, magnitude: 2.08, distanceLightYears: 131)
            ],
            segments: [
                ConstellationSegment(fromId: "umi_polaris", toId: "umi_yildun"),
                ConstellationSegment(fromId: "umi_yildun", toId: "umi_eps"),
                ConstellationSegment(fromId: "umi_eps", toId: "umi_zeta"),
                ConstellationSegment(fromId: "umi_zeta", toId: "umi_kochab"),
                ConstellationSegment(fromId: "umi_kochab", toId: "umi_pherkad"),
                ConstellationSegment(fromId: "umi_pherkad", toId: "umi_eta"),
                ConstellationSegment(fromId: "umi_eta", toId: "umi_zeta")
            ]
        ),

        // 4. Casiopea
        ConstellationEntry(
            id: "cassiopeia",
            name: "Cassiopeia",
            spanishName: "Casiopea",
            centerRAHours: 1.0,
            centerDecDeg: 60.0,
            distanceLightYears: 228,
            stars: [
                StarEntry(id: "cas_caph", name: "Caph", spanishName: "Caph", raHours: 0.1529, decDeg: 59.1498, magnitude: 2.27, distanceLightYears: 54),
                StarEntry(id: "cas_schedar", name: "Schedar", spanishName: "Schedar", raHours: 0.6751, decDeg: 56.5373, magnitude: 2.23, distanceLightYears: 228),
                StarEntry(id: "cas_navi", name: "Gamma Cas", spanishName: "Navi", raHours: 0.9451, decDeg: 60.7167, magnitude: 2.47, distanceLightYears: 550),
                StarEntry(id: "cas_ruchbah", name: "Ruchbah", spanishName: "Ruchbah", raHours: 1.4303, decDeg: 60.2353, magnitude: 2.68, distanceLightYears: 99),
                StarEntry(id: "cas_segin", name: "Segin", spanishName: "Segin", raHours: 1.9066, decDeg: 63.6701, magnitude: 3.37, distanceLightYears: 410)
            ],
            segments: [
                ConstellationSegment(fromId: "cas_caph", toId: "cas_schedar"),
                ConstellationSegment(fromId: "cas_schedar", toId: "cas_navi"),
                ConstellationSegment(fromId: "cas_navi", toId: "cas_ruchbah"),
                ConstellationSegment(fromId: "cas_ruchbah", toId: "cas_segin")
            ]
        ),

        // 5. Cisne
        ConstellationEntry(
            id: "cygnus",
            name: "Cygnus",
            spanishName: "Cisne",
            centerRAHours: 20.35,
            centerDecDeg: 40.0,
            distanceLightYears: 2615,
            stars: [
                StarEntry(id: "cyg_deneb", name: "Deneb", spanishName: "Deneb", raHours: 20.6905, decDeg: 45.2803, magnitude: 1.25, distanceLightYears: 2615),
                StarEntry(id: "cyg_sadr", name: "Sadr", spanishName: "Sadr", raHours: 20.3705, decDeg: 40.2567, magnitude: 2.20, distanceLightYears: 1800),
                StarEntry(id: "cyg_albireo", name: "Albireo", spanishName: "Albireo", raHours: 19.5126, decDeg: 27.9597, magnitude: 3.08, distanceLightYears: 430),
                StarEntry(id: "cyg_gienah", name: "Gienah", spanishName: "Gienah", raHours: 20.7702, decDeg: 33.9703, magnitude: 2.46, distanceLightYears: 73),
                StarEntry(id: "cyg_delta", name: "Fawaris", spanishName: "Fawaris", raHours: 19.7496, decDeg: 45.1308, magnitude: 2.87, distanceLightYears: 165)
            ],
            segments: [
                ConstellationSegment(fromId: "cyg_deneb", toId: "cyg_sadr"),
                ConstellationSegment(fromId: "cyg_sadr", toId: "cyg_albireo"),
                ConstellationSegment(fromId: "cyg_delta", toId: "cyg_sadr"),
                ConstellationSegment(fromId: "cyg_sadr", toId: "cyg_gienah")
            ]
        ),

        // 6. Lira
        ConstellationEntry(
            id: "lyra",
            name: "Lyra",
            spanishName: "Lira",
            centerRAHours: 18.85,
            centerDecDeg: 36.5,
            distanceLightYears: 25,
            stars: [
                StarEntry(id: "lyr_vega", name: "Vega", spanishName: "Vega", raHours: 18.6156, decDeg: 38.7837, magnitude: 0.03, distanceLightYears: 25),
                StarEntry(id: "lyr_eps", name: "Epsilon Lyrae", spanishName: "Épsilon Lyr", raHours: 18.7389, decDeg: 39.6700, magnitude: 4.67, distanceLightYears: 162),
                StarEntry(id: "lyr_zeta", name: "Zeta Lyrae", spanishName: "Zeta Lyr", raHours: 18.7462, decDeg: 37.6051, magnitude: 4.36, distanceLightYears: 152),
                StarEntry(id: "lyr_delta", name: "Delta2 Lyrae", spanishName: "Delta Lyr", raHours: 18.9084, decDeg: 36.8986, magnitude: 4.22, distanceLightYears: 900),
                StarEntry(id: "lyr_sulafat", name: "Sulafat", spanishName: "Sulafat", raHours: 18.9824, decDeg: 32.6896, magnitude: 3.24, distanceLightYears: 620),
                StarEntry(id: "lyr_sheliak", name: "Sheliak", spanishName: "Sheliak", raHours: 18.8347, decDeg: 33.3627, magnitude: 3.52, distanceLightYears: 960)
            ],
            segments: [
                ConstellationSegment(fromId: "lyr_vega", toId: "lyr_eps"),
                ConstellationSegment(fromId: "lyr_vega", toId: "lyr_zeta"),
                ConstellationSegment(fromId: "lyr_eps", toId: "lyr_zeta"),
                ConstellationSegment(fromId: "lyr_zeta", toId: "lyr_delta"),
                ConstellationSegment(fromId: "lyr_delta", toId: "lyr_sulafat"),
                ConstellationSegment(fromId: "lyr_sulafat", toId: "lyr_sheliak"),
                ConstellationSegment(fromId: "lyr_sheliak", toId: "lyr_zeta")
            ]
        ),

        // 7. Águila
        ConstellationEntry(
            id: "aquila",
            name: "Aquila",
            spanishName: "Águila",
            centerRAHours: 19.75,
            centerDecDeg: 5.0,
            distanceLightYears: 17,
            stars: [
                StarEntry(id: "aql_altair", name: "Altair", spanishName: "Altair", raHours: 19.8464, decDeg: 8.8683, magnitude: 0.77, distanceLightYears: 17),
                StarEntry(id: "aql_tarazed", name: "Tarazed", spanishName: "Tarazed", raHours: 19.7710, decDeg: 10.6133, magnitude: 2.72, distanceLightYears: 395),
                StarEntry(id: "aql_alshain", name: "Alshain", spanishName: "Alshain", raHours: 19.9219, decDeg: 6.4068, magnitude: 3.71, distanceLightYears: 45),
                StarEntry(id: "aql_zeta", name: "Okab", spanishName: "Okab", raHours: 19.0902, decDeg: 13.8635, magnitude: 2.99, distanceLightYears: 83),
                StarEntry(id: "aql_delta", name: "Delta Aql", spanishName: "Delta Aql", raHours: 19.4249, decDeg: 3.1148, magnitude: 3.36, distanceLightYears: 51),
                StarEntry(id: "aql_theta", name: "Theta Aql", spanishName: "Theta Aql", raHours: 20.1884, decDeg: -0.8215, magnitude: 3.23, distanceLightYears: 287),
                StarEntry(id: "aql_lambda", name: "Althalimain", spanishName: "Lambda Aql", raHours: 19.1042, decDeg: -4.8825, magnitude: 3.43, distanceLightYears: 125)
            ],
            segments: [
                ConstellationSegment(fromId: "aql_tarazed", toId: "aql_altair"),
                ConstellationSegment(fromId: "aql_altair", toId: "aql_alshain"),
                ConstellationSegment(fromId: "aql_tarazed", toId: "aql_zeta"),
                ConstellationSegment(fromId: "aql_zeta", toId: "aql_delta"),
                ConstellationSegment(fromId: "aql_delta", toId: "aql_alshain"),
                ConstellationSegment(fromId: "aql_delta", toId: "aql_lambda"),
                ConstellationSegment(fromId: "aql_alshain", toId: "aql_theta")
            ]
        ),

        // 8. Escorpio
        ConstellationEntry(
            id: "scorpius",
            name: "Scorpius",
            spanishName: "Escorpio",
            centerRAHours: 16.85,
            centerDecDeg: -30.0,
            distanceLightYears: 550,
            stars: [
                StarEntry(id: "sco_graffias", name: "Graffias", spanishName: "Graffias", raHours: 16.0906, decDeg: -19.8055, magnitude: 2.62, distanceLightYears: 404),
                StarEntry(id: "sco_dschubba", name: "Dschubba", spanishName: "Dschubba", raHours: 16.0056, decDeg: -22.6217, magnitude: 2.32, distanceLightYears: 444),
                StarEntry(id: "sco_pi", name: "Pi Scorpii", spanishName: "Pi Sco", raHours: 15.9809, decDeg: -26.1141, magnitude: 2.89, distanceLightYears: 590),
                StarEntry(id: "sco_antares", name: "Antares", spanishName: "Antares", raHours: 16.4901, decDeg: -26.4320, magnitude: 0.96, distanceLightYears: 550),
                StarEntry(id: "sco_tau", name: "Paikauhale", spanishName: "Tau Sco", raHours: 16.5982, decDeg: -28.2160, magnitude: 2.82, distanceLightYears: 470),
                StarEntry(id: "sco_epsilon", name: "Larawag", spanishName: "Épsilon Sco", raHours: 16.8361, decDeg: -34.2932, magnitude: 2.29, distanceLightYears: 64),
                StarEntry(id: "sco_sargas", name: "Sargas", spanishName: "Sargas", raHours: 17.6220, decDeg: -42.9978, magnitude: 1.87, distanceLightYears: 300),
                StarEntry(id: "sco_shaula", name: "Shaula", spanishName: "Shaula", raHours: 17.5601, decDeg: -37.1038, magnitude: 1.63, distanceLightYears: 570)
            ],
            segments: [
                ConstellationSegment(fromId: "sco_graffias", toId: "sco_dschubba"),
                ConstellationSegment(fromId: "sco_dschubba", toId: "sco_pi"),
                ConstellationSegment(fromId: "sco_dschubba", toId: "sco_antares"),
                ConstellationSegment(fromId: "sco_antares", toId: "sco_tau"),
                ConstellationSegment(fromId: "sco_tau", toId: "sco_epsilon"),
                ConstellationSegment(fromId: "sco_epsilon", toId: "sco_sargas"),
                ConstellationSegment(fromId: "sco_sargas", toId: "sco_shaula")
            ]
        ),

        // 9. Leo
        ConstellationEntry(
            id: "leo",
            name: "Leo",
            spanishName: "Leo",
            centerRAHours: 10.65,
            centerDecDeg: 17.0,
            distanceLightYears: 79,
            stars: [
                StarEntry(id: "leo_regulus", name: "Regulus", spanishName: "Régulo", raHours: 10.1395, decDeg: 11.9672, magnitude: 1.35, distanceLightYears: 79),
                StarEntry(id: "leo_eta", name: "Eta Leonis", spanishName: "Eta Leo", raHours: 10.1223, decDeg: 16.7627, magnitude: 3.52, distanceLightYears: 1270),
                StarEntry(id: "leo_algieba", name: "Algieba", spanishName: "Algieba", raHours: 10.3329, decDeg: 19.8415, magnitude: 2.08, distanceLightYears: 130),
                StarEntry(id: "leo_adhafera", name: "Adhafera", spanishName: "Adhafera", raHours: 10.2782, decDeg: 23.4173, magnitude: 3.44, distanceLightYears: 274),
                StarEntry(id: "leo_rasalas", name: "Rasalas", spanishName: "Rasalas", raHours: 9.8794, decDeg: 26.0070, magnitude: 3.88, distanceLightYears: 124),
                StarEntry(id: "leo_zosma", name: "Zosma", spanishName: "Zosma", raHours: 11.2351, decDeg: 20.5237, magnitude: 2.56, distanceLightYears: 58),
                StarEntry(id: "leo_chertan", name: "Chertan", spanishName: "Chertan", raHours: 11.2373, decDeg: 15.4296, magnitude: 3.33, distanceLightYears: 165),
                StarEntry(id: "leo_denebola", name: "Denebola", spanishName: "Denébola", raHours: 11.8177, decDeg: 14.5721, magnitude: 2.14, distanceLightYears: 36)
            ],
            segments: [
                ConstellationSegment(fromId: "leo_regulus", toId: "leo_eta"),
                ConstellationSegment(fromId: "leo_eta", toId: "leo_algieba"),
                ConstellationSegment(fromId: "leo_algieba", toId: "leo_adhafera"),
                ConstellationSegment(fromId: "leo_adhafera", toId: "leo_rasalas"),
                ConstellationSegment(fromId: "leo_algieba", toId: "leo_zosma"),
                ConstellationSegment(fromId: "leo_zosma", toId: "leo_denebola"),
                ConstellationSegment(fromId: "leo_denebola", toId: "leo_chertan"),
                ConstellationSegment(fromId: "leo_chertan", toId: "leo_regulus"),
                ConstellationSegment(fromId: "leo_zosma", toId: "leo_chertan")
            ]
        ),

        // 10. Tauro
        ConstellationEntry(
            id: "taurus",
            name: "Taurus",
            spanishName: "Tauro",
            centerRAHours: 4.70,
            centerDecDeg: 18.0,
            distanceLightYears: 65,
            stars: [
                StarEntry(id: "tau_aldebaran", name: "Aldebaran", spanishName: "Aldebarán", raHours: 4.5987, decDeg: 16.5093, magnitude: 0.86, distanceLightYears: 65),
                StarEntry(id: "tau_elnath", name: "Elnath", spanishName: "Elnath", raHours: 5.4382, decDeg: 28.6074, magnitude: 1.65, distanceLightYears: 134),
                StarEntry(id: "tau_zeta", name: "Tianguan", spanishName: "Zeta Tau", raHours: 5.6274, decDeg: 21.1425, magnitude: 3.00, distanceLightYears: 440),
                StarEntry(id: "tau_ain", name: "Ain", spanishName: "Ain", raHours: 4.4769, decDeg: 19.1804, magnitude: 3.53, distanceLightYears: 147),
                StarEntry(id: "tau_hyadum1", name: "Hyadum I", spanishName: "Gamma Tau", raHours: 4.3299, decDeg: 15.6276, magnitude: 3.65, distanceLightYears: 154),
                StarEntry(id: "tau_alcyone", name: "Alcyone", spanishName: "Alcíone", raHours: 3.7914, decDeg: 24.1051, magnitude: 2.87, distanceLightYears: 440)
            ],
            segments: [
                ConstellationSegment(fromId: "tau_elnath", toId: "tau_ain"),
                ConstellationSegment(fromId: "tau_ain", toId: "tau_hyadum1"),
                ConstellationSegment(fromId: "tau_hyadum1", toId: "tau_aldebaran"),
                ConstellationSegment(fromId: "tau_aldebaran", toId: "tau_zeta"),
                ConstellationSegment(fromId: "tau_ain", toId: "tau_alcyone")
            ]
        ),

        // 11. Géminis
        ConstellationEntry(
            id: "gemini",
            name: "Gemini",
            spanishName: "Géminis",
            centerRAHours: 7.15,
            centerDecDeg: 23.0,
            distanceLightYears: 51,
            stars: [
                StarEntry(id: "gem_castor", name: "Castor", spanishName: "Cástor", raHours: 7.5767, decDeg: 31.8883, magnitude: 1.58, distanceLightYears: 51),
                StarEntry(id: "gem_pollux", name: "Pollux", spanishName: "Pólux", raHours: 7.7553, decDeg: 28.0262, magnitude: 1.14, distanceLightYears: 34),
                StarEntry(id: "gem_alhena", name: "Alhena", spanishName: "Alhena", raHours: 6.6285, decDeg: 16.3993, magnitude: 1.93, distanceLightYears: 109),
                StarEntry(id: "gem_wasat", name: "Wasat", spanishName: "Wasat", raHours: 7.3352, decDeg: 21.9823, magnitude: 3.53, distanceLightYears: 60),
                StarEntry(id: "gem_mebsuta", name: "Mebsuta", spanishName: "Mebsuta", raHours: 6.7322, decDeg: 25.1311, magnitude: 2.98, distanceLightYears: 840),
                StarEntry(id: "gem_tejat", name: "Tejat", spanishName: "Tejat", raHours: 6.3827, decDeg: 22.5136, magnitude: 2.88, distanceLightYears: 232)
            ],
            segments: [
                ConstellationSegment(fromId: "gem_castor", toId: "gem_pollux"),
                ConstellationSegment(fromId: "gem_castor", toId: "gem_mebsuta"),
                ConstellationSegment(fromId: "gem_mebsuta", toId: "gem_tejat"),
                ConstellationSegment(fromId: "gem_pollux", toId: "gem_wasat"),
                ConstellationSegment(fromId: "gem_wasat", toId: "gem_alhena"),
                ConstellationSegment(fromId: "gem_mebsuta", toId: "gem_wasat")
            ]
        ),

        // 12. Perseo
        ConstellationEntry(
            id: "perseus",
            name: "Perseus",
            spanishName: "Perseo",
            centerRAHours: 3.35,
            centerDecDeg: 45.0,
            distanceLightYears: 510,
            stars: [
                StarEntry(id: "per_mirfak", name: "Mirfak", spanishName: "Mirfak", raHours: 3.4054, decDeg: 49.8612, magnitude: 1.79, distanceLightYears: 510),
                StarEntry(id: "per_algol", name: "Algol", spanishName: "Algol", raHours: 3.1361, decDeg: 40.9556, magnitude: 2.12, distanceLightYears: 90),
                StarEntry(id: "per_zeta", name: "Atik", spanishName: "Zeta Per", raHours: 3.9023, decDeg: 31.8836, magnitude: 2.85, distanceLightYears: 750),
                StarEntry(id: "per_epsilon", name: "Epsilon Per", spanishName: "Épsilon Per", raHours: 3.9643, decDeg: 40.0102, magnitude: 2.89, distanceLightYears: 640),
                StarEntry(id: "per_delta", name: "Delta Per", spanishName: "Delta Per", raHours: 3.7155, decDeg: 47.7875, magnitude: 3.01, distanceLightYears: 520),
                StarEntry(id: "per_eta", name: "Miram", spanishName: "Eta Per", raHours: 2.8447, decDeg: 55.8955, magnitude: 3.76, distanceLightYears: 880)
            ],
            segments: [
                ConstellationSegment(fromId: "per_eta", toId: "per_mirfak"),
                ConstellationSegment(fromId: "per_mirfak", toId: "per_delta"),
                ConstellationSegment(fromId: "per_delta", toId: "per_epsilon"),
                ConstellationSegment(fromId: "per_epsilon", toId: "per_zeta"),
                ConstellationSegment(fromId: "per_mirfak", toId: "per_algol")
            ]
        ),

        // 13. Pegaso
        ConstellationEntry(
            id: "pegasus",
            name: "Pegasus",
            spanishName: "Pegaso",
            centerRAHours: 22.8,
            centerDecDeg: 20.0,
            distanceLightYears: 133,
            stars: [
                StarEntry(id: "peg_markab", name: "Markab", spanishName: "Markab", raHours: 23.0793, decDeg: 15.2053, magnitude: 2.49, distanceLightYears: 133),
                StarEntry(id: "peg_scheat", name: "Scheat", spanishName: "Scheat", raHours: 23.0629, decDeg: 28.0828, magnitude: 2.42, distanceLightYears: 196),
                StarEntry(id: "peg_algenib", name: "Algenib", spanishName: "Algenib", raHours: 0.2206, decDeg: 15.1836, magnitude: 2.84, distanceLightYears: 390),
                StarEntry(id: "peg_alpheratz", name: "Alpheratz", spanishName: "Alpheratz", raHours: 0.1398, decDeg: 29.0904, magnitude: 2.06, distanceLightYears: 97),
                StarEntry(id: "peg_enif", name: "Enif", spanishName: "Enif", raHours: 21.7364, decDeg: 9.8750, magnitude: 2.38, distanceLightYears: 690),
                StarEntry(id: "peg_homam", name: "Homam", spanishName: "Homam", raHours: 22.6911, decDeg: 10.8314, magnitude: 3.41, distanceLightYears: 204)
            ],
            segments: [
                ConstellationSegment(fromId: "peg_markab", toId: "peg_scheat"),
                ConstellationSegment(fromId: "peg_scheat", toId: "peg_alpheratz"),
                ConstellationSegment(fromId: "peg_alpheratz", toId: "peg_algenib"),
                ConstellationSegment(fromId: "peg_algenib", toId: "peg_markab"),
                ConstellationSegment(fromId: "peg_markab", toId: "peg_homam"),
                ConstellationSegment(fromId: "peg_homam", toId: "peg_enif")
            ]
        ),

        // 14. Andrómeda
        ConstellationEntry(
            id: "andromeda",
            name: "Andromeda",
            spanishName: "Andrómeda",
            centerRAHours: 1.0,
            centerDecDeg: 37.0,
            distanceLightYears: 197,
            stars: [
                StarEntry(id: "and_alpheratz", name: "Alpheratz", spanishName: "Alpheratz", raHours: 0.1398, decDeg: 29.0904, magnitude: 2.06, distanceLightYears: 97),
                StarEntry(id: "and_delta", name: "Delta And", spanishName: "Delta And", raHours: 0.6555, decDeg: 30.8610, magnitude: 3.27, distanceLightYears: 106),
                StarEntry(id: "and_mirach", name: "Mirach", spanishName: "Mirach", raHours: 1.1622, decDeg: 35.6206, magnitude: 2.05, distanceLightYears: 197),
                StarEntry(id: "and_almach", name: "Almach", spanishName: "Almach", raHours: 2.0650, decDeg: 42.3297, magnitude: 2.10, distanceLightYears: 355),
                StarEntry(id: "and_mu", name: "Mu And", spanishName: "Mu And", raHours: 0.9461, decDeg: 38.4993, magnitude: 3.87, distanceLightYears: 136)
            ],
            segments: [
                ConstellationSegment(fromId: "and_alpheratz", toId: "and_delta"),
                ConstellationSegment(fromId: "and_delta", toId: "and_mirach"),
                ConstellationSegment(fromId: "and_mirach", toId: "and_almach"),
                ConstellationSegment(fromId: "and_mirach", toId: "and_mu")
            ]
        ),

        // 15. Can Mayor
        ConstellationEntry(
            id: "canis_major",
            name: "Canis Major",
            spanishName: "Can Mayor",
            centerRAHours: 6.8,
            centerDecDeg: -22.0,
            distanceLightYears: 8.6,
            stars: [
                StarEntry(id: "cma_sirius", name: "Sirius", spanishName: "Sirio", raHours: 6.7525, decDeg: -16.7161, magnitude: -1.46, distanceLightYears: 8.6),
                StarEntry(id: "cma_mirzam", name: "Mirzam", spanishName: "Mirzam", raHours: 6.3783, decDeg: -17.9559, magnitude: 1.98, distanceLightYears: 490),
                StarEntry(id: "cma_muliphein", name: "Muliphein", spanishName: "Muliphein", raHours: 7.0628, decDeg: -15.6333, magnitude: 4.12, distanceLightYears: 440),
                StarEntry(id: "cma_wezen", name: "Wezen", spanishName: "Wezen", raHours: 7.1399, decDeg: -26.3932, magnitude: 1.83, distanceLightYears: 1600),
                StarEntry(id: "cma_adhara", name: "Adhara", spanishName: "Adhara", raHours: 6.9771, decDeg: -28.9721, magnitude: 1.50, distanceLightYears: 430),
                StarEntry(id: "cma_aludra", name: "Aludra", spanishName: "Aludra", raHours: 7.4015, decDeg: -29.3031, magnitude: 2.45, distanceLightYears: 2000)
            ],
            segments: [
                ConstellationSegment(fromId: "cma_mirzam", toId: "cma_sirius"),
                ConstellationSegment(fromId: "cma_sirius", toId: "cma_muliphein"),
                ConstellationSegment(fromId: "cma_sirius", toId: "cma_wezen"),
                ConstellationSegment(fromId: "cma_wezen", toId: "cma_adhara"),
                ConstellationSegment(fromId: "cma_wezen", toId: "cma_aludra")
            ]
        ),

        // 16. Cruz del Sur
        ConstellationEntry(
            id: "crux",
            name: "Crux",
            spanishName: "Cruz del Sur",
            centerRAHours: 12.45,
            centerDecDeg: -60.0,
            distanceLightYears: 320,
            stars: [
                StarEntry(id: "cru_acrux", name: "Acrux", spanishName: "Acrux", raHours: 12.4433, decDeg: -63.0991, magnitude: 0.76, distanceLightYears: 320),
                StarEntry(id: "cru_mimosa", name: "Mimosa", spanishName: "Mimosa", raHours: 12.7953, decDeg: -59.6888, magnitude: 1.25, distanceLightYears: 280),
                StarEntry(id: "cru_gacrux", name: "Gacrux", spanishName: "Gacrux", raHours: 12.5194, decDeg: -57.1132, magnitude: 1.64, distanceLightYears: 89),
                StarEntry(id: "cru_imai", name: "Imai", spanishName: "Delta Cru", raHours: 12.2524, decDeg: -58.7489, magnitude: 2.79, distanceLightYears: 345)
            ],
            segments: [
                ConstellationSegment(fromId: "cru_acrux", toId: "cru_gacrux"),
                ConstellationSegment(fromId: "cru_imai", toId: "cru_mimosa")
            ]
        ),

        // 17. Boyero
        ConstellationEntry(
            id: "bootes",
            name: "Boötes",
            spanishName: "Boyero",
            centerRAHours: 14.6,
            centerDecDeg: 30.0,
            distanceLightYears: 37,
            stars: [
                StarEntry(id: "boo_arcturus", name: "Arcturus", spanishName: "Arturo", raHours: 14.2610, decDeg: 19.1824, magnitude: -0.05, distanceLightYears: 37),
                StarEntry(id: "boo_izar", name: "Izar", spanishName: "Izar", raHours: 14.7498, decDeg: 27.0742, magnitude: 2.35, distanceLightYears: 203),
                StarEntry(id: "boo_seginus", name: "Seginus", spanishName: "Seginus", raHours: 14.5346, decDeg: 38.3083, magnitude: 3.04, distanceLightYears: 87),
                StarEntry(id: "boo_nekkar", name: "Nekkar", spanishName: "Nekkar", raHours: 15.0323, decDeg: 40.3906, magnitude: 3.49, distanceLightYears: 225),
                StarEntry(id: "boo_delta", name: "Delta Boo", spanishName: "Delta Boo", raHours: 15.2586, decDeg: 33.3148, magnitude: 3.48, distanceLightYears: 122),
                StarEntry(id: "boo_muphrid", name: "Muphrid", spanishName: "Muphrid", raHours: 13.9114, decDeg: 18.3977, magnitude: 2.68, distanceLightYears: 37)
            ],
            segments: [
                ConstellationSegment(fromId: "boo_muphrid", toId: "boo_arcturus"),
                ConstellationSegment(fromId: "boo_arcturus", toId: "boo_izar"),
                ConstellationSegment(fromId: "boo_izar", toId: "boo_delta"),
                ConstellationSegment(fromId: "boo_delta", toId: "boo_nekkar"),
                ConstellationSegment(fromId: "boo_nekkar", toId: "boo_seginus"),
                ConstellationSegment(fromId: "boo_seginus", toId: "boo_arcturus")
            ]
        ),

        // 18. Virgo
        ConstellationEntry(
            id: "virgo",
            name: "Virgo",
            spanishName: "Virgo",
            centerRAHours: 13.2,
            centerDecDeg: -3.0,
            distanceLightYears: 250,
            stars: [
                StarEntry(id: "vir_spica", name: "Spica", spanishName: "Espiga", raHours: 13.4199, decDeg: -11.1613, magnitude: 0.97, distanceLightYears: 250),
                StarEntry(id: "vir_porrima", name: "Porrima", spanishName: "Porrima", raHours: 12.6943, decDeg: -1.4494, magnitude: 2.74, distanceLightYears: 38),
                StarEntry(id: "vir_vindemiatrix", name: "Vindemiatrix", spanishName: "Vindemiatrix", raHours: 13.0363, decDeg: 10.9591, magnitude: 2.83, distanceLightYears: 110),
                StarEntry(id: "vir_auva", name: "Minelauva", spanishName: "Auva", raHours: 12.9267, decDeg: 3.3975, magnitude: 3.38, distanceLightYears: 198),
                StarEntry(id: "vir_zaniah", name: "Zaniah", spanishName: "Zaniah", raHours: 12.3318, decDeg: -0.6668, magnitude: 3.89, distanceLightYears: 250),
                StarEntry(id: "vir_heze", name: "Heze", spanishName: "Heze", raHours: 13.5782, decDeg: -0.5958, magnitude: 3.37, distanceLightYears: 74)
            ],
            segments: [
                ConstellationSegment(fromId: "vir_zaniah", toId: "vir_porrima"),
                ConstellationSegment(fromId: "vir_porrima", toId: "vir_auva"),
                ConstellationSegment(fromId: "vir_auva", toId: "vir_vindemiatrix"),
                ConstellationSegment(fromId: "vir_auva", toId: "vir_heze"),
                ConstellationSegment(fromId: "vir_heze", toId: "vir_spica"),
                ConstellationSegment(fromId: "vir_porrima", toId: "vir_spica")
            ]
        ),

        // 19. Sagitario
        ConstellationEntry(
            id: "sagittarius",
            name: "Sagittarius",
            spanishName: "Sagitario",
            centerRAHours: 18.85,
            centerDecDeg: -28.0,
            distanceLightYears: 143,
            stars: [
                StarEntry(id: "sgr_kaus_australis", name: "Kaus Australis", spanishName: "Kaus Australis", raHours: 18.4029, decDeg: -34.3846, magnitude: 1.85, distanceLightYears: 143),
                StarEntry(id: "sgr_nunki", name: "Nunki", spanishName: "Nunki", raHours: 18.9211, decDeg: -26.2967, magnitude: 2.05, distanceLightYears: 228),
                StarEntry(id: "sgr_ascella", name: "Ascella", spanishName: "Ascella", raHours: 19.0435, decDeg: -29.8801, magnitude: 2.59, distanceLightYears: 89),
                StarEntry(id: "sgr_kaus_media", name: "Kaus Media", spanishName: "Kaus Media", raHours: 18.3499, decDeg: -29.8281, magnitude: 2.70, distanceLightYears: 348),
                StarEntry(id: "sgr_kaus_borealis", name: "Kaus Borealis", spanishName: "Kaus Borealis", raHours: 18.4660, decDeg: -25.4217, magnitude: 2.81, distanceLightYears: 78),
                StarEntry(id: "sgr_alnasl", name: "Alnasl", spanishName: "Alnasl", raHours: 18.0968, decDeg: -30.4241, magnitude: 2.99, distanceLightYears: 97),
                StarEntry(id: "sgr_phi", name: "Phi Sgr", spanishName: "Phi Sgr", raHours: 18.7609, decDeg: -26.9908, magnitude: 3.17, distanceLightYears: 239)
            ],
            segments: [
                ConstellationSegment(fromId: "sgr_alnasl", toId: "sgr_kaus_media"),
                ConstellationSegment(fromId: "sgr_kaus_media", toId: "sgr_kaus_australis"),
                ConstellationSegment(fromId: "sgr_kaus_media", toId: "sgr_kaus_borealis"),
                ConstellationSegment(fromId: "sgr_kaus_borealis", toId: "sgr_phi"),
                ConstellationSegment(fromId: "sgr_phi", toId: "sgr_nunki"),
                ConstellationSegment(fromId: "sgr_nunki", toId: "sgr_ascella"),
                ConstellationSegment(fromId: "sgr_ascella", toId: "sgr_kaus_australis")
            ]
        ),

        // 20. Auriga
        ConstellationEntry(
            id: "auriga",
            name: "Auriga",
            spanishName: "Auriga",
            centerRAHours: 5.55,
            centerDecDeg: 40.0,
            distanceLightYears: 43,
            stars: [
                StarEntry(id: "aur_capella", name: "Capella", spanishName: "Capella", raHours: 5.2782, decDeg: 45.9980, magnitude: 0.08, distanceLightYears: 43),
                StarEntry(id: "aur_menkalinan", name: "Menkalinan", spanishName: "Menkalinan", raHours: 5.9921, decDeg: 44.9474, magnitude: 1.90, distanceLightYears: 81),
                StarEntry(id: "aur_mahasim", name: "Mahasim", spanishName: "Theta Aur", raHours: 5.9954, decDeg: 37.2126, magnitude: 2.62, distanceLightYears: 166),
                StarEntry(id: "aur_hassaleh", name: "Hassaleh", spanishName: "Iota Aur", raHours: 4.9499, decDeg: 33.1661, magnitude: 2.69, distanceLightYears: 490),
                StarEntry(id: "aur_elnath", name: "Elnath", spanishName: "Elnath", raHours: 5.4382, decDeg: 28.6074, magnitude: 1.65, distanceLightYears: 134)
            ],
            segments: [
                ConstellationSegment(fromId: "aur_capella", toId: "aur_menkalinan"),
                ConstellationSegment(fromId: "aur_menkalinan", toId: "aur_mahasim"),
                ConstellationSegment(fromId: "aur_mahasim", toId: "aur_elnath"),
                ConstellationSegment(fromId: "aur_elnath", toId: "aur_hassaleh"),
                ConstellationSegment(fromId: "aur_hassaleh", toId: "aur_capella")
            ]
        )
    ]

    public static let constellations: [ConstellationEntry] = all

    public static func constellation(withId id: String) -> ConstellationEntry? {
        all.first { $0.id == id }
    }

    public static func search(_ query: String) -> [ConstellationEntry] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return all }
        return all.filter {
            $0.spanishName.localizedCaseInsensitiveContains(trimmed)
                || $0.name.localizedCaseInsensitiveContains(trimmed)
        }
    }
}
