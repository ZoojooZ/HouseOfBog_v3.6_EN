import Foundation

struct BogImage: Identifiable {
    let id: Int
    let assetName: String
    let title: String
}

let allBogs: [BogImage] = [
    // MARK: - Level 1 (0-23)
    BogImage(id: 0,  assetName: "i_0",  title: "Your New Condo"),
    BogImage(id: 1,  assetName: "i_1",  title: "View"),
    BogImage(id: 2,  assetName: "i_2",  title: "Together"),
    BogImage(id: 3,  assetName: "i_3",  title: "The Mosaic Path"),
    BogImage(id: 4,  assetName: "i_4",  title: "The Terracotta Mosaic Path"),
    BogImage(id: 5,  assetName: "i_5",  title: "The Fall Of The House Of Bog"),
    BogImage(id: 6,  assetName: "i_6",  title: "The Elton Pianoforte Suite"),
    BogImage(id: 7,  assetName: "i_7",  title: "The Discreet Charm Of The Bourgeoisie"),
    BogImage(id: 8,  assetName: "i_8",  title: "Humidity"),
    BogImage(id: 9,  assetName: "i_9",  title: "Shopping Therapy"),
    BogImage(id: 10, assetName: "i_10", title: "The Convenience Store"),
    BogImage(id: 11, assetName: "i_11", title: "Seat E-5"),
    BogImage(id: 12, assetName: "i_12", title: "B Is For Bog"),
    BogImage(id: 13, assetName: "i_13", title: "Home is Where the Heart is"),
    BogImage(id: 14, assetName: "i_14", title: "Build Your Dreamhouse"),
    BogImage(id: 15, assetName: "i_15", title: "Concert + Live Feed"),
    BogImage(id: 16, assetName: "i_16", title: "Los Angeles Olympic Athletic Changing Room"),
    BogImage(id: 17, assetName: "i_17", title: "All Work No Play"),
    BogImage(id: 18, assetName: "i_18", title: "Amazing"),
    BogImage(id: 19, assetName: "i_19", title: "Lonely"),
    BogImage(id: 20, assetName: "i_20", title: "Chasteg Zondagre"),
    BogImage(id: 21, assetName: "i_21", title: "Cinema Paradiso"),
    BogImage(id: 22, assetName: "i_22", title: "Class Is In Session"),
    BogImage(id: 23, assetName: "i_23", title: "The Formal Dining Room"),

    // MARK: - Level 2 (24-37)
    BogImage(id: 24, assetName: "i_24", title: "Level Two."),
    BogImage(id: 25, assetName: "i_25", title: "Stairway to Nowhere"),
    BogImage(id: 26, assetName: "i_26", title: "The Workshop"),
    BogImage(id: 27, assetName: "i_27", title: "The Lonely Restroom"),
    BogImage(id: 28, assetName: "i_28", title: "The Bog Shopping Mall"),
    BogImage(id: 29, assetName: "i_29", title: "The Endless Corridor"),
    BogImage(id: 30, assetName: "i_30", title: "The Central Clearance Section"),
    BogImage(id: 31, assetName: "i_31", title: "The Dry Cleaners"),
    BogImage(id: 32, assetName: "i_32", title: "The Final Exhibit"),
    BogImage(id: 33, assetName: "i_33", title: "The Toilet Dungeon"),
    BogImage(id: 34, assetName: "i_34", title: "The Final Recorner"),
    BogImage(id: 35, assetName: "i_35", title: "The Isolation Room"),
    BogImage(id: 36, assetName: "i_36", title: "The Throne Room"),
    BogImage(id: 37, assetName: "i_37", title: "The Toilet Lighthouse"),

    // MARK: - Level 3 (38-49)
    BogImage(id: 38, assetName: "i_38", title: "Level Three."),
    BogImage(id: 39, assetName: "i_39", title: "Civil Protection Pamphlet"),
    BogImage(id: 40, assetName: "i_40", title: "Unknown Coordinates"),
    BogImage(id: 41, assetName: "i_41", title: "Cuatome Checkpoint"),
    BogImage(id: 42, assetName: "i_42", title: "Emergency Exit Map"),
    BogImage(id: 43, assetName: "i_43", title: "Highway 47"),
    BogImage(id: 44, assetName: "i_44", title: "Incident Report 402"),
    BogImage(id: 45, assetName: "i_45", title: "The 14th-Century Anomaly"),
    BogImage(id: 46, assetName: "i_46", title: "The Abyssal Anomaly"),
    BogImage(id: 47, assetName: "i_47", title: "The Apparition"),
    BogImage(id: 48, assetName: "i_48", title: "The Lunar Anomaly"),
    BogImage(id: 49, assetName: "i_49", title: "Track Camera 04"),

    // MARK: - Added later (kept at the end so no existing id ever changes)
    BogImage(id: 50, assetName: "i_50", title: "The Floor Plan"),
    BogImage(id: 51, assetName: "i_51", title: "Outpost Zero"),
    BogImage(id: 52, assetName: "i_52", title: "Outpost Zero, Again"),
    BogImage(id: 53, assetName: "i_53", title: "The Ascetic's Retreat"),
    BogImage(id: 54, assetName: "i_54", title: "The Beacon of Solitude"),
    BogImage(id: 55, assetName: "i_55", title: "The Front"),
    BogImage(id: 56, assetName: "i_56", title: "The Lighthouse"),
    BogImage(id: 57, assetName: "i_57", title: "The UNCLE Front"),
]

let level1Bogs: [BogImage] = Array(allBogs[0..<24]) + allBogs.filter { $0.id == 50 }
let level2Bogs: [BogImage] = Array(allBogs[24..<38]) + allBogs.filter { (51...57).contains($0.id) }
let level3Bogs: [BogImage] = Array(allBogs[38..<50])
