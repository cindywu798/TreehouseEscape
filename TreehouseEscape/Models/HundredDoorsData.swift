import Foundation
import SwiftUI

struct DoorsHotspotRect: Hashable {
    let x: CGFloat
    let y: CGFloat
    let rw: CGFloat
    let rh: CGFloat
}

struct DoorsSceneTemplate {
    let imageName: String
    let roomType: KText
    let clueSpotLabel: KText
    let safeSpotLabel: KText
    let doorLabel: KText
    let toolPos: CGPoint
    let clueRect: DoorsHotspotRect
    let safeRect: DoorsHotspotRect
    let doorRect: DoorsHotspotRect
}

enum DoorsRoomFlow: String, Codable {
    case toolClueSafe      // Find hidden Tool -> inspect Clue Spot -> solve Safe Lockbox -> Key -> Door
    case directMechanism   // Hands-on mechanical puzzle wired right into the room (no tool chore!)
    case clueSynthesis     // Find Tool -> Clue Spot gives Rule/Formula; Safe Spot requires real deduction
    case dualLockCraft     // TWO independent puzzle mechanisms (Spot 1 -> Key Half A, Spot 2 -> Key Half B -> Combine -> Door!)
}

enum DoorsDifficulty: Int, Codable {
    case easy = 1      // Rooms 1–20
    case medium = 2    // Rooms 21–40
    case hard = 3      // Rooms 41–60
    case expert = 4    // Rooms 61–80
    case master = 5    // Rooms 81–100

    var label: KText {
        switch self {
        case .easy:   return KText("★ Easy", "★ 入门")
        case .medium: return KText("★★ Medium", "★★ 进阶")
        case .hard:   return KText("★★★ Hard", "★★★ 困难")
        case .expert: return KText("★★★★ Expert", "★★★★ 专家")
        case .master: return KText("★★★★★ Master", "★★★★★ 大师")
        }
    }

    var badgeHex: String {
        switch self {
        case .easy:   return "2EA86F"
        case .medium: return "3D9EF2"
        case .hard:   return "F08C00"
        case .expert: return "E65A8C"
        case .master: return "8F5CE0"
        }
    }
}

enum DoorsPuzzleKind: String, Codable {
    case digitLock      // 3/4-digit arithmetic or multi-step deduction lock
    case algebraLock    // Visual emoji algebra equations -> dial solved values
    case sequenceLock   // Number sequence pattern predictor -> dial missing term(s)
    case wordLock       // 4- or 5-letter spinning cryptex word padlock from riddle
    case pipeConnect    // 3x3 or 4x4 rotatable pipe/wire circuit (BFS power flow!)
    case gearSync       // 3 or 4 coupled interlocking gears -> align all to ★ 12
    case mazeGrid       // 4x4 or 5x5 obstacle maze (+ mandatory ⭐ Star pickup on Hard+)
    case lightsOut      // Logic-constraint breakers (Tier 1-2) or Coupled Lights-Out (Tier 3-5)
    case colorSequence  // 4/5/6-gem sequence (+ Reverse / Odd-Even twists in Tier 3-5)
    case targetSum      // Precision sum (+ exact piece count constraint in Tier 5)
    case musicNotes     // 4/5/6-note chime melody (+ Reverse Echo twist in Tier 3-5)
    case logicPick      // 3-of-5 or 4-of-6 STEM / math / logic multi-condition filter
    case mirrorGrid     // 3-row Mirror -> 4-row Upside-Down Flip -> 4-row Shift Cipher
}

struct DoorsLogicOption {
    let emoji: String
    let label: KText
    let isCorrect: Bool
}

enum PipeTileKind: Int, Codable {
    case empty = 0      // Decorative block (no connections)
    case straight = 1   // Base rot 0: W-E (left-right); rot 1: N-S
    case corner = 2     // Base rot 0: N-E; rot 1: E-S; rot 2: S-W; rot 3: W-N
    case tee = 3        // Base rot 0: W-N-E; rot 1: N-E-S; rot 2: E-S-W; rot 3: S-W-N
}

struct PipeSpec {
    let gridSize: Int           // 3 or 4
    let types: [PipeTileKind]   // gridSize * gridSize
    let initialRots: [Int]      // scrambled rotations (0..3)
    let solvedRots: [Int]       // verified connected rotations (for Pip Step 3 hint!)
}

struct GearSpec {
    let count: Int              // 3 or 4 gears
    let initial: [Int]          // initial positions 0..3 (goal is all 0 = ★)
    let couplings: [[Int]]      // clicking gear i advances every gear index in couplings[i] by +1 (mod 4)
    let solutionTaps: [Int]     // exact taps to reach all-zero (for Pip Step 3 hint!)
}

struct MazeSpec {
    let size: Int               // 4 or 5
    let startRow: Int
    let startCol: Int
    let goalRow: Int
    let goalCol: Int
    let starRow: Int            // -1 if no star required
    let starCol: Int
    let walls: [Int]            // flat indices r * size + c
    let solutionDirs: String    // readable path cheat for Pip Step 3
}

struct DoorsPuzzleSpec {
    let kind: DoorsPuzzleKind
    let badge: KText
    let prompt: KText           // shown inside puzzle modal (riddle / constraint / equations)
    let clueText: KText         // shown on Clue Spot or rule card
    let answerCheat: KText      // Pip Step 3 exact answer

    // Payloads (only matching kind is populated)
    var digitCode: [Int] = []
    var equations: [String] = []            // algebraLock / sequenceLock display lines
    var wordWheels: [[String]] = []         // wordLock: 4 or 5 rings of 5 letters
    var wordTarget: [Int] = []              // target index in each wheel (1..4)
    var wordAnswer: String = ""
    var pipeSpec: PipeSpec? = nil
    var gearSpec: GearSpec? = nil
    var mazeSpec: MazeSpec? = nil
    var switchCount: Int = 4
    var switchCoupled: Bool = false         // true = Lights-Out (flips i-1, i, i+1 -> goal all ON)
    var switchInitial: [Bool] = []
    var switchTarget: [Bool] = []
    var colorSeq: [Int] = []
    var colorTwist: KText = KText("", "")
    var sumValues: [Int] = []
    var sumTarget: Int = 0
    var sumExactCount: Int = 0              // 0 = any count, >0 = must pick exact count
    var sumUnit: String = "g"
    var noteSeq: [Int] = []
    var noteCount: Int = 5                  // 5 (C-D-E-G-C5) or 6 (C-D-E-F-G-A)
    var logicOptions: [DoorsLogicOption] = []
    var mirrorPool: [String] = []
    var mirrorLeft: [Int] = []              // displayed left icons
    var mirrorTarget: [Int] = []            // required right icons (supports flip/shift!)
    var mirrorModeLabel: KText = KText("", "")
}

struct DoorsLevelDef: Identifiable {
    let id: Int                 // 1...100
    let chapterIndex: Int       // 0...9
    let chapterTitle: KText
    let wingSubtitle: KText     // distinct atmosphere / wing label on revisits
    let tintHex: String         // subtle atmospheric tint (empty for sunny daytime)
    let tintOpacity: Double
    let accentHex: String
    let difficulty: DoorsDifficulty
    let flow: DoorsRoomFlow
    let isBoss: Bool
    let roomTitle: KText
    let template: DoorsSceneTemplate
    let toolEmoji: String
    let toolName: KText
    let primaryPuzzle: DoorsPuzzleSpec      // Safe Spot mechanism (or Boss/Dual Mechanism B -> Key Half B)
    let secondaryPuzzle: DoorsPuzzleSpec?   // Dual-Lock & Boss Mechanism A (in Clue Spot -> Key Half A!)
}

enum HundredDoorsCatalog {
    static let chapterTitles: [KText] = [
        KText("Ch. 1 · Sunny Neighborhood (1–10)", "第 1 章 · 阳光街区初探（1–10）"),
        KText("Ch. 2 · Creative Academy (11–20)", "第 2 章 · 创意学院冒险（11–20）"),
        KText("Ch. 3 · Grand Voyages (21–30)", "第 3 章 · 环球奇遇大厅（21–30）"),
        KText("Ch. 4 · Golden Sunset Wing (31–40)", "第 4 章 · 金色落日秘馆（31–40）"),
        KText("Ch. 5 · Harbor & Rails (41–50)", "第 5 章 · 港湾与列车专线（41–50）"),
        KText("Ch. 6 · Explorer's Vaults (51–60)", "第 6 章 · 探险家密库（51–60）"),
        KText("Ch. 7 · Twilight Science Wing (61–70)", "第 7 章 · 暮光科学机关馆（61–70）"),
        KText("Ch. 8 · Ancient Mystery Hall (71–80)", "第 8 章 · 古文明谜题殿堂（71–80）"),
        KText("Ch. 9 · Starlight Master Wing (81–90)", "第 9 章 · 星光大师密室（81–90）"),
        KText("Ch. 10 · Grandmaster Finale (91–100)", "第 10 章 · 钟楼终极百门（91–100）")
    ]

    static let chapterAccents: [String] = [
        "2EA86F", "3D9EF2", "E57038", "E65A8C", "1FA389",
        "4C7CF3", "8F5CE0", "C86428", "6A4CE0", "D99B00"
    ]

    static let chapterTints: [(String, Double, KText)] = [
        ("", 0.0, KText("Morning Sun", "晨光篇")),
        ("", 0.0, KText("Bright Noon", "晴午篇")),
        ("", 0.0, KText("World Tour", "环游篇")),
        ("FF8C32", 0.11, KText("Sunset Wing", "落日馆")),
        ("2BB3C0", 0.09, KText("Coastal Mist", "海风馆")),
        ("E09A2B", 0.10, KText("Amber Vault", "琥珀库")),
        ("5A4FCF", 0.12, KText("Twilight Wing", "暮光馆")),
        ("B86E2E", 0.11, KText("Ancient Sands", "遗迹馆")),
        ("2D3A8C", 0.15, KText("Starlight Wing", "星夜馆")),
        ("C98A00", 0.12, KText("Grandmaster", "大师殿"))
    ]

    // ALL 30 COMPLETELY UNIQUE DOOR-FACING PIXAR-3D ROOM TEMPLATES
    static let templates: [String: DoorsSceneTemplate] = [
        "bed_w1": DoorsSceneTemplate(
            imageName: "bed_w1", roomType: KText("Sunny Bedroom", "阳光卧室"),
            clueSpotLabel: KText("Window Frame", "窗台机关"), safeSpotLabel: KText("Desk Safe", "床头密码盒"), doorLabel: KText("Bedroom Door", "卧室出口门"),
            toolPos: CGPoint(x: 0.42, y: 0.68),
            clueRect: DoorsHotspotRect(x: 0.245, y: 0.44, rw: 0.24, rh: 0.48),
            safeRect: DoorsHotspotRect(x: 0.50, y: 0.77, rw: 0.20, rh: 0.22),
            doorRect: DoorsHotspotRect(x: 0.785, y: 0.51, rw: 0.21, rh: 0.66)
        ),
        "cls_w1": DoorsSceneTemplate(
            imageName: "cls_w1", roomType: KText("Sunny Classroom", "阳光教室"),
            clueSpotLabel: KText("Green Chalkboard", "绿黑板机关"), safeSpotLabel: KText("Supply Lockbox", "课桌机关盒"), doorLabel: KText("Hallway Door", "教室出口门"),
            toolPos: CGPoint(x: 0.56, y: 0.72),
            clueRect: DoorsHotspotRect(x: 0.35, y: 0.38, rw: 0.42, rh: 0.42),
            safeRect: DoorsHotspotRect(x: 0.34, y: 0.78, rw: 0.24, rh: 0.22),
            doorRect: DoorsHotspotRect(x: 0.78, y: 0.50, rw: 0.22, rh: 0.72)
        ),
        "hom_w1": DoorsSceneTemplate(
            imageName: "hom_w1", roomType: KText("Family Living Room", "温馨客厅"),
            clueSpotLabel: KText("Wall Poster", "墙面画框"), safeSpotLabel: KText("Cabinet Lock", "边柜密码锁"), doorLabel: KText("Patio Door", "花园出口门"),
            toolPos: CGPoint(x: 0.52, y: 0.78),
            clueRect: DoorsHotspotRect(x: 0.315, y: 0.38, rw: 0.28, rh: 0.32),
            safeRect: DoorsHotspotRect(x: 0.33, y: 0.75, rw: 0.26, rh: 0.24),
            doorRect: DoorsHotspotRect(x: 0.735, y: 0.51, rw: 0.22, rh: 0.68)
        ),
        "lib_w1": DoorsSceneTemplate(
            imageName: "lib_w1", roomType: KText("Neighborhood Library", "社区图书馆"),
            clueSpotLabel: KText("Story Wall Clocks", "墙面挂钟"), safeSpotLabel: KText("Bench Lockbox", "书凳密码箱"), doorLabel: KText("Oak Exit Door", "橡木出口门"),
            toolPos: CGPoint(x: 0.16, y: 0.78),
            clueRect: DoorsHotspotRect(x: 0.335, y: 0.33, rw: 0.36, rh: 0.22),
            safeRect: DoorsHotspotRect(x: 0.35, y: 0.70, rw: 0.30, rh: 0.26),
            doorRect: DoorsHotspotRect(x: 0.69, y: 0.50, rw: 0.25, rh: 0.78)
        ),
        "grn_w1": DoorsSceneTemplate(
            imageName: "grn_w1", roomType: KText("Glass Greenhouse", "阳光温室"),
            clueSpotLabel: KText("Windowsill Pots", "窗台花盆"), safeSpotLabel: KText("Seed Lockbox", "窗下种子盒"), doorLabel: KText("Glass Door", "温室推拉门"),
            toolPos: CGPoint(x: 0.49, y: 0.76),
            clueRect: DoorsHotspotRect(x: 0.285, y: 0.52, rw: 0.34, rh: 0.34),
            safeRect: DoorsHotspotRect(x: 0.28, y: 0.82, rw: 0.26, rh: 0.20),
            doorRect: DoorsHotspotRect(x: 0.745, y: 0.49, rw: 0.32, rh: 0.76)
        ),
        "art_w1": DoorsSceneTemplate(
            imageName: "art_w1", roomType: KText("Art & Music Studio", "艺术画室"),
            clueSpotLabel: KText("Framed Canvases", "墙面几何画"), safeSpotLabel: KText("Easel Supply Box", "画架密码箱"), doorLabel: KText("Balcony Door", "画室阳台门"),
            toolPos: CGPoint(x: 0.88, y: 0.66),
            clueRect: DoorsHotspotRect(x: 0.32, y: 0.37, rw: 0.38, rh: 0.30),
            safeRect: DoorsHotspotRect(x: 0.15, y: 0.70, rw: 0.22, rh: 0.28),
            doorRect: DoorsHotspotRect(x: 0.67, y: 0.49, rw: 0.22, rh: 0.72)
        ),
        "bak_w1": DoorsSceneTemplate(
            imageName: "bak_w1", roomType: KText("Corner Bakery", "街角面包店"),
            clueSpotLabel: KText("Pastry Case", "甜品橱窗"), safeSpotLabel: KText("Counter Safe", "吧台密码盒"), doorLabel: KText("Bakery Door", "薄荷绿店门"),
            toolPos: CGPoint(x: 0.90, y: 0.78),
            clueRect: DoorsHotspotRect(x: 0.255, y: 0.54, rw: 0.36, rh: 0.50),
            safeRect: DoorsHotspotRect(x: 0.46, y: 0.83, rw: 0.22, rh: 0.18),
            doorRect: DoorsHotspotRect(x: 0.75, y: 0.50, rw: 0.23, rh: 0.76)
        ),
        "mus_w1": DoorsSceneTemplate(
            imageName: "mus_w1", roomType: KText("Science Museum", "科学博物馆"),
            clueSpotLabel: KText("Fossil Display", "化石展柜"), safeSpotLabel: KText("Stone Pedestal", "石雕暗格"), doorLabel: KText("Museum Exit", "展厅出口门"),
            toolPos: CGPoint(x: 0.51, y: 0.56),
            clueRect: DoorsHotspotRect(x: 0.265, y: 0.54, rw: 0.30, rh: 0.62),
            safeRect: DoorsHotspotRect(x: 0.51, y: 0.75, rw: 0.18, rh: 0.26),
            doorRect: DoorsHotspotRect(x: 0.755, y: 0.56, rw: 0.22, rh: 0.64)
        ),
        "pet_w1": DoorsSceneTemplate(
            imageName: "pet_w1", roomType: KText("Cozy Pet Shop", "萌宠小店"),
            clueSpotLabel: KText("Pet Toy Shelf", "玩具陈列架"), safeSpotLabel: KText("Treat Lockbox", "地板零食盒"), doorLabel: KText("Yellow Park Door", "黄色花园门"),
            toolPos: CGPoint(x: 0.10, y: 0.78),
            clueRect: DoorsHotspotRect(x: 0.32, y: 0.60, rw: 0.34, rh: 0.50),
            safeRect: DoorsHotspotRect(x: 0.55, y: 0.82, rw: 0.18, rh: 0.18),
            doorRect: DoorsHotspotRect(x: 0.74, y: 0.52, rw: 0.22, rh: 0.74)
        ),
        "door_attic": DoorsSceneTemplate(
            imageName: "door_attic", roomType: KText("Attic Observatory", "阁楼观星室"),
            clueSpotLabel: KText("Telescope & Star Map", "望远镜与星图"), safeSpotLabel: KText("Padlock Trunk", "木质密码宝箱"), doorLabel: KText("Arched Oak Door", "拱形橡木门"),
            toolPos: CGPoint(x: 0.42, y: 0.61),
            clueRect: DoorsHotspotRect(x: 0.17, y: 0.45, rw: 0.24, rh: 0.50),
            safeRect: DoorsHotspotRect(x: 0.40, y: 0.84, rw: 0.18, rh: 0.22),
            doorRect: DoorsHotspotRect(x: 0.665, y: 0.53, rw: 0.18, rh: 0.52)
        ),
        "door_toy": DoorsSceneTemplate(
            imageName: "door_toy", roomType: KText("Toy Maker Workshop", "木工玩具坊"),
            clueSpotLabel: KText("Tool Pegboard", "挂墙工具板"), safeSpotLabel: KText("Iron Lockbox", "桌面金属箱"), doorLabel: KText("Red Workshop Door", "红色工坊门"),
            toolPos: CGPoint(x: 0.14, y: 0.68),
            clueRect: DoorsHotspotRect(x: 0.17, y: 0.39, rw: 0.22, rh: 0.36),
            safeRect: DoorsHotspotRect(x: 0.38, y: 0.63, rw: 0.14, rh: 0.16),
            doorRect: DoorsHotspotRect(x: 0.84, y: 0.51, rw: 0.18, rh: 0.66)
        ),
        "door_aqua": DoorsSceneTemplate(
            imageName: "door_aqua", roomType: KText("Aquarium Hall", "海底水族馆"),
            clueSpotLabel: KText("Coral Reef Tank", "珊瑚礁水族箱"), safeSpotLabel: KText("Dive Chest", "潜水宝藏箱"), doorLabel: KText("Submarine Door", "潜艇舱门"),
            toolPos: CGPoint(x: 0.36, y: 0.74),
            clueRect: DoorsHotspotRect(x: 0.26, y: 0.48, rw: 0.42, rh: 0.44),
            safeRect: DoorsHotspotRect(x: 0.49, y: 0.67, rw: 0.14, rh: 0.18),
            doorRect: DoorsHotspotRect(x: 0.81, y: 0.56, rw: 0.20, rh: 0.56)
        ),
        "door_train": DoorsSceneTemplate(
            imageName: "door_train", roomType: KText("Express Train Cabin", "观光列车车厢"),
            clueSpotLabel: KText("Train Clock & Window", "车窗与挂钟"), safeSpotLabel: KText("Leather Suitcase", "复古密码皮箱"), doorLabel: KText("Cabin Sliding Door", "车厢移门"),
            toolPos: CGPoint(x: 0.63, y: 0.75),
            clueRect: DoorsHotspotRect(x: 0.28, y: 0.40, rw: 0.22, rh: 0.30),
            safeRect: DoorsHotspotRect(x: 0.27, y: 0.70, rw: 0.16, rh: 0.22),
            doorRect: DoorsHotspotRect(x: 0.50, y: 0.51, rw: 0.20, rh: 0.62)
        ),
        "door_icecream": DoorsSceneTemplate(
            imageName: "door_icecream", roomType: KText("Ice Cream Parlor", "冰淇淋甜品屋"),
            clueSpotLabel: KText("Menu & Jukebox", "点歌机与菜单"), safeSpotLabel: KText("Counter Mini Safe", "吧台保险箱"), doorLabel: KText("Pink Exit Door", "粉色出口门"),
            toolPos: CGPoint(x: 0.08, y: 0.66),
            clueRect: DoorsHotspotRect(x: 0.43, y: 0.43, rw: 0.28, rh: 0.32),
            safeRect: DoorsHotspotRect(x: 0.175, y: 0.65, rw: 0.12, rh: 0.18),
            doorRect: DoorsHotspotRect(x: 0.89, y: 0.51, rw: 0.16, rh: 0.76)
        ),
        "door_castle": DoorsSceneTemplate(
            imageName: "door_castle", roomType: KText("Clocktower Castle Vault", "钟楼城堡密室"),
            clueSpotLabel: KText("Rose Window & Gears", "玫瑰彩窗与齿轮"), safeSpotLabel: KText("Carved Boss Chest", "雕花巨型宝箱"), doorLabel: KText("Grand Boss Door", "黄金主出口大门"),
            toolPos: CGPoint(x: 0.32, y: 0.66),
            clueRect: DoorsHotspotRect(x: 0.22, y: 0.40, rw: 0.28, rh: 0.48),
            safeRect: DoorsHotspotRect(x: 0.39, y: 0.81, rw: 0.20, rh: 0.26),
            doorRect: DoorsHotspotRect(x: 0.70, y: 0.51, rw: 0.20, rh: 0.54)
        ),
        // 15 BRAND-NEW UNIQUE ROOMS
        "door_treehouse": DoorsSceneTemplate(
            imageName: "door_treehouse", roomType: KText("Backyard Treehouse", "橡树树屋瞭望台"),
            clueSpotLabel: KText("Map Desk & Telescope", "地图桌与望远镜"), safeSpotLabel: KText("Oak Treasure Chest", "橡木锁扣宝箱"), doorLabel: KText("Padlocked Tree Door", "拱形树屋大门"),
            toolPos: CGPoint(x: 0.17, y: 0.72),
            clueRect: DoorsHotspotRect(x: 0.34, y: 0.65, rw: 0.30, rh: 0.34),
            safeRect: DoorsHotspotRect(x: 0.64, y: 0.64, rw: 0.16, rh: 0.22),
            doorRect: DoorsHotspotRect(x: 0.83, y: 0.48, rw: 0.20, rh: 0.62)
        ),
        "door_planet": DoorsSceneTemplate(
            imageName: "door_planet", roomType: KText("Space Planetarium", "星空天文馆"),
            clueSpotLabel: KText("Planet Control Console", "星系控制台"), safeSpotLabel: KText("Starship Lockbox", "星舰密码箱"), doorLabel: KText("Airlock Hatch Door", "星舰气闸门"),
            toolPos: CGPoint(x: 0.13, y: 0.75),
            clueRect: DoorsHotspotRect(x: 0.32, y: 0.62, rw: 0.38, rh: 0.38),
            safeRect: DoorsHotspotRect(x: 0.60, y: 0.83, rw: 0.17, rh: 0.24),
            doorRect: DoorsHotspotRect(x: 0.82, y: 0.58, rw: 0.22, rh: 0.54)
        ),
        "door_music": DoorsSceneTemplate(
            imageName: "door_music", roomType: KText("Conservatory Music Hall", "阳光音乐大厅"),
            clueSpotLabel: KText("Upright Piano & Violin", "立式钢琴与小提琴"), safeSpotLabel: KText("Brass Music Box", "黄铜乐谱盒"), doorLabel: KText("Mahogany Double Door", "红木双开大门"),
            toolPos: CGPoint(x: 0.46, y: 0.78),
            clueRect: DoorsHotspotRect(x: 0.26, y: 0.66, rw: 0.34, rh: 0.44),
            safeRect: DoorsHotspotRect(x: 0.60, y: 0.68, rw: 0.18, rh: 0.26),
            doorRect: DoorsHotspotRect(x: 0.83, y: 0.50, rw: 0.22, rh: 0.72)
        ),
        "door_candy": DoorsSceneTemplate(
            imageName: "door_candy", roomType: KText("European Candy Shop", "欧洲彩虹糖果屋"),
            clueSpotLabel: KText("Rainbow Candy Jars", "彩虹糖果罐架"), safeSpotLabel: KText("Brass Register Safe", "古董糖果收银机"), doorLabel: KText("Turquoise Shop Door", "薄荷蓝玻璃门"),
            toolPos: CGPoint(x: 0.63, y: 0.63),
            clueRect: DoorsHotspotRect(x: 0.29, y: 0.46, rw: 0.34, rh: 0.44),
            safeRect: DoorsHotspotRect(x: 0.48, y: 0.56, rw: 0.16, rh: 0.24),
            doorRect: DoorsHotspotRect(x: 0.86, y: 0.52, rw: 0.16, rh: 0.66)
        ),
        "door_fire": DoorsSceneTemplate(
            imageName: "door_fire", roomType: KText("Sunny Fire Station", "阳光消防站车库"),
            clueSpotLabel: KText("Classic Fire Engine", "红色经典消防车"), safeSpotLabel: KText("Red Equipment Box", "红色救援装备箱"), doorLabel: KText("Red Firehouse Door", "消防站红色大门"),
            toolPos: CGPoint(x: 0.38, y: 0.74),
            clueRect: DoorsHotspotRect(x: 0.16, y: 0.56, rw: 0.28, rh: 0.44),
            safeRect: DoorsHotspotRect(x: 0.60, y: 0.82, rw: 0.18, rh: 0.24),
            doorRect: DoorsHotspotRect(x: 0.81, y: 0.49, rw: 0.26, rh: 0.68)
        ),
        "door_lighthouse": DoorsSceneTemplate(
            imageName: "door_lighthouse", roomType: KText("Coastal Lighthouse", "海角灯塔瞭望室"),
            clueSpotLabel: KText("Ship Wheel & Compass", "舵轮与黄铜罗盘"), safeSpotLabel: KText("Weathered Sea Chest", "航海密码木箱"), doorLabel: KText("Blue Lighthouse Door", "蓝色灯塔木门"),
            toolPos: CGPoint(x: 0.61, y: 0.62),
            clueRect: DoorsHotspotRect(x: 0.24, y: 0.65, rw: 0.28, rh: 0.38),
            safeRect: DoorsHotspotRect(x: 0.41, y: 0.81, rw: 0.20, rh: 0.24),
            doorRect: DoorsHotspotRect(x: 0.85, y: 0.52, rw: 0.18, rh: 0.64)
        ),
        "door_magic": DoorsSceneTemplate(
            imageName: "door_magic", roomType: KText("Magician's Backstage", "魔术师神秘后台"),
            clueSpotLabel: KText("Magic Vanity & Top Hat", "魔术化妆台与礼帽"), safeSpotLabel: KText("Gilded Prop Trunk", "鎏金魔术道具箱"), doorLabel: KText("Velvet Star Door", "紫绒星锁大门"),
            toolPos: CGPoint(x: 0.36, y: 0.82),
            clueRect: DoorsHotspotRect(x: 0.22, y: 0.54, rw: 0.28, rh: 0.48),
            safeRect: DoorsHotspotRect(x: 0.53, y: 0.74, rw: 0.26, rh: 0.30),
            doorRect: DoorsHotspotRect(x: 0.82, y: 0.50, rw: 0.22, rh: 0.68)
        ),
        "door_robot": DoorsSceneTemplate(
            imageName: "door_robot", roomType: KText("Robotics Invention Lab", "机器人发明工坊"),
            clueSpotLabel: KText("Robot & Gear Bench", "小机器人齿轮台"), safeSpotLabel: KText("Steel Toolbox Safe", "精钢工具密码箱"), doorLabel: KText("Yellow Lab Slide Door", "黄色滑动实验室门"),
            toolPos: CGPoint(x: 0.56, y: 0.54),
            clueRect: DoorsHotspotRect(x: 0.26, y: 0.58, rw: 0.34, rh: 0.42),
            safeRect: DoorsHotspotRect(x: 0.48, y: 0.88, rw: 0.22, rh: 0.22),
            doorRect: DoorsHotspotRect(x: 0.82, y: 0.53, rw: 0.24, rh: 0.68)
        ),
        "door_dino": DoorsSceneTemplate(
            imageName: "door_dino", roomType: KText("Dino Fossil Camp", "恐龙峡谷科考屋"),
            clueSpotLabel: KText("T-Rex Skeleton & Map", "霸王龙化石与地图"), safeSpotLabel: KText("Brass Expedition Crate", "黄铜科考补给箱"), doorLabel: KText("Expedition Exit Door", "峡谷探险大门"),
            toolPos: CGPoint(x: 0.61, y: 0.76),
            clueRect: DoorsHotspotRect(x: 0.26, y: 0.50, rw: 0.34, rh: 0.44),
            safeRect: DoorsHotspotRect(x: 0.42, y: 0.84, rw: 0.24, rh: 0.26),
            doorRect: DoorsHotspotRect(x: 0.80, y: 0.53, rw: 0.22, rh: 0.68)
        ),
        "door_pizza": DoorsSceneTemplate(
            imageName: "door_pizza", roomType: KText("Italian Pizza Kitchen", "意式砖窑披萨厨房"),
            clueSpotLabel: KText("Brick Pizza Oven", "柴火红砖披萨窑"), safeSpotLabel: KText("Vintage Recipe Tin", "复古秘方铁盒"), doorLabel: KText("Garden Patio Door", "格纹帘花园门"),
            toolPos: CGPoint(x: 0.61, y: 0.62),
            clueRect: DoorsHotspotRect(x: 0.20, y: 0.52, rw: 0.26, rh: 0.44),
            safeRect: DoorsHotspotRect(x: 0.47, y: 0.62, rw: 0.18, rh: 0.22),
            doorRect: DoorsHotspotRect(x: 0.82, y: 0.50, rw: 0.22, rh: 0.66)
        ),
        "door_pirate": DoorsSceneTemplate(
            imageName: "door_pirate", roomType: KText("Captain's Ship Cabin", "大航海船长舱"),
            clueSpotLabel: KText("Globe & Sea Charts", "地球仪与海图桌"), safeSpotLabel: KText("Captain's Chest", "船长铜箍宝箱"), doorLabel: KText("Oak Porthole Door", "舷窗橡木舱门"),
            toolPos: CGPoint(x: 0.63, y: 0.65),
            clueRect: DoorsHotspotRect(x: 0.23, y: 0.60, rw: 0.34, rh: 0.36),
            safeRect: DoorsHotspotRect(x: 0.48, y: 0.80, rw: 0.20, rh: 0.28),
            doorRect: DoorsHotspotRect(x: 0.83, y: 0.52, rw: 0.20, rh: 0.66)
        ),
        "door_bamboo": DoorsSceneTemplate(
            imageName: "door_bamboo", roomType: KText("Bamboo Tea Pavilion", "樱花竹林茶室"),
            clueSpotLabel: KText("Tea Table & Scroll", "红漆茶桌与画轴"), safeSpotLabel: KText("Carved Puzzle Box", "寄木细工密码箱"), doorLabel: KText("Shoji Garden Door", "竹院木格拉门"),
            toolPos: CGPoint(x: 0.34, y: 0.72),
            clueRect: DoorsHotspotRect(x: 0.16, y: 0.58, rw: 0.26, rh: 0.52),
            safeRect: DoorsHotspotRect(x: 0.50, y: 0.74, rw: 0.20, rh: 0.24),
            doorRect: DoorsHotspotRect(x: 0.81, y: 0.48, rw: 0.24, rh: 0.66)
        ),
        "door_cinema": DoorsSceneTemplate(
            imageName: "door_cinema", roomType: KText("Retro Mini Cinema", "复古童话电影院"),
            clueSpotLabel: KText("Popcorn & Film Reel", "爆米花车与放映机"), safeSpotLabel: KText("Brass Ticket Safe", "黄铜票务密码柜"), doorLabel: KText("Velvet Cinema Doors", "红绒双开影厅门"),
            toolPos: CGPoint(x: 0.38, y: 0.76),
            clueRect: DoorsHotspotRect(x: 0.21, y: 0.62, rw: 0.28, rh: 0.46),
            safeRect: DoorsHotspotRect(x: 0.52, y: 0.56, rw: 0.18, rh: 0.30),
            doorRect: DoorsHotspotRect(x: 0.83, y: 0.58, rw: 0.22, rh: 0.62)
        ),
        "door_vet": DoorsSceneTemplate(
            imageName: "door_vet", roomType: KText("Animal Vet Clinic", "爱心宠物诊所"),
            clueSpotLabel: KText("Pet X-Ray Lightbox", "萌宠 X 光灯箱"), safeSpotLabel: KText("Clinic Medicine Box", "彩色医药密码箱"), doorLabel: KText("Mint Clinic Door", "薄荷绿诊所门"),
            toolPos: CGPoint(x: 0.60, y: 0.56),
            clueRect: DoorsHotspotRect(x: 0.20, y: 0.48, rw: 0.28, rh: 0.46),
            safeRect: DoorsHotspotRect(x: 0.42, y: 0.83, rw: 0.18, rh: 0.22),
            doorRect: DoorsHotspotRect(x: 0.82, y: 0.48, rw: 0.20, rh: 0.70)
        ),
        "door_egypt": DoorsSceneTemplate(
            imageName: "door_egypt", roomType: KText("Egyptian Pyramid Hall", "古埃及金字塔展厅"),
            clueSpotLabel: KText("Pyramid & Hieroglyphs", "金字塔与象形石碑"), safeSpotLabel: KText("Pharaoh Puzzle Chest", "法老松石机关箱"), doorLabel: KText("Golden Scarab Door", "黄金圣甲虫大门"),
            toolPos: CGPoint(x: 0.39, y: 0.74),
            clueRect: DoorsHotspotRect(x: 0.23, y: 0.60, rw: 0.32, rh: 0.40),
            safeRect: DoorsHotspotRect(x: 0.54, y: 0.80, rw: 0.22, rh: 0.26),
            doorRect: DoorsHotspotRect(x: 0.76, y: 0.54, rw: 0.20, rh: 0.58)
        )
    ]

    // 10 CHAPTERS x 10 DISTINCT SCENES = ZERO REPEATS INSIDE ANY CHAPTER,
    // FIRST 30 ROOMS = 30 TOTALLY DIFFERENT VENUES, 10 DISTINCT EPIC BOSS ROOMS!
    static let chapterSceneMatrix: [[String]] = [
        ["bed_w1", "hom_w1", "cls_w1", "bak_w1", "pet_w1", "door_candy", "door_vet", "door_pizza", "door_attic", "door_treehouse"],
        ["lib_w1", "grn_w1", "art_w1", "mus_w1", "door_toy", "door_icecream", "door_fire", "door_music", "door_bamboo", "door_magic"],
        ["door_aqua", "door_train", "door_planet", "door_lighthouse", "door_robot", "door_dino", "door_pirate", "door_cinema", "door_castle", "door_egypt"],
        ["door_pizza", "door_vet", "door_treehouse", "door_music", "door_bamboo", "door_candy", "door_fire", "door_toy", "door_aqua", "door_planet"],
        ["door_train", "door_icecream", "door_attic", "door_magic", "door_robot", "door_dino", "door_pirate", "door_cinema", "door_egypt", "door_lighthouse"],
        ["bed_w1", "lib_w1", "bak_w1", "grn_w1", "mus_w1", "art_w1", "pet_w1", "cls_w1", "hom_w1", "door_pirate"],
        ["door_vet", "door_fire", "door_candy", "door_music", "door_aqua", "door_train", "door_planet", "door_lighthouse", "door_bamboo", "door_robot"],
        ["door_treehouse", "door_pizza", "door_toy", "door_icecream", "door_magic", "door_pirate", "door_cinema", "door_egypt", "door_attic", "door_dino"],
        ["cls_w1", "mus_w1", "door_robot", "door_planet", "door_egypt", "door_bamboo", "door_lighthouse", "door_fire", "door_music", "door_cinema"],
        ["door_treehouse", "door_magic", "door_aqua", "door_train", "door_dino", "door_pirate", "door_robot", "door_egypt", "door_planet", "door_castle"]
    ]

    private static let toolCatalog: [(String, KText)] = [
        ("🔍", KText("Brass Magnifier", "黄铜放大镜")),
        ("🔦", KText("UV Flashlight", "紫外线手电")),
        ("🖌️", KText("Soft Duster Brush", "除尘小毛刷")),
        ("🔧", KText("Mini Wrench", "迷你小扳手")),
        ("🧲", KText("Pocket Magnet", "口袋小磁铁")),
        ("✂️", KText("Craft Scissors", "手工小剪刀")),
        ("🪛", KText("Star Screwdriver", "星形螺丝刀")),
        ("🧽", KText("Clean Sponge", "清洁小海绵")),
        ("🔨", KText("Toy Mallet", "木头小锤子")),
        ("🧭", KText("Golden Compass", "金色指南针"))
    ]

    // 10 DISTINCT WORD LOCKS (4-letter in Ch 1-5, 5-letter in Ch 6-10)
    private static let wordBank: [(String, KText, KText)] = [
        ("STAR", KText("I twinkle high in the night sky!", "我挂在夜空里一闪一闪发光！"), KText("4-letter sky object", "4个字母的夜空天体")),
        ("WAVE", KText("Ocean water rises and rolls onto the beach!", "大海里一层层涌向沙滩的水花！"), KText("4-letter ocean motion", "4个字母的海浪单词")),
        ("CAKE", KText("Frosted birthday treat with candles on top!", "插着蜡烛的香甜生日点心！"), KText("4-letter bakery sweet", "4个字母的甜品单词")),
        ("BOOK", KText("Turn my paper pages to read a story!", "翻开我的纸页就能读到精彩故事！"), KText("4-letter library item", "4个字母的阅读物品")),
        ("SHIP", KText("I sail across the blue sea with white sails!", "我扬起白帆航行在蔚蓝大海！"), KText("4-letter ocean vessel", "4个字母的航海船只")),
        ("MAGIC", KText("Pull a rabbit from a hat with a glowing wand!", "挥动魔杖从礼帽里变出兔子的奇迹！"), KText("5-letter wizard word", "5个字母的魔法单词")),
        ("ROBOT", KText("A metal helper built with gears and circuits!", "由齿轮和电路组成的金属小助手！"), KText("5-letter invention word", "5个字母的机器人单词")),
        ("SPACE", KText("Where rockets, planets, and moons orbit!", "火箭、行星与月亮遨游的宇宙！"), KText("5-letter cosmos word", "5个字母的太空单词")),
        ("CROWN", KText("A golden ring of jewels worn by a king!", "国王头戴的镶满宝石的金色王冠！"), KText("5-letter royal word", "5个字母的王冠单词")),
        ("VAULT", KText("A secret treasure chamber locked tight!", "守卫终极宝藏的神秘金库！"), KText("5-letter finale word", "5个字母的密库单词"))
    ]

    // 15 DISTINCT STEM / MATH / LOGIC BANKS (scales from 3-of-5 to 4-of-6!)
    private static let logicBanks: [(KText, [DoorsLogicOption])] = [
        (KText("Tap ONLY the 3 EVEN numbers!", "只点击 3 个偶数！"), [
            DoorsLogicOption(emoji: "2️⃣", label: KText("2", "2"), isCorrect: true),
            DoorsLogicOption(emoji: "3️⃣", label: KText("3", "3"), isCorrect: false),
            DoorsLogicOption(emoji: "6️⃣", label: KText("6", "6"), isCorrect: true),
            DoorsLogicOption(emoji: "7️⃣", label: KText("7", "7"), isCorrect: false),
            DoorsLogicOption(emoji: "8️⃣", label: KText("8", "8"), isCorrect: true)
        ]),
        (KText("Tap ONLY the 3 sweet FRUITS!", "只点击 3 种水果！"), [
            DoorsLogicOption(emoji: "🍎", label: KText("Apple", "苹果"), isCorrect: true),
            DoorsLogicOption(emoji: "🥕", label: KText("Carrot", "胡萝卜"), isCorrect: false),
            DoorsLogicOption(emoji: "🍌", label: KText("Banana", "香蕉"), isCorrect: true),
            DoorsLogicOption(emoji: "🥦", label: KText("Broccoli", "西兰花"), isCorrect: false),
            DoorsLogicOption(emoji: "🍇", label: KText("Grapes", "葡萄"), isCorrect: true)
        ]),
        (KText("Tap ONLY the 3 OCEAN animals!", "只点击 3 种海洋动物！"), [
            DoorsLogicOption(emoji: "🐳", label: KText("Whale", "鲸鱼"), isCorrect: true),
            DoorsLogicOption(emoji: "🦁", label: KText("Lion", "狮子"), isCorrect: false),
            DoorsLogicOption(emoji: "🐙", label: KText("Octopus", "章鱼"), isCorrect: true),
            DoorsLogicOption(emoji: "🦒", label: KText("Giraffe", "长颈鹿"), isCorrect: false),
            DoorsLogicOption(emoji: "🦀", label: KText("Crab", "螃蟹"), isCorrect: true)
        ]),
        (KText("Tap ONLY the 3 multiples of 5!", "只点击 3 个 5 的倍数！"), [
            DoorsLogicOption(emoji: "🔟", label: KText("10", "10"), isCorrect: true),
            DoorsLogicOption(emoji: "🔢", label: KText("14", "14"), isCorrect: false),
            DoorsLogicOption(emoji: "⭐", label: KText("25", "25"), isCorrect: true),
            DoorsLogicOption(emoji: "🎲", label: KText("32", "32"), isCorrect: false),
            DoorsLogicOption(emoji: "🏅", label: KText("45", "45"), isCorrect: true)
        ]),
        (KText("Tap ONLY the 3 MAGNETIC metal items!", "只点击 3 件能被磁铁吸住的铁钢物品！"), [
            DoorsLogicOption(emoji: "📎", label: KText("Paperclip", "回形针"), isCorrect: true),
            DoorsLogicOption(emoji: "🟨", label: KText("Wood", "木块"), isCorrect: false),
            DoorsLogicOption(emoji: "🔩", label: KText("Steel Bolt", "钢螺栓"), isCorrect: true),
            DoorsLogicOption(emoji: "🧽", label: KText("Sponge", "海绵"), isCorrect: false),
            DoorsLogicOption(emoji: "🗝️", label: KText("Iron Key", "铁钥匙"), isCorrect: true)
        ]),
        (KText("Tap ONLY the 3 PRIME numbers!", "只点击 3 个质数（素数）！"), [
            DoorsLogicOption(emoji: "🔮", label: KText("7", "7"), isCorrect: true),
            DoorsLogicOption(emoji: "🧱", label: KText("9", "9"), isCorrect: false),
            DoorsLogicOption(emoji: "💎", label: KText("11", "11"), isCorrect: true),
            DoorsLogicOption(emoji: "🪨", label: KText("15", "15"), isCorrect: false),
            DoorsLogicOption(emoji: "🌟", label: KText("13", "13"), isCorrect: true)
        ]),
        (KText("Tap ONLY the 3 numbers divisible by BOTH 2 & 3!", "只点击 3 个同时能被 2 和 3 整除的数！"), [
            DoorsLogicOption(emoji: "🎯", label: KText("6", "6"), isCorrect: true),
            DoorsLogicOption(emoji: "📦", label: KText("10", "10"), isCorrect: false),
            DoorsLogicOption(emoji: "🧭", label: KText("12", "12"), isCorrect: true),
            DoorsLogicOption(emoji: "🎈", label: KText("15", "15"), isCorrect: false),
            DoorsLogicOption(emoji: "🏆", label: KText("18", "18"), isCorrect: true)
        ]),
        (KText("Tap ONLY the 3 Solar System PLANETS!", "只点击 3 颗太阳系行星！"), [
            DoorsLogicOption(emoji: "🌍", label: KText("Earth", "地球"), isCorrect: true),
            DoorsLogicOption(emoji: "🌙", label: KText("Moon", "月球"), isCorrect: false),
            DoorsLogicOption(emoji: "🔴", label: KText("Mars", "火星"), isCorrect: true),
            DoorsLogicOption(emoji: "☄️", label: KText("Comet", "彗星"), isCorrect: false),
            DoorsLogicOption(emoji: "🪐", label: KText("Saturn", "土星"), isCorrect: true)
        ]),
        (KText("Rule: EVEN numbers GREATER than 12 (Pick 4 of 6)!", "双重条件：选出 4 个「大于 12 的偶数」！"), [
            DoorsLogicOption(emoji: "🔷", label: KText("14", "14"), isCorrect: true),
            DoorsLogicOption(emoji: "🔸", label: KText("10", "10"), isCorrect: false),
            DoorsLogicOption(emoji: "🔷", label: KText("18", "18"), isCorrect: true),
            DoorsLogicOption(emoji: "🔸", label: KText("19", "19"), isCorrect: false),
            DoorsLogicOption(emoji: "🔷", label: KText("22", "22"), isCorrect: true),
            DoorsLogicOption(emoji: "🔷", label: KText("30", "30"), isCorrect: true)
        ]),
        (KText("Rule: PERFECT SQUARES (n×n) (Pick 4 of 6)!", "大师数学：选出 4 个「完全平方数 (n×n)」！"), [
            DoorsLogicOption(emoji: "🟩", label: KText("9", "9"), isCorrect: true),
            DoorsLogicOption(emoji: "⬜️", label: KText("12", "12"), isCorrect: false),
            DoorsLogicOption(emoji: "🟩", label: KText("16", "16"), isCorrect: true),
            DoorsLogicOption(emoji: "🟩", label: KText("25", "25"), isCorrect: true),
            DoorsLogicOption(emoji: "⬜️", label: KText("30", "30"), isCorrect: false),
            DoorsLogicOption(emoji: "🟩", label: KText("36", "36"), isCorrect: true)
        ])
    ]

    // 10 DISTINCT CURATED MAZES (4x4 for Ch 1-4, 5x5 + Mandatory ⭐ Star for Ch 5-10!)
    private static let mazeSpecs: [MazeSpec] = [
        MazeSpec(size: 4, startRow: 0, startCol: 0, goalRow: 3, goalCol: 3, starRow: -1, starCol: -1, walls: [1, 5, 14], solutionDirs: "↓ ↓ → → → ↓"),
        MazeSpec(size: 4, startRow: 3, startCol: 0, goalRow: 0, goalCol: 3, starRow: -1, starCol: -1, walls: [4, 5, 9, 11], solutionDirs: "→ → ↑ ↑ ↑ →"),
        MazeSpec(size: 4, startRow: 0, startCol: 0, goalRow: 3, goalCol: 0, starRow: -1, starCol: -1, walls: [4, 5, 6, 13, 14, 15], solutionDirs: "→ → → ↓ ↓ ← ← ← ↓"),
        MazeSpec(size: 4, startRow: 0, startCol: 0, goalRow: 3, goalCol: 3, starRow: 0, starCol: 3, walls: [4, 5, 9], solutionDirs: "→ → → (⭐) ↓ ↓ ↓"),
        MazeSpec(size: 5, startRow: 0, startCol: 0, goalRow: 4, goalCol: 4, starRow: 0, starCol: 4, walls: [1, 6, 8, 11, 13, 18, 20, 21], solutionDirs: "↓ ↓ ↓ → → ↑ ↑ ↑ → → (⭐) ↓ ↓ ↓ ↓"),
        MazeSpec(size: 5, startRow: 4, startCol: 0, goalRow: 0, goalCol: 4, starRow: 0, starCol: 0, walls: [1, 6, 11, 12, 13, 22, 24], solutionDirs: "↑ ↑ ↑ ↑ (⭐) ↓ ↓ ↓ → → → → ↑ ↑ ↑"),
        MazeSpec(size: 5, startRow: 0, startCol: 0, goalRow: 4, goalCol: 4, starRow: 4, starCol: 0, walls: [5, 6, 8, 13, 16, 17, 18], solutionDirs: "→ → ↓ ↓ ← ← ↓ ↓ (⭐) → → → →"),
        MazeSpec(size: 5, startRow: 0, startCol: 2, goalRow: 4, goalCol: 2, starRow: 2, starCol: 4, walls: [6, 7, 8, 12, 16, 17, 18], solutionDirs: "→ → ↓ ↓ (⭐) ↓ ↓ ← ←"),
        MazeSpec(size: 5, startRow: 0, startCol: 0, goalRow: 4, goalCol: 4, starRow: 2, starCol: 2, walls: [1, 6, 7, 8, 13, 16], solutionDirs: "↓ ↓ → → (⭐) ↓ ↓ → →"),
        MazeSpec(size: 5, startRow: 4, startCol: 0, goalRow: 0, goalCol: 4, starRow: 4, starCol: 4, walls: [5, 6, 7, 9, 14, 16, 18], solutionDirs: "→ → → → (⭐) ← ← ↑ ↑ → ↑ ↑ →")
    ]

    // 10 VERIFIED 100%-SOLVABLE ROTATABLE PIPE CIRCUITS (3x3 for Ch 1-5, 4x4 for Ch 6-10!)
    // Entry: West side of (0,0) [bit W=8]; Exit: East side of (N-1,N-1) [bit E=2]
    // straight rot 0 = W-E, rot 1 = N-S
    // corner   rot 0 = N-E, rot 1 = E-S, rot 2 = S-W, rot 3 = W-N
    // tee      rot 0 = W-N-E, rot 1 = N-E-S, rot 2 = E-S-W, rot 3 = S-W-N
    private static func makePipeSpec(variant: Int) -> PipeSpec {
        let is4 = variant >= 5
        let n = is4 ? 4 : 3
        let paths: [[(Int, Int)]] = [
            // 3x3 paths (variants 0..4)
            [(0,0),(0,1),(1,1),(2,1),(2,2)],
            [(0,0),(1,0),(1,1),(1,2),(2,2)],
            [(0,0),(0,1),(0,2),(1,2),(2,2)],
            [(0,0),(1,0),(2,0),(2,1),(1,1),(1,2),(2,2)],
            [(0,0),(0,1),(1,1),(1,0),(2,0),(2,1),(2,2)],
            // 4x4 paths (variants 5..9)
            [(0,0),(0,1),(1,1),(1,2),(2,2),(3,2),(3,3)],
            [(0,0),(1,0),(1,1),(1,2),(1,3),(2,3),(3,3)],
            [(0,0),(0,1),(0,2),(1,2),(1,1),(2,1),(3,1),(3,2),(3,3)],
            [(0,0),(1,0),(2,0),(2,1),(1,1),(1,2),(1,3),(2,3),(3,3)],
            [(0,0),(0,1),(1,1),(2,1),(2,2),(1,2),(1,3),(2,3),(3,3)]
        ]
        let path = paths[variant % paths.count]
        var types = Array(repeating: PipeTileKind.empty, count: n * n)
        var solved = Array(repeating: 0, count: n * n)

        func dirBit(from a: (Int, Int), to b: (Int, Int)) -> Int {
            if b.0 < a.0 { return 1 } // N
            if b.1 > a.1 { return 2 } // E
            if b.0 > a.0 { return 4 } // S
            return 8                  // W
        }

        for i in 0..<path.count {
            let cur = path[i]
            let prevBit = (i == 0) ? 8 : dirBit(from: cur, to: path[i - 1])
            let nextBit = (i == path.count - 1) ? 2 : dirBit(from: cur, to: path[i + 1])
            let mask = prevBit | nextBit
            let idx = cur.0 * n + cur.1
            switch mask {
            case 10: types[idx] = .straight; solved[idx] = 0 // W-E
            case 5:  types[idx] = .straight; solved[idx] = 1 // N-S
            case 3:  types[idx] = .corner;   solved[idx] = 0 // N-E
            case 6:  types[idx] = .corner;   solved[idx] = 1 // E-S
            case 12: types[idx] = .corner;   solved[idx] = 2 // S-W
            case 9:  types[idx] = .corner;   solved[idx] = 3 // W-N
            default: types[idx] = .tee;      solved[idx] = 0
            }
        }
        // Add harmless decorative distractor pipes on empty cells in higher tiers
        for i in 0..<(n * n) where types[i] == .empty {
            if (i + variant) % 2 == 0 {
                types[i] = ((i + variant) % 3 == 0) ? .straight : .corner
                solved[i] = (i + variant) % 4
            }
        }
        // Deterministically scramble path tiles so puzzle NEVER starts solved
        var initial = solved
        for i in 0..<path.count {
            let idx = path[i].0 * n + path[i].1
            let shift = (types[idx] == .straight) ? 1 : (((i + variant) % 3) + 1)
            initial[idx] = (solved[idx] + shift) % 4
        }
        return PipeSpec(gridSize: n, types: types, initialRots: initial, solvedRots: solved)
    }

    // VERIFIED 100%-SOLVABLE COUPLED GEARS BY REVERSE GENERATION
    private static func makeGearSpec(ch: Int, extraHard: Bool = false) -> GearSpec {
        let count = (ch >= 5 || extraHard) ? 4 : 3
        let couplings: [[Int]] = count == 3
            ? [[0, 1], [1, 2], [2, 0]]
            : [[0, 1], [1, 2], [2, 3], [3, 0]]
        // Choose how many forward taps to solve each gear (small enough to feel fun & fair!)
        let tapCounts: [Int]
        if count == 3 {
            let presets = [[1,1,0],[2,1,0],[1,2,1],[2,1,2],[3,1,1],[2,2,1]]
            tapCounts = presets[ch % presets.count]
        } else {
            let presets = [[1,1,1,0],[2,1,1,0],[1,2,1,1],[2,1,2,1],[1,2,2,1],[2,2,1,2]]
            tapCounts = presets[(ch + (extraHard ? 2 : 0)) % presets.count]
        }
        // Start from solved [0,0,...] and undo taps by subtracting 1 (mod 4)
        var state = Array(repeating: 0, count: count)
        var sol: [Int] = []
        for g in 0..<count {
            for _ in 0..<tapCounts[g] {
                sol.append(g)
                for target in couplings[g] {
                    state[target] = (state[target] + 3) % 4 // -1 mod 4
                }
            }
        }
        return GearSpec(count: count, initial: state, couplings: couplings, solutionTaps: sol)
    }

    // VERIFIED 100%-SOLVABLE LIGHTS-OUT COUPLED SWITCHES BY REVERSE GENERATION
    private static func makeLightsOutSpec(ch: Int, extraHard: Bool = false) -> (count: Int, initial: [Bool], solution: [Int]) {
        let count = (ch >= 6 || extraHard) ? 5 : 4
        let solSets4 = [[0, 2], [1, 3], [0, 3], [1, 2], [0, 1, 3]]
        let solSets5 = [[0, 2, 4], [1, 3], [0, 1, 4], [0, 3, 4], [1, 2, 4]]
        let sol = count == 4 ? solSets4[ch % solSets4.count] : solSets5[(ch + (extraHard ? 1 : 0)) % solSets5.count]
        var state = Array(repeating: true, count: count)
        for p in sol {
            for d in -1...1 {
                let j = p + d
                if j >= 0 && j < count { state[j].toggle() }
            }
        }
        return (count, state, sol)
    }

    static let allLevels: [DoorsLevelDef] = (1...100).map { buildLevel($0) }

    static func level(_ id: Int) -> DoorsLevelDef {
        let clamped = max(1, min(100, id))
        return allLevels[clamped - 1]
    }

    // MARK: - PUZZLE BUILDERS (13 Distinct Mechanics + Boss/Dual Combinations)

    private static func buildDigitOrAlgebra(ch: Int, forceAlgebra: Bool, is4Digit: Bool) -> DoorsPuzzleSpec {
        if forceAlgebra || ch >= 2 {
            // Visual Emoji Algebra! Every unknown is guaranteed in 1...9!
            let icons = [
                ("🍎", "🍌", "🍇", "🍓"),
                ("⭐", "🌙", "☀️", "☁️"),
                ("🐶", "🐱", "🐰", "🦊"),
                ("🚀", "🪐", "☄️", "🛸"),
                ("💎", "👑", "🔑", "🏆")
            ][ch % 5]
            let a = ((ch * 2 + 3) % 6) + 2       // 2..7
            let b = ((ch * 3 + 1) % 6) + 2       // 2..7
            let c = ((ch * 5 + 2) % 6) + 2       // 2..7
            let d = ((ch * 7 + 4) % 6) + 2       // 2..7
            let hard = ch >= 5
            let eq1 = hard ? "\(icons.0) × 2 = \(a * 2)" : "\(icons.0) + \(icons.0) = \(a + a)"
            let eq2 = hard ? "\(icons.0) + \(icons.1) × 2 = \(a + b * 2)" : "\(icons.0) + \(icons.1) = \(a + b)"
            let eq3 = "\(icons.1) + \(icons.2) = \(b + c)"
            var eqs = [eq1, eq2, eq3]
            var code = [a, b, c]
            var orderStr = "\(icons.0) · \(icons.1) · \(icons.2)"
            if is4Digit {
                eqs.append("\(icons.2) + \(icons.3) = \(c + d)")
                code.append(d)
                orderStr += " · \(icons.3)"
            }
            let cs = code.map(String.init).joined(separator: " - ")
            return DoorsPuzzleSpec(
                kind: .algebraLock,
                badge: KText("🧮 Algebra", "🧮 图形代数"),
                prompt: KText("Solve for \(orderStr) to unlock the dial!", "算出 \(orderStr) 代表的数字并拨入密码轮！"),
                clueText: KText(eqs.joined(separator: "   |   "), eqs.joined(separator: "   |   ")),
                answerCheat: KText("Enter \(cs) (\(orderStr))!", "输入 \(cs)！"),
                digitCode: code,
                equations: eqs
            )
        } else {
            // Tier 1 friendly visual math
            let d0 = ((ch * 3 + 2) % 7) + 2
            let d1 = ((ch * 5 + 4) % 7) + 2
            let d2 = ((ch * 7 + 1) % 7) + 2
            let a0 = max(1, d0 - 2), b0 = d0 - a0
            let a1 = max(1, d1 - 3), b1 = d1 - a1
            let eqs = ["\(a0) + \(b0) = ?", "\(a1) + \(b1) = ?", "\(d2 + 2) − 2 = ?"]
            let code = [d0, d1, d2]
            let cs = code.map(String.init).joined(separator: " - ")
            return DoorsPuzzleSpec(
                kind: .digitLock,
                badge: KText("🔢 Math Lock", "🔢 数学密码"),
                prompt: KText("Solve each equation left-to-right for the 3-digit lock!", "从左到右算出每道算式，拨出 3 位密码！"),
                clueText: KText(eqs.joined(separator: "  ·  "), eqs.joined(separator: "  ·  ")),
                answerCheat: KText("Dial \(cs)!", "拨出密码 \(cs)！"),
                digitCode: code,
                equations: eqs
            )
        }
    }

    private static func buildSequencePuzzle(ch: Int) -> DoorsPuzzleSpec {
        // Every answer fits cleanly on 2-digit or 3-digit dial (no ambiguity!)
        let bank: [(String, [Int], KText)] = [
            ("2, 4, 6, 8, [??]  (+2 each)", [1, 0], KText("Add 2 each step → 10!", "每次加 2 → 10！")),
            ("5, 10, 15, 20, [??]  (+5 each)", [2, 5], KText("Count by 5s → 25!", "5 的倍数 → 25！")),
            ("3, 6, 12, 24, [??]  (×2 each)", [4, 8], KText("Double each time → 48!", "每次翻倍 → 48！")),
            ("1, 2, 4, 7, 11, [??]  (+1,+2,+3,+4,+5)", [1, 6], KText("Add 5 next → 16!", "差值递增 +5 → 16！")),
            ("1, 4, 9, 16, 25, [??]  (Squares n²)", [3, 6], KText("6 × 6 = 36!", "6 的平方 → 36！")),
            ("2, 3, 5, 8, 13, 21, [??]  (Sum prev 2)", [3, 4], KText("13 + 21 = 34!", "前两项相加 → 34！")),
            ("100, 88, 76, 64, [??]  (−12 each)", [5, 2], KText("64 − 12 = 52!", "每次减 12 → 52！")),
            ("2, 6, 18, 54, [???]  (×3 each)", [1, 6, 2], KText("54 × 3 = 162!", "每次乘 3 → 162！")),
            ("3, 7, 15, 31, 63, [???]  (×2 + 1)", [1, 2, 7], KText("63 × 2 + 1 = 127!", "乘 2 加 1 → 127！")),
            ("5, 11, 23, 47, 95, [???]  (×2 + 1)", [1, 9, 1], KText("95 × 2 + 1 = 191!", "乘 2 加 1 → 191！"))
        ]
        let item = bank[ch % bank.count]
        let cs = item.1.map(String.init).joined(separator: " - ")
        return DoorsPuzzleSpec(
            kind: .sequenceLock,
            badge: KText("📈 Pattern", "📈 数列推理"),
            prompt: KText("Deduce the missing number in the sequence!", "找出数列规律，拨出缺失的数字！"),
            clueText: KText("📈 " + item.0, "📈 " + item.0),
            answerCheat: KText("\(item.2.en) Dial \(cs)!", "\(item.2.zh) 拨入 \(cs)！"),
            digitCode: item.1,
            equations: [item.0]
        )
    }

    private static func buildWordPuzzle(ch: Int) -> DoorsPuzzleSpec {
        let entry = wordBank[ch % wordBank.count]
        let letters = Array(entry.0).map(String.init)
        let alpha = Array("ABCDEFGHIKLMNOPRSTUVW").map(String.init)
        var wheels: [[String]] = []
        var target: [Int] = []
        for (idx, chLetter) in letters.enumerated() {
            var ring: [String] = []
            var cursor = (ch * 3 + idx * 5) % alpha.count
            while ring.count < 4 {
                let cand = alpha[cursor % alpha.count]
                if cand != chLetter && !ring.contains(cand) { ring.append(cand) }
                cursor += 2
            }
            let pos = ((ch + idx) % 4) + 1 // 1..4 so initial index 0 NEVER matches!
            ring.insert(chLetter, at: pos)
            wheels.append(ring)
            target.append(pos)
        }
        return DoorsPuzzleSpec(
            kind: .wordLock,
            badge: KText("🔤 Cryptex", "🔤 单词转轮"),
            prompt: entry.1,
            clueText: KText("🔤 Riddle (\(letters.count) letters): \(entry.1.en)", "🔤 英文谜语（\(letters.count)字母）：\(entry.1.zh)"),
            answerCheat: KText("Spin wheels to spell \(entry.0)!", "转轮拼出单词 \(entry.0)！"),
            wordWheels: wheels,
            wordTarget: target,
            wordAnswer: entry.0
        )
    }

    private static func buildPipePuzzle(ch: Int) -> DoorsPuzzleSpec {
        let spec = makePipeSpec(variant: ch)
        return DoorsPuzzleSpec(
            kind: .pipeConnect,
            badge: KText("🔧 Pipe Grid", "🔧 旋转水管"),
            prompt: KText("Tap pipes to rotate & connect ⚡ Power (top-left) to 🔓 Lock (bottom-right)!", "点击旋转管道，把左上角 ⚡ 电源连通到右下角 🔓 门锁！"),
            clueText: KText("🔧 \(spec.gridSize)×\(spec.gridSize) Circuit: Rotate tiles so power flows continuously to 🔓!", "🔧 \(spec.gridSize)×\(spec.gridSize) 电路图：旋转管道连通电流至 🔓！"),
            answerCheat: KText("Keep rotating disconnected tiles until the golden power beam reaches 🔓!", "旋转未通电的拐角或直管，让金色电流一路连到右下角 🔓！"),
            pipeSpec: spec
        )
    }

    private static func buildGearPuzzle(ch: Int, extraHard: Bool = false) -> DoorsPuzzleSpec {
        let spec = makeGearSpec(ch: ch, extraHard: extraHard)
        let tapDesc = spec.solutionTaps.map { "#\($0 + 1)" }.joined(separator: " → ")
        return DoorsPuzzleSpec(
            kind: .gearSync,
            badge: KText("⚙️ Gear Sync", "⚙️ 联动齿轮"),
            prompt: KText("Turning a gear also rotates its neighbor! Align ALL \(spec.count) gears to ★ (12 o'clock).", "转动一个齿轮会带动相邻齿轮！把全部 \(spec.count) 个齿轮对齐到 ★（12点方向）！"),
            clueText: KText("⚙️ Coupled Clockwork: Gear \(spec.count) links back to Gear 1!", "⚙️ 咬合齿轮原理：每个齿轮都会顺带推动下一个齿轮！"),
            answerCheat: KText("Tap gears in order: \(tapDesc)!", "按顺序点击齿轮：\(tapDesc)！"),
            gearSpec: spec
        )
    }

    private static func buildMazePuzzle(ch: Int) -> DoorsPuzzleSpec {
        let spec = mazeSpecs[ch % mazeSpecs.count]
        let hasStar = spec.starRow >= 0
        return DoorsPuzzleSpec(
            kind: .mazeGrid,
            badge: KText("🤖 Maze", "🤖 迷宫导航"),
            prompt: hasStar
                ? KText("Guide 🤖 around walls to grab ⭐ Star FIRST, then reach 🏁 Exit!", "控制 🤖 绕过墙壁，先吃掉 ⭐ 星星，再抵达 🏁 终点！")
                : KText("Guide 🤖 around the 🧱 walls to reach the 🏁 Exit!", "控制 🤖 绕过 🧱 障碍墙抵达 🏁 终点！"),
            clueText: KText("🗺️ \(spec.size)×\(spec.size) Robot Maze\(hasStar ? " (Collect ⭐ first!)" : "")", "🗺️ \(spec.size)×\(spec.size) 机器人迷宫\(hasStar ? "（需先拿 ⭐！）" : "")"),
            answerCheat: KText("Move path: \(spec.solutionDirs)", "推荐路线：\(spec.solutionDirs)"),
            mazeSpec: spec
        )
    }

    private static func buildBreakerOrLightsOut(ch: Int, forceCoupled: Bool = false) -> DoorsPuzzleSpec {
        if forceCoupled || ch >= 4 {
            let lo = makeLightsOutSpec(ch: ch, extraHard: forceCoupled)
            let ans = lo.solution.map { "#\($0 + 1)" }.joined(separator: ", ")
            return DoorsPuzzleSpec(
                kind: .lightsOut,
                badge: KText("💡 Lights-Out", "💡 联动熄灯"),
                prompt: KText("COUPLED CIRCUIT: Toggling a switch ALSO flips its neighbors! Light ALL \(lo.count) bulbs 💡!", "联动电路：拨动任意开关会同时翻转左右邻居！点亮全部 \(lo.count) 盏灯 💡！"),
                clueText: KText("⚡ Coupled Breaker Rule: Flipping #i toggles #(i-1), #i, #(i+1)!", "⚡ 联动开关规律：点第 i 个会联动翻转左右相邻开关！"),
                answerCheat: KText("Press switches \(ans) to light all bulbs!", "依次按下开关 \(ans) 即可全亮！"),
                switchCount: lo.count,
                switchCoupled: true,
                switchInitial: lo.initial,
                switchTarget: Array(repeating: true, count: lo.count)
            )
        } else {
            // Tier 1-2 Logic Constraint Breakers (real deduction — NOT copying ON/OFF!)
            let rules: [([Bool], KText, KText)] = [
                ([true, false, true, true],
                 KText("Exactly 3 switches ON · Yellow is OFF!", "正好 3 个开关打开 · 黄色必须关闭！"),
                 KText("Red ON, Yellow OFF, Blue ON, Green ON", "红开、黄关、蓝开、绿开")),
                ([false, true, true, false],
                 KText("Exactly 2 switches ON · ONLY the middle two (Yellow & Blue)!", "正好 2 个开关打开 · 仅开启中间两个（黄与蓝）！"),
                 KText("Red OFF, Yellow ON, Blue ON, Green OFF", "红关、黄开、蓝开、绿关")),
                ([true, true, false, true],
                 KText("All switches ON EXCEPT Blue!", "除了蓝色关闭外，其余 3 个全部打开！"),
                 KText("Red ON, Yellow ON, Blue OFF, Green ON", "红开、黄开、蓝关、绿开")),
                ([false, true, false, true],
                 KText("Alternate starting OFF: OFF · ON · OFF · ON!", "从关闭开始交替排列：关 · 开 · 关 · 开！"),
                 KText("Red OFF, Yellow ON, Blue OFF, Green ON", "红关、黄开、蓝关、绿开"))
            ]
            let r = rules[ch % rules.count]
            return DoorsPuzzleSpec(
                kind: .lightsOut,
                badge: KText("⚡ Circuit", "⚡ 逻辑电路"),
                prompt: r.1,
                clueText: KText("⚡ Logic Rule: \(r.1.en)", "⚡ 电路逻辑：\(r.1.zh)"),
                answerCheat: KText("Set: \(r.2.en)!", "设置：\(r.2.zh)！"),
                switchCount: 4,
                switchCoupled: false,
                switchInitial: [false, false, false, false],
                switchTarget: r.0
            )
        }
    }

    private static func buildTargetSum(ch: Int) -> DoorsPuzzleSpec {
        // Tier 1-2: 4 weights; Tier 3-4: 5 weights; Tier 5: 6 weights + EXACT 3 pieces!
        let presets: [([Int], Int, Int, String, String)] = [
            ([2, 4, 6, 9], 13, 0, "g", "4 + 9 = 13 g"),
            ([3, 5, 7, 10], 15, 0, "mL", "5 + 10 = 15 mL"),
            ([5, 10, 15, 25], 35, 0, "¢", "10 + 25 = 35 ¢"),
            ([2, 6, 8, 11], 17, 0, "g", "6 + 11 = 17 g"),
            ([3, 5, 8, 12, 14], 23, 0, "L", "3 + 8 + 12 = 23 L"),
            ([4, 7, 9, 13, 18], 27, 0, "¢", "9 + 18 = 27 ¢"),
            ([3, 6, 11, 14, 19], 31, 0, "g", "6 + 11 + 14 = 31 g"),
            ([5, 8, 12, 17, 21], 34, 0, "mL", "5 + 8 + 21 = 34 mL"),
            ([4, 7, 11, 13, 16, 20], 31, 3, "g", "4 + 11 + 16 = 31 g (3 pieces)"),
            ([6, 9, 12, 15, 19, 24], 45, 3, "¢", "6 + 15 + 24 = 45 ¢ (3 pieces)")
        ]
        let p = presets[ch % presets.count]
        let exactNoteEN = p.2 > 0 ? " using EXACTLY \(p.2) pieces" : ""
        let exactNoteZH = p.2 > 0 ? "（必须恰好选 \(p.2) 块！）" : ""
        return DoorsPuzzleSpec(
            kind: .targetSum,
            badge: KText("⚖️ Balance", "⚖️ 精密配平"),
            prompt: KText("Select pieces adding to EXACTLY \(p.1) \(p.3)\(exactNoteEN)!", "点选总和正好等于 \(p.1) \(p.3) 的组合\(exactNoteZH)！"),
            clueText: KText("⚖️ Target: \(p.1) \(p.3)\(exactNoteEN)", "⚖️ 目标：\(p.1) \(p.3)\(exactNoteZH)"),
            answerCheat: KText("Pick \(p.4)!", "选择 \(p.4)！"),
            sumValues: p.0,
            sumTarget: p.1,
            sumExactCount: p.2,
            sumUnit: p.3
        )
    }

    private static func buildLogicPick(ch: Int) -> DoorsPuzzleSpec {
        let bank = logicBanks[ch % logicBanks.count]
        let rightEN = bank.1.filter { $0.isCorrect }.map { $0.label.en }.joined(separator: ", ")
        let rightZH = bank.1.filter { $0.isCorrect }.map { $0.label.zh }.joined(separator: "、")
        return DoorsPuzzleSpec(
            kind: .logicPick,
            badge: KText("🧠 Logic", "🧠 百科推理"),
            prompt: bank.0,
            clueText: bank.0,
            answerCheat: KText("Select: \(rightEN)!", "只选择：\(rightZH)！"),
            logicOptions: bank.1
        )
    }

    private static func buildVarietySlot8(ch: Int) -> DoorsPuzzleSpec {
        let mod = ch % 3
        if mod == 0 {
            // Color Sequence (Ch 0: 4 direct; Ch 3: 5 REVERSE!; Ch 6/9: 6 REVERSE!)
            let cDots = ["🔴", "🔵", "🟡", "🟢", "🟣"]
            let cEN = ["Red", "Blue", "Yellow", "Green", "Purple"]
            let cZH = ["红", "蓝", "黄", "绿", "紫"]
            let len = ch == 0 ? 4 : (ch >= 6 ? 6 : 5)
            let reverse = ch >= 3
            var clueSeq: [Int] = []
            for k in 0..<len { clueSeq.append((ch * 2 + k * 3 + 1) % 5) }
            let target = reverse ? Array(clueSeq.reversed()) : clueSeq
            let clueVis = clueSeq.map { cDots[$0] }.joined(separator: " → ")
            let ansEN = target.map { cEN[$0] }.joined(separator: " → ")
            let ansZH = target.map { cZH[$0] }.joined(separator: " → ")
            let twist = reverse
                ? KText("🔄 REVERSE ORDER! Tap from RIGHT to LEFT!", "🔄 倒序机关！请把线索颜色从右往左倒着点！")
                : KText("Tap the crystal colors in order!", "按顺序点击彩色宝石！")
            return DoorsPuzzleSpec(
                kind: .colorSequence,
                badge: KText(reverse ? "💎 Reverse" : "💎 Gems", reverse ? "💎 倒序宝石" : "💎 彩色宝石"),
                prompt: twist,
                clueText: KText("\(clueVis)\(reverse ? "  (🔄 Reverse!)" : "")", "\(clueVis)\(reverse ? "（🔄 倒序！）" : "")"),
                answerCheat: KText("Tap \(ansEN)!", "依次点击：\(ansZH)！"),
                colorSeq: target,
                colorTwist: twist
            )
        } else if mod == 1 {
            // Music Notes (Ch 1: 4 notes; Ch 4: 5 notes REVERSE; Ch 7: 6-key melody)
            let noteNames = ["Do(C)", "Re(D)", "Mi(E)", "Fa(F)", "Sol(G)", "La(A)"]
            let keyCount = ch >= 7 ? 6 : 5
            let len = ch == 1 ? 4 : (ch >= 7 ? 6 : 5)
            let reverse = ch >= 4
            var clueSeq: [Int] = []
            for k in 0..<len { clueSeq.append((ch + k * 2 + (k % 2)) % keyCount) }
            let target = reverse ? Array(clueSeq.reversed()) : clueSeq
            let clueStr = clueSeq.map { noteNames[$0] }.joined(separator: " → ")
            let ansStr = target.map { noteNames[$0] }.joined(separator: " → ")
            return DoorsPuzzleSpec(
                kind: .musicNotes,
                badge: KText("🎵 Chime", "🎵 音乐机关"),
                prompt: reverse
                    ? KText("🔄 ECHO TWIST: Play the melody BACKWARDS!", "🔄 回声反转：把乐谱旋律倒着敲一遍！")
                    : KText("Play the chime notes in exact order!", "按乐谱顺序敲响音阶琴键！"),
                clueText: KText("🎵 \(clueStr)\(reverse ? " (🔄 Backwards!)" : "")", "🎵 \(clueStr)\(reverse ? "（🔄 倒弹！）" : "")"),
                answerCheat: KText("Play \(ansStr)!", "依次敲击：\(ansStr)！"),
                noteSeq: target,
                noteCount: keyCount
            )
        } else {
            // Mirror Symmetry / Flip / Shift Cipher!
            let pools = [
                ["☀️", "⭐", "💎", "🌈"],
                ["🌸", "🦋", "🍀", "🐝"],
                ["⚓", "🐚", "⭐", "🐠"],
                ["🎵", "🎹", "🔔", "🎺"]
            ]
            let pool = pools[ch % pools.count]
            let rows = ch >= 5 ? 4 : 3
            let mode = ch >= 8 ? 2 : (ch >= 5 ? 1 : 0) // 0=Mirror, 1=Upside-Down Flip, 2=Next-in-Cycle Shift
            var left: [Int] = []
            for r in 0..<rows { left.append(((ch + r) % 3) + 1) } // 1..3
            let target: [Int]
            let modeLbl: KText
            if mode == 0 {
                target = left
                modeLbl = KText("🪞 Mirror Right = Left!", "🪞 左右镜面对称！")
            } else if mode == 1 {
                target = Array(left.reversed())
                modeLbl = KText("🙃 Upside-Down Mirror (Flip Top ↔ Bottom)!", "🙃 上下倒置对称（把左边上下颠倒填在右边）！")
            } else {
                target = left.map { ($0 % 3) + 1 } // shifts 1->2, 2->3, 3->1 (never 0!)
                modeLbl = KText("🔁 Cycle Shift: Each Right tile = NEXT icon in \(pool[1])→\(pool[2])→\(pool[3])→\(pool[1])!", "🔁 循环移位：右侧每格选左侧的下一个图案 \(pool[1])→\(pool[2])→\(pool[3])→\(pool[1])！")
            }
            let ansVis = target.map { pool[$0] }.joined(separator: " / ")
            return DoorsPuzzleSpec(
                kind: .mirrorGrid,
                badge: KText("🪞 Symmetry", "🪞 镜像彩砖"),
                prompt: modeLbl,
                clueText: modeLbl,
                answerCheat: KText("Set Right column top-to-bottom: \(ansVis)!", "右侧从上到下设为：\(ansVis)！"),
                mirrorPool: pool,
                mirrorLeft: left,
                mirrorTarget: target,
                mirrorModeLabel: modeLbl
            )
        }
    }

    private static func buildLevel(_ id: Int) -> DoorsLevelDef {
        let ch = (id - 1) / 10 // 0...9
        let slot = (id - 1) % 10 // 0...9
        let isBoss = (slot == 9)
        let sceneKey = chapterSceneMatrix[ch][slot]
        let tpl = templates[sceneKey]!
        let tool = toolCatalog[(ch * 3 + slot) % toolCatalog.count]
        let chTitle = chapterTitles[ch]
        let accent = isBoss ? "D99B00" : chapterAccents[ch]
        let tint = chapterTints[ch]
        let diff = DoorsDifficulty(rawValue: min(5, (id - 1) / 20 + 1)) ?? .master

        let roomTitle = isBoss
            ? KText("Boss #\(id) · \(tpl.roomType.en)", "第 \(id) 关 Boss · \(tpl.roomType.zh)")
            : KText("Room \(String(format: "%02d", id)) · \(tpl.roomType.en)", "第 \(String(format: "%02d", id)) 关 · \(tpl.roomType.zh)")

        // Assign 10 genuinely different puzzle mechanics across the 10 slots of every chapter,
        // and escalate structure: Expert/Master rooms (61-100) + ALL Boss Rooms become Dual-Lock 2-Mechanism Rooms!
        if isBoss {
            // Every Boss Room (10, 20, ..., 100) has TWO independent real mechanisms!
            // Mech A (in Clue Spot -> Key Half A): rotates Pipe / Gear / Maze / Lights-Out
            // Mech B (in Safe Spot -> Key Half B): Algebra / Sequence / Word / 4-Digit Vault
            let mechA: DoorsPuzzleSpec
            switch ch % 4 {
            case 0:  mechA = buildPipePuzzle(ch: ch)
            case 1:  mechA = buildGearPuzzle(ch: ch, extraHard: true)
            case 2:  mechA = buildMazePuzzle(ch: ch)
            default: mechA = buildBreakerOrLightsOut(ch: ch, forceCoupled: true)
            }
            let mechB: DoorsPuzzleSpec
            switch ch % 3 {
            case 0:  mechB = buildDigitOrAlgebra(ch: ch, forceAlgebra: true, is4Digit: ch >= 3)
            case 1:  mechB = buildWordPuzzle(ch: ch)
            default: mechB = buildSequencePuzzle(ch: ch)
            }
            return DoorsLevelDef(
                id: id, chapterIndex: ch, chapterTitle: chTitle, wingSubtitle: tint.2,
                tintHex: tint.0, tintOpacity: tint.1, accentHex: accent, difficulty: diff,
                flow: .dualLockCraft, isBoss: true, roomTitle: roomTitle, template: tpl,
                toolEmoji: tool.0, toolName: tool.1, primaryPuzzle: mechB, secondaryPuzzle: mechA
            )
        }

        // Expert & Master chapters (Ch 7-10, Rooms 61-100): slots 3 & 7 also upgrade into 2-Lock Crafting Rooms!
        let dualExpert = (ch >= 6) && (slot == 3 || slot == 7)
        if dualExpert {
            let mechA = (slot == 3) ? buildMazePuzzle(ch: ch) : buildPipePuzzle(ch: ch)
            let mechB = (slot == 3) ? buildWordPuzzle(ch: ch) : buildDigitOrAlgebra(ch: ch, forceAlgebra: true, is4Digit: true)
            return DoorsLevelDef(
                id: id, chapterIndex: ch, chapterTitle: chTitle, wingSubtitle: tint.2,
                tintHex: tint.0, tintOpacity: tint.1, accentHex: accent, difficulty: diff,
                flow: .dualLockCraft, isBoss: false, roomTitle: roomTitle, template: tpl,
                toolEmoji: tool.0, toolName: tool.1, primaryPuzzle: mechB, secondaryPuzzle: mechA
            )
        }

        let primary: DoorsPuzzleSpec
        let flow: DoorsRoomFlow
        switch slot {
        case 0:
            primary = buildDigitOrAlgebra(ch: ch, forceAlgebra: ch >= 2, is4Digit: ch >= 5)
            flow = ch >= 2 ? .clueSynthesis : .toolClueSafe
        case 1:
            primary = buildPipePuzzle(ch: ch)
            flow = .directMechanism
        case 2:
            primary = buildWordPuzzle(ch: ch)
            flow = .toolClueSafe
        case 3:
            primary = buildMazePuzzle(ch: ch)
            flow = .directMechanism
        case 4:
            primary = buildTargetSum(ch: ch)
            flow = .clueSynthesis
        case 5:
            primary = buildGearPuzzle(ch: ch)
            flow = .directMechanism
        case 6:
            primary = buildBreakerOrLightsOut(ch: ch)
            flow = ch >= 4 ? .directMechanism : .toolClueSafe
        case 7:
            primary = (ch % 2 == 0) ? buildSequencePuzzle(ch: ch) : buildLogicPick(ch: ch)
            flow = .clueSynthesis
        default: // slot 8
            primary = buildVarietySlot8(ch: ch)
            flow = .toolClueSafe
        }

        return DoorsLevelDef(
            id: id, chapterIndex: ch, chapterTitle: chTitle, wingSubtitle: tint.2,
            tintHex: tint.0, tintOpacity: tint.1, accentHex: accent, difficulty: diff,
            flow: flow, isBoss: false, roomTitle: roomTitle, template: tpl,
            toolEmoji: tool.0, toolName: tool.1, primaryPuzzle: primary, secondaryPuzzle: nil
        )
    }
}
