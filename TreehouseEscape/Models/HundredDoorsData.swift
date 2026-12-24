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

enum DoorsPuzzleKind: String, Codable {
    case digitLock      // 3-digit (Ch 1-5) or 4-digit (Ch 6-10) rotating dial lock
    case colorSequence  // 4- or 5-color crystal sequence pad
    case switchPanel    // 4-switch breaker ON/OFF wire diagram
    case targetSum      // 4 toggleable weights/coins/vials summing to exact target
    case musicNotes     // 4- or 5-note marimba/piano chime melody
    case symbolWheel    // 3- or 4-slot symbol tumbler lock
    case arrowCode      // 4- or 5-step directional keypad
    case logicPick      // Pick exact 3 matching objects out of 5
    case mirrorGrid     // 3-row stained-glass mirror symmetry tiles
    case bossDualLock   // Every 10th room: 4-digit Boss Vault + Two-Half Key Assembly
}

struct DoorsLogicOption {
    let emoji: String
    let label: KText
    let isCorrect: Bool
}

struct DoorsLevelDef: Identifiable {
    let id: Int // 1...100
    let chapterIndex: Int // 0...9
    let chapterTitle: KText
    let accentHex: String
    let roomTitle: KText
    let isBoss: Bool
    let template: DoorsSceneTemplate
    let toolEmoji: String
    let toolName: KText
    let clueSummary: KText
    let clueDetail: KText
    let puzzleKind: DoorsPuzzleKind

    // Puzzle payload (only fields matching puzzleKind are used)
    let digitCode: [Int]              // digitLock & bossDualLock
    let colorSeq: [Int]               // colorSequence (0:Red, 1:Blue, 2:Yellow, 3:Green, 4:Purple)
    let switchTarget: [Bool]          // switchPanel (4 switches)
    let sumValues: [Int]              // targetSum (4 options)
    let sumTarget: Int                // targetSum exact sum
    let sumUnit: String               // "g", "mL", "¢", "L"
    let noteSeq: [Int]                // musicNotes (0:C, 1:D, 2:E, 3:G, 4:C5)
    let symbolPool: [String]          // symbolWheel (4 emojis)
    let symbolTarget: [Int]           // symbolWheel (3 or 4 indices)
    let arrowSeq: [Int]               // arrowCode (0:Up, 1:Right, 2:Down, 3:Left)
    let logicPrompt: KText            // logicPick
    let logicOptions: [DoorsLogicOption]
    let mirrorPool: [String]          // mirrorGrid (4 emojis)
    let mirrorTarget: [Int]           // mirrorGrid (3 indices in 1...3)
    let answerCheat: KText            // Pip Step 3 exact answer
}

enum HundredDoorsCatalog {
    static let chapterTitles: [KText] = [
        KText("Ch. 1 · Sunny Home & Attic", "第 1 章 · 阳光家园与阁楼"),
        KText("Ch. 2 · School & Library Wing", "第 2 章 · 校园与图书走廊"),
        KText("Ch. 3 · Bakery & Ice Cream Row", "第 3 章 · 面包店与冰淇淋屋"),
        KText("Ch. 4 · Toy Maker's Workshop", "第 4 章 · 木工玩具工坊"),
        KText("Ch. 5 · Ocean Aquarium Hall", "第 5 章 · 海底珊瑚水族馆"),
        KText("Ch. 6 · Scenic Express Train", "第 6 章 · 复古观光特快列车"),
        KText("Ch. 7 · Greenhouse & Pet Plaza", "第 7 章 · 阳光温室与萌宠街"),
        KText("Ch. 8 · Science Discovery Lab", "第 8 章 · 儿童科学探索馆"),
        KText("Ch. 9 · Art & Toy Gallery", "第 9 章 · 艺术画廊与玩具厅"),
        KText("Ch. 10 · Clocktower Castle Finale", "第 10 章 · 钟楼城堡终极百门")
    ]

    static let chapterAccents: [String] = [
        "2EA86F", "8F5CE0", "E65A8C", "E57038", "1FA389",
        "4C7CF3", "35A854", "3B6EE8", "F08C00", "D99B00"
    ]

    static let templates: [String: DoorsSceneTemplate] = [
        "bed_w1": DoorsSceneTemplate(
            imageName: "bed_w1",
            roomType: KText("Sunny Bedroom", "阳光卧室"),
            clueSpotLabel: KText("Window Frame", "窗台线索"),
            safeSpotLabel: KText("Desk Safe", "床头密码盒"),
            doorLabel: KText("Bedroom Door", "卧室出口门"),
            toolPos: CGPoint(x: 0.42, y: 0.68),
            clueRect: DoorsHotspotRect(x: 0.245, y: 0.44, rw: 0.24, rh: 0.48),
            safeRect: DoorsHotspotRect(x: 0.50, y: 0.77, rw: 0.20, rh: 0.22),
            doorRect: DoorsHotspotRect(x: 0.785, y: 0.51, rw: 0.21, rh: 0.66)
        ),
        "cls_w1": DoorsSceneTemplate(
            imageName: "cls_w1",
            roomType: KText("Sunny Classroom", "阳光教室"),
            clueSpotLabel: KText("Green Chalkboard", "绿黑板线索"),
            safeSpotLabel: KText("Supply Lockbox", "课桌机关盒"),
            doorLabel: KText("Hallway Door", "教室出口门"),
            toolPos: CGPoint(x: 0.56, y: 0.72),
            clueRect: DoorsHotspotRect(x: 0.35, y: 0.38, rw: 0.42, rh: 0.42),
            safeRect: DoorsHotspotRect(x: 0.34, y: 0.78, rw: 0.24, rh: 0.22),
            doorRect: DoorsHotspotRect(x: 0.78, y: 0.50, rw: 0.22, rh: 0.72)
        ),
        "hom_w1": DoorsSceneTemplate(
            imageName: "hom_w1",
            roomType: KText("Family Living Room", "温馨客厅"),
            clueSpotLabel: KText("Wall Poster", "墙面海报"),
            safeSpotLabel: KText("Cabinet Lock", "边柜密码锁"),
            doorLabel: KText("Patio Door", "花园出口门"),
            toolPos: CGPoint(x: 0.52, y: 0.78),
            clueRect: DoorsHotspotRect(x: 0.315, y: 0.38, rw: 0.28, rh: 0.32),
            safeRect: DoorsHotspotRect(x: 0.33, y: 0.75, rw: 0.26, rh: 0.24),
            doorRect: DoorsHotspotRect(x: 0.735, y: 0.51, rw: 0.22, rh: 0.68)
        ),
        "lib_w1": DoorsSceneTemplate(
            imageName: "lib_w1",
            roomType: KText("Neighborhood Library", "社区图书馆"),
            clueSpotLabel: KText("Story Wall Clocks", "墙面挂钟"),
            safeSpotLabel: KText("Bench Lockbox", "书凳密码箱"),
            doorLabel: KText("Oak Exit Door", "橡木出口门"),
            toolPos: CGPoint(x: 0.16, y: 0.78),
            clueRect: DoorsHotspotRect(x: 0.335, y: 0.33, rw: 0.36, rh: 0.22),
            safeRect: DoorsHotspotRect(x: 0.35, y: 0.70, rw: 0.30, rh: 0.26),
            doorRect: DoorsHotspotRect(x: 0.69, y: 0.50, rw: 0.25, rh: 0.78)
        ),
        "grn_w1": DoorsSceneTemplate(
            imageName: "grn_w1",
            roomType: KText("Glass Greenhouse", "阳光温室"),
            clueSpotLabel: KText("Windowsill Pots", "窗台花盆"),
            safeSpotLabel: KText("Seed Lockbox", "窗下种子盒"),
            doorLabel: KText("Glass Door", "温室推拉门"),
            toolPos: CGPoint(x: 0.49, y: 0.76),
            clueRect: DoorsHotspotRect(x: 0.285, y: 0.52, rw: 0.34, rh: 0.34),
            safeRect: DoorsHotspotRect(x: 0.28, y: 0.82, rw: 0.26, rh: 0.20),
            doorRect: DoorsHotspotRect(x: 0.745, y: 0.49, rw: 0.32, rh: 0.76)
        ),
        "art_w1": DoorsSceneTemplate(
            imageName: "art_w1",
            roomType: KText("Art & Music Studio", "艺术画室"),
            clueSpotLabel: KText("Framed Canvases", "墙面几何画"),
            safeSpotLabel: KText("Easel Supply Box", "画架密码箱"),
            doorLabel: KText("Balcony Door", "画室阳台门"),
            toolPos: CGPoint(x: 0.88, y: 0.66),
            clueRect: DoorsHotspotRect(x: 0.32, y: 0.37, rw: 0.38, rh: 0.30),
            safeRect: DoorsHotspotRect(x: 0.15, y: 0.70, rw: 0.22, rh: 0.28),
            doorRect: DoorsHotspotRect(x: 0.67, y: 0.49, rw: 0.22, rh: 0.72)
        ),
        "bak_w1": DoorsSceneTemplate(
            imageName: "bak_w1",
            roomType: KText("Corner Bakery", "街角面包店"),
            clueSpotLabel: KText("Pastry Case", "甜品橱窗"),
            safeSpotLabel: KText("Counter Safe", "吧台密码盒"),
            doorLabel: KText("Bakery Door", "薄荷绿店门"),
            toolPos: CGPoint(x: 0.90, y: 0.78),
            clueRect: DoorsHotspotRect(x: 0.255, y: 0.54, rw: 0.36, rh: 0.50),
            safeRect: DoorsHotspotRect(x: 0.46, y: 0.83, rw: 0.22, rh: 0.18),
            doorRect: DoorsHotspotRect(x: 0.75, y: 0.50, rw: 0.23, rh: 0.76)
        ),
        "mus_w1": DoorsSceneTemplate(
            imageName: "mus_w1",
            roomType: KText("Science Museum", "科学博物馆"),
            clueSpotLabel: KText("Fossil Display", "化石展柜"),
            safeSpotLabel: KText("Stone Pedestal", "石雕暗格"),
            doorLabel: KText("Museum Exit", "展厅出口门"),
            toolPos: CGPoint(x: 0.51, y: 0.56),
            clueRect: DoorsHotspotRect(x: 0.265, y: 0.54, rw: 0.30, rh: 0.62),
            safeRect: DoorsHotspotRect(x: 0.51, y: 0.75, rw: 0.18, rh: 0.26),
            doorRect: DoorsHotspotRect(x: 0.755, y: 0.56, rw: 0.22, rh: 0.64)
        ),
        "pet_w1": DoorsSceneTemplate(
            imageName: "pet_w1",
            roomType: KText("Cozy Pet Shop", "萌宠小店"),
            clueSpotLabel: KText("Pet Toy Shelf", "玩具陈列架"),
            safeSpotLabel: KText("Treat Lockbox", "地板零食盒"),
            doorLabel: KText("Yellow Park Door", "黄色花园门"),
            toolPos: CGPoint(x: 0.10, y: 0.78),
            clueRect: DoorsHotspotRect(x: 0.32, y: 0.60, rw: 0.34, rh: 0.50),
            safeRect: DoorsHotspotRect(x: 0.55, y: 0.82, rw: 0.18, rh: 0.18),
            doorRect: DoorsHotspotRect(x: 0.74, y: 0.52, rw: 0.22, rh: 0.74)
        ),
        "door_attic": DoorsSceneTemplate(
            imageName: "door_attic",
            roomType: KText("Attic Observatory", "阁楼观星室"),
            clueSpotLabel: KText("Telescope & Star Map", "望远镜与星图"),
            safeSpotLabel: KText("Padlock Trunk", "木质密码宝箱"),
            doorLabel: KText("Arched Oak Door", "拱形橡木门"),
            toolPos: CGPoint(x: 0.42, y: 0.61),
            clueRect: DoorsHotspotRect(x: 0.17, y: 0.45, rw: 0.24, rh: 0.50),
            safeRect: DoorsHotspotRect(x: 0.40, y: 0.84, rw: 0.18, rh: 0.22),
            doorRect: DoorsHotspotRect(x: 0.665, y: 0.53, rw: 0.18, rh: 0.52)
        ),
        "door_toy": DoorsSceneTemplate(
            imageName: "door_toy",
            roomType: KText("Toy Maker Workshop", "木工玩具坊"),
            clueSpotLabel: KText("Tool Pegboard", "挂墙工具板"),
            safeSpotLabel: KText("Iron Lockbox", "桌面金属箱"),
            doorLabel: KText("Red Workshop Door", "红色工坊门"),
            toolPos: CGPoint(x: 0.14, y: 0.68),
            clueRect: DoorsHotspotRect(x: 0.17, y: 0.39, rw: 0.22, rh: 0.36),
            safeRect: DoorsHotspotRect(x: 0.38, y: 0.63, rw: 0.14, rh: 0.16),
            doorRect: DoorsHotspotRect(x: 0.84, y: 0.51, rw: 0.18, rh: 0.66)
        ),
        "door_aqua": DoorsSceneTemplate(
            imageName: "door_aqua",
            roomType: KText("Aquarium Hall", "海底水族馆"),
            clueSpotLabel: KText("Coral Reef Tank", "珊瑚礁水族箱"),
            safeSpotLabel: KText("Dive Chest", "潜水宝藏箱"),
            doorLabel: KText("Submarine Door", "潜艇舱门"),
            toolPos: CGPoint(x: 0.36, y: 0.74),
            clueRect: DoorsHotspotRect(x: 0.26, y: 0.48, rw: 0.42, rh: 0.44),
            safeRect: DoorsHotspotRect(x: 0.49, y: 0.67, rw: 0.14, rh: 0.18),
            doorRect: DoorsHotspotRect(x: 0.81, y: 0.56, rw: 0.20, rh: 0.56)
        ),
        "door_train": DoorsSceneTemplate(
            imageName: "door_train",
            roomType: KText("Express Train Cabin", "观光列车车厢"),
            clueSpotLabel: KText("Train Clock & Window", "车窗与挂钟"),
            safeSpotLabel: KText("Leather Suitcase", "复古密码皮箱"),
            doorLabel: KText("Cabin Sliding Door", "车厢移门"),
            toolPos: CGPoint(x: 0.63, y: 0.75),
            clueRect: DoorsHotspotRect(x: 0.28, y: 0.40, rw: 0.22, rh: 0.30),
            safeRect: DoorsHotspotRect(x: 0.27, y: 0.70, rw: 0.16, rh: 0.22),
            doorRect: DoorsHotspotRect(x: 0.50, y: 0.51, rw: 0.20, rh: 0.62)
        ),
        "door_icecream": DoorsSceneTemplate(
            imageName: "door_icecream",
            roomType: KText("Ice Cream Parlor", "冰淇淋甜品屋"),
            clueSpotLabel: KText("Menu & Jukebox", "点歌机与菜单"),
            safeSpotLabel: KText("Counter Mini Safe", "吧台保险箱"),
            doorLabel: KText("Pink Exit Door", "粉色出口门"),
            toolPos: CGPoint(x: 0.08, y: 0.66),
            clueRect: DoorsHotspotRect(x: 0.43, y: 0.43, rw: 0.28, rh: 0.32),
            safeRect: DoorsHotspotRect(x: 0.175, y: 0.65, rw: 0.12, rh: 0.18),
            doorRect: DoorsHotspotRect(x: 0.89, y: 0.51, rw: 0.16, rh: 0.76)
        ),
        "door_castle": DoorsSceneTemplate(
            imageName: "door_castle",
            roomType: KText("Clocktower Castle Vault", "钟楼城堡密室"),
            clueSpotLabel: KText("Rose Window & Gears", "玫瑰彩窗与齿轮"),
            safeSpotLabel: KText("Carved Boss Chest", "雕花巨型宝箱"),
            doorLabel: KText("Grand Boss Door", "黄金主出口大门"),
            toolPos: CGPoint(x: 0.32, y: 0.66),
            clueRect: DoorsHotspotRect(x: 0.22, y: 0.40, rw: 0.28, rh: 0.48),
            safeRect: DoorsHotspotRect(x: 0.39, y: 0.81, rw: 0.20, rh: 0.26),
            doorRect: DoorsHotspotRect(x: 0.70, y: 0.51, rw: 0.20, rh: 0.54)
        )
    ]

    private static let chapterScenes: [[String]] = [
        ["bed_w1", "hom_w1", "door_attic"],
        ["cls_w1", "lib_w1", "art_w1"],
        ["bak_w1", "door_icecream", "hom_w1"],
        ["door_toy", "bed_w1", "art_w1"],
        ["door_aqua", "grn_w1", "mus_w1"],
        ["door_train", "door_attic", "lib_w1"],
        ["grn_w1", "pet_w1", "bak_w1"],
        ["mus_w1", "cls_w1", "door_aqua"],
        ["art_w1", "door_toy", "door_icecream"],
        ["door_castle", "door_attic", "door_train"]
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

    private static let logicBanks: [(KText, [DoorsLogicOption])] = [
        (KText("Tap ONLY the 3 EVEN numbers!", "只点击 3 个偶数！"), [
            DoorsLogicOption(emoji: "2️⃣", label: KText("Two (2)", "数字 2"), isCorrect: true),
            DoorsLogicOption(emoji: "3️⃣", label: KText("Three (3)", "数字 3"), isCorrect: false),
            DoorsLogicOption(emoji: "6️⃣", label: KText("Six (6)", "数字 6"), isCorrect: true),
            DoorsLogicOption(emoji: "7️⃣", label: KText("Seven (7)", "数字 7"), isCorrect: false),
            DoorsLogicOption(emoji: "8️⃣", label: KText("Eight (8)", "数字 8"), isCorrect: true)
        ]),
        (KText("Tap ONLY the 3 VOWEL letters (A E I O U)!", "只点击 3 个元音字母（A E I O U）！"), [
            DoorsLogicOption(emoji: "🅰️", label: KText("Letter A", "字母 A"), isCorrect: true),
            DoorsLogicOption(emoji: "🅱️", label: KText("Letter B", "字母 B"), isCorrect: false),
            DoorsLogicOption(emoji: "📧", label: KText("Letter E", "字母 E"), isCorrect: true),
            DoorsLogicOption(emoji: "🅾️", label: KText("Letter O", "字母 O"), isCorrect: true),
            DoorsLogicOption(emoji: "🇹", label: KText("Letter T", "字母 T"), isCorrect: false)
        ]),
        (KText("Tap ONLY the 3 sweet FRUITS!", "只点击 3 种水果！"), [
            DoorsLogicOption(emoji: "🍎", label: KText("Apple", "苹果"), isCorrect: true),
            DoorsLogicOption(emoji: "🥕", label: KText("Carrot", "胡萝卜"), isCorrect: false),
            DoorsLogicOption(emoji: "🍌", label: KText("Banana", "香蕉"), isCorrect: true),
            DoorsLogicOption(emoji: "🥦", label: KText("Broccoli", "西兰花"), isCorrect: false),
            DoorsLogicOption(emoji: "🍇", label: KText("Grapes", "葡萄"), isCorrect: true)
        ]),
        (KText("Tap ONLY the 3 vehicles with WHEELS!", "只点击 3 种带轮子的交通工具！"), [
            DoorsLogicOption(emoji: "🚲", label: KText("Bicycle", "自行车"), isCorrect: true),
            DoorsLogicOption(emoji: "⛵", label: KText("Sailboat", "帆船"), isCorrect: false),
            DoorsLogicOption(emoji: "🚂", label: KText("Train", "小火车"), isCorrect: true),
            DoorsLogicOption(emoji: "🎈", label: KText("Balloon", "热气球"), isCorrect: false),
            DoorsLogicOption(emoji: "🚗", label: KText("Car", "小汽车"), isCorrect: true)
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
            DoorsLogicOption(emoji: "🔢", label: KText("12", "12"), isCorrect: false),
            DoorsLogicOption(emoji: "⭐", label: KText("15", "15"), isCorrect: true),
            DoorsLogicOption(emoji: "🎲", label: KText("18", "18"), isCorrect: false),
            DoorsLogicOption(emoji: "🏅", label: KText("25", "25"), isCorrect: true)
        ]),
        (KText("Tap ONLY the 3 LIVING PLANTS!", "只点击 3 种活植物！"), [
            DoorsLogicOption(emoji: "🌻", label: KText("Sunflower", "向日葵"), isCorrect: true),
            DoorsLogicOption(emoji: "🪨", label: KText("Rock", "石头"), isCorrect: false),
            DoorsLogicOption(emoji: "🌵", label: KText("Cactus", "仙人掌"), isCorrect: true),
            DoorsLogicOption(emoji: "🧱", label: KText("Brick", "红砖"), isCorrect: false),
            DoorsLogicOption(emoji: "🌲", label: KText("Pine Tree", "松树"), isCorrect: true)
        ]),
        (KText("Tap ONLY the 3 MAGNETIC iron/steel items!", "只点击 3 件能被磁铁吸住的铁钢物品！"), [
            DoorsLogicOption(emoji: "📎", label: KText("Paperclip", "回形针"), isCorrect: true),
            DoorsLogicOption(emoji: "🟨", label: KText("Wood Block", "木方块"), isCorrect: false),
            DoorsLogicOption(emoji: "🔩", label: KText("Steel Bolt", "钢螺栓"), isCorrect: true),
            DoorsLogicOption(emoji: "🧽", label: KText("Eraser", "橡皮擦"), isCorrect: false),
            DoorsLogicOption(emoji: "🗝️", label: KText("Iron Key", "铁钥匙"), isCorrect: true)
        ]),
        (KText("Tap ONLY the 3 MUSICAL instruments!", "只点击 3 件乐器！"), [
            DoorsLogicOption(emoji: "🎹", label: KText("Piano", "钢琴"), isCorrect: true),
            DoorsLogicOption(emoji: "🎨", label: KText("Palette", "调色盘"), isCorrect: false),
            DoorsLogicOption(emoji: "🎸", label: KText("Guitar", "吉他"), isCorrect: true),
            DoorsLogicOption(emoji: "✂️", label: KText("Scissors", "剪刀"), isCorrect: false),
            DoorsLogicOption(emoji: "🥁", label: KText("Drum", "小鼓"), isCorrect: true)
        ]),
        (KText("Tap ONLY the 3 Solar System PLANETS!", "只点击 3 颗太阳系行星！"), [
            DoorsLogicOption(emoji: "🌍", label: KText("Earth", "地球"), isCorrect: true),
            DoorsLogicOption(emoji: "🌙", label: KText("Moon", "月球"), isCorrect: false),
            DoorsLogicOption(emoji: "🔴", label: KText("Mars", "火星"), isCorrect: true),
            DoorsLogicOption(emoji: "☄️", label: KText("Comet", "彗星"), isCorrect: false),
            DoorsLogicOption(emoji: "🪐", label: KText("Saturn", "土星"), isCorrect: true)
        ])
    ]

    static let allLevels: [DoorsLevelDef] = (1...100).map { buildLevel($0) }

    static func level(_ id: Int) -> DoorsLevelDef {
        let clamped = max(1, min(100, id))
        return allLevels[clamped - 1]
    }

    private static func buildLevel(_ id: Int) -> DoorsLevelDef {
        let ch = (id - 1) / 10 // 0...9
        let slot = (id - 1) % 10 // 0...9
        let isBoss = (slot == 9)
        let sceneKey = isBoss ? "door_castle" : chapterScenes[ch][slot % 3]
        let tpl = templates[sceneKey]!
        let tool = toolCatalog[(ch * 3 + slot) % toolCatalog.count]
        let chTitle = chapterTitles[ch]
        let accent = chapterAccents[ch]
        let roomTitle = isBoss
            ? KText("Boss Door #\(id) · \(tpl.roomType.en)", "第 \(id) 关 Boss 房 · \(tpl.roomType.zh)")
            : KText("Room \(String(format: "%02d", id)) · \(tpl.roomType.en)", "第 \(String(format: "%02d", id)) 关 · \(tpl.roomType.zh)")

        let colorNamesEN = ["Red", "Blue", "Yellow", "Green", "Purple"]
        let colorNamesZH = ["红", "蓝", "黄", "绿", "紫"]
        let colorDots = ["🔴", "🔵", "🟡", "🟢", "🟣"]
        let noteNames = ["Do(C)", "Re(D)", "Mi(E)", "Sol(G)", "Do↑(C5)"]
        let arrowIcons = ["⬆️", "➡️", "⬇️", "⬅️"]
        let arrowNamesEN = ["Up", "Right", "Down", "Left"]
        let arrowNamesZH = ["上", "右", "下", "左"]

        switch slot {
        case 0: // Digit Lock (3-digit Ch 1-5, 4-digit Ch 6-10)
            let is4 = ch >= 5
            let d0 = ((ch * 3 + 2) % 8) + 1
            let d1 = ((ch * 5 + 4) % 8) + 1
            let d2 = ((ch * 7 + 1) % 8) + 1
            let d3 = ((ch * 2 + 6) % 8) + 1
            let code = is4 ? [d0, d1, d2, d3] : [d0, d1, d2]
            let a0 = max(1, d0 - 2), b0 = d0 - a0
            let a1 = max(1, d1 - 3), b1 = d1 - a1
            let exprEN = is4
                ? "🔢 \(a0)+\(b0) = ?  ·  \(a1)+\(b1) = ?  ·  \(d2)  ·  \(d3)"
                : "🔢 \(a0)+\(b0) = ?  ·  \(a1)+\(b1) = ?  ·  \(d2)"
            let codeStr = code.map(String.init).joined(separator: " - ")
            return DoorsLevelDef(
                id: id, chapterIndex: ch, chapterTitle: chTitle, accentHex: accent, roomTitle: roomTitle,
                isBoss: false, template: tpl, toolEmoji: tool.0, toolName: tool.1,
                clueSummary: KText(exprEN, exprEN),
                clueDetail: KText("Solve left-to-right for the \(is4 ? "4" : "3")-digit lockbox code!", "从左到右算出这 \(is4 ? "4" : "3") 位密码打开密码箱！"),
                puzzleKind: .digitLock,
                digitCode: code, colorSeq: [], switchTarget: [], sumValues: [], sumTarget: 0, sumUnit: "",
                noteSeq: [], symbolPool: [], symbolTarget: [], arrowSeq: [],
                logicPrompt: KText("", ""), logicOptions: [], mirrorPool: [], mirrorTarget: [],
                answerCheat: KText("Enter code \(codeStr) on the lockbox!", "在密码箱输入 \(codeStr)！")
            )

        case 1: // Color Sequence
            let len = ch >= 5 ? 5 : 4
            var seq: [Int] = []
            for k in 0..<len { seq.append((ch * 2 + k * 3 + 1) % 5) }
            let visual = seq.map { colorDots[$0] }.joined(separator: " → ")
            let ansEN = seq.map { colorNamesEN[$0] }.joined(separator: " → ")
            let ansZH = seq.map { colorNamesZH[$0] }.joined(separator: " → ")
            return DoorsLevelDef(
                id: id, chapterIndex: ch, chapterTitle: chTitle, accentHex: accent, roomTitle: roomTitle,
                isBoss: false, template: tpl, toolEmoji: tool.0, toolName: tool.1,
                clueSummary: KText(visual, visual),
                clueDetail: KText("Tap the glowing crystal colors in this exact order!", "按这个精确顺序依次点击彩色宝石按钮！"),
                puzzleKind: .colorSequence,
                digitCode: [], colorSeq: seq, switchTarget: [], sumValues: [], sumTarget: 0, sumUnit: "",
                noteSeq: [], symbolPool: [], symbolTarget: [], arrowSeq: [],
                logicPrompt: KText("", ""), logicOptions: [], mirrorPool: [], mirrorTarget: [],
                answerCheat: KText("Tap \(ansEN)!", "依次点击：\(ansZH)！")
            )

        case 2: // Breaker Switch Panel (4 switches, guaranteed >=2 ON)
            let patterns: [[Bool]] = [
                [true, false, true, false], [false, true, true, false], [true, true, false, true],
                [false, true, false, true], [true, false, false, true], [true, true, true, false],
                [false, true, true, true], [true, false, true, true], [false, false, true, true],
                [true, true, false, false]
            ]
            let pat = patterns[ch % patterns.count]
            let swDots = ["🔴", "🟡", "🔵", "🟢"]
            let summaryEN = (0..<4).map { "\(swDots[$0]) \(pat[$0] ? "ON" : "OFF")" }.joined(separator: " · ")
            let summaryZH = (0..<4).map { "\(swDots[$0]) \(pat[$0] ? "开" : "关")" }.joined(separator: " · ")
            return DoorsLevelDef(
                id: id, chapterIndex: ch, chapterTitle: chTitle, accentHex: accent, roomTitle: roomTitle,
                isBoss: false, template: tpl, toolEmoji: tool.0, toolName: tool.1,
                clueSummary: KText("⚡ " + summaryEN, "⚡ " + summaryZH),
                clueDetail: KText("Flip the 4 breaker switches to match this circuit diagram!", "对照这张电路图纸拨好 4 个彩色电源开关！"),
                puzzleKind: .switchPanel,
                digitCode: [], colorSeq: [], switchTarget: pat, sumValues: [], sumTarget: 0, sumUnit: "",
                noteSeq: [], symbolPool: [], symbolTarget: [], arrowSeq: [],
                logicPrompt: KText("", ""), logicOptions: [], mirrorPool: [], mirrorTarget: [],
                answerCheat: KText("Set switches: \(summaryEN)", "设置开关：\(summaryZH)")
            )

        case 3: // Exact Target Sum (Weights / Coins / Beakers)
            let presets: [([Int], Int, String)] = [
                ([2, 4, 6, 9], 13, "g"),
                ([3, 5, 7, 10], 15, "mL"),
                ([5, 10, 15, 25], 35, "¢"),
                ([2, 6, 8, 11], 17, "g"),
                ([3, 4, 9, 12], 16, "L"),
                ([5, 10, 20, 25], 45, "¢"),
                ([4, 6, 9, 13], 19, "g"),
                ([3, 7, 8, 14], 21, "mL"),
                ([5, 15, 20, 25], 40, "¢"),
                ([4, 7, 11, 15], 26, "g")
            ]
            let p = presets[ch % presets.count]
            let pairHint: String = {
                for i in 0..<4 {
                    for j in (i + 1)..<4 where p.0[i] + p.0[j] == p.1 {
                        return "\(p.0[i])\(p.2) + \(p.0[j])\(p.2) = \(p.1)\(p.2)"
                    }
                }
                return "\(p.1)\(p.2)"
            }()
            return DoorsLevelDef(
                id: id, chapterIndex: ch, chapterTitle: chTitle, accentHex: accent, roomTitle: roomTitle,
                isBoss: false, template: tpl, toolEmoji: tool.0, toolName: tool.1,
                clueSummary: KText("⚖️ Exact Target: \(p.1) \(p.2)", "⚖️ 精确目标：\(p.1) \(p.2)"),
                clueDetail: KText("Select pieces on the lockbox adding up to exactly \(p.1) \(p.2)!", "点选机关里相加正好等于 \(p.1) \(p.2) 的组合！"),
                puzzleKind: .targetSum,
                digitCode: [], colorSeq: [], switchTarget: [], sumValues: p.0, sumTarget: p.1, sumUnit: p.2,
                noteSeq: [], symbolPool: [], symbolTarget: [], arrowSeq: [],
                logicPrompt: KText("", ""), logicOptions: [], mirrorPool: [], mirrorTarget: [],
                answerCheat: KText("Pick \(pairHint)!", "点选 \(pairHint)！")
            )

        case 4: // Musical Chime Sequence
            let len = ch >= 5 ? 5 : 4
            var seq: [Int] = []
            for k in 0..<len { seq.append((ch + k * 2 + (k % 2)) % 5) }
            let score = seq.map { noteNames[$0] }.joined(separator: " → ")
            return DoorsLevelDef(
                id: id, chapterIndex: ch, chapterTitle: chTitle, accentHex: accent, roomTitle: roomTitle,
                isBoss: false, template: tpl, toolEmoji: tool.0, toolName: tool.1,
                clueSummary: KText("🎵 " + score, "🎵 " + score),
                clueDetail: KText("Play these exact chime keys on the Music Lockbox!", "在音乐机关盒上按顺序敲响这段旋律！"),
                puzzleKind: .musicNotes,
                digitCode: [], colorSeq: [], switchTarget: [], sumValues: [], sumTarget: 0, sumUnit: "",
                noteSeq: seq, symbolPool: [], symbolTarget: [], arrowSeq: [],
                logicPrompt: KText("", ""), logicOptions: [], mirrorPool: [], mirrorTarget: [],
                answerCheat: KText("Play \(score)!", "依次弹奏：\(score)！")
            )

        case 5: // Symbol Wheel Tumbler Lock
            let pools: [[String]] = [
                ["☀️", "🌙", "⭐", "🌈"],
                ["🦊", "🐢", "🦉", "🐳"],
                ["🔺", "🟦", "🟡", "💎"],
                ["🌸", "🍀", "🍄", "🌻"],
                ["🚀", "🪐", "🛸", "☄️"]
            ]
            let pool = pools[ch % pools.count]
            let len = ch >= 5 ? 4 : 3
            var target: [Int] = []
            for k in 0..<len { target.append(((ch + k + 1) % 3) + 1) } // 1...3 so initial [0,0,0] never matches
            let vis = target.map { pool[$0] }.joined(separator: "  ·  ")
            return DoorsLevelDef(
                id: id, chapterIndex: ch, chapterTitle: chTitle, accentHex: accent, roomTitle: roomTitle,
                isBoss: false, template: tpl, toolEmoji: tool.0, toolName: tool.1,
                clueSummary: KText(vis, vis),
                clueDetail: KText("Spin the \(len) symbol wheels on the lockbox to match this crest!", "转动密码盒上的 \(len) 个图案转盘拼出这个纹章！"),
                puzzleKind: .symbolWheel,
                digitCode: [], colorSeq: [], switchTarget: [], sumValues: [], sumTarget: 0, sumUnit: "",
                noteSeq: [], symbolPool: pool, symbolTarget: target, arrowSeq: [],
                logicPrompt: KText("", ""), logicOptions: [], mirrorPool: [], mirrorTarget: [],
                answerCheat: KText("Set wheels to \(vis)!", "把转盘调成 \(vis)！")
            )

        case 6: // Directional Arrow Code Pad
            let len = ch >= 5 ? 5 : 4
            var seq: [Int] = []
            for k in 0..<len { seq.append((ch * 3 + k * 5 + 1) % 4) }
            let vis = seq.map { arrowIcons[$0] }.joined(separator: " ")
            let ansEN = seq.map { arrowNamesEN[$0] }.joined(separator: " → ")
            let ansZH = seq.map { arrowNamesZH[$0] }.joined(separator: " → ")
            return DoorsLevelDef(
                id: id, chapterIndex: ch, chapterTitle: chTitle, accentHex: accent, roomTitle: roomTitle,
                isBoss: false, template: tpl, toolEmoji: tool.0, toolName: tool.1,
                clueSummary: KText("🗺️ " + vis, "🗺️ " + vis),
                clueDetail: KText("Enter this secret arrow path on the Directional Keypad!", "在方向密码锁上按顺序按下这条箭头路线！"),
                puzzleKind: .arrowCode,
                digitCode: [], colorSeq: [], switchTarget: [], sumValues: [], sumTarget: 0, sumUnit: "",
                noteSeq: [], symbolPool: [], symbolTarget: [], arrowSeq: seq,
                logicPrompt: KText("", ""), logicOptions: [], mirrorPool: [], mirrorTarget: [],
                answerCheat: KText("Tap \(ansEN) (\(vis))!", "依次按：\(ansZH)（\(vis)）！")
            )

        case 7: // Smart 3-of-5 Science/Logic Pick
            let bank = logicBanks[ch % logicBanks.count]
            let rightEN = bank.1.filter { $0.isCorrect }.map { $0.label.en }.joined(separator: ", ")
            let rightZH = bank.1.filter { $0.isCorrect }.map { $0.label.zh }.joined(separator: "、")
            return DoorsLevelDef(
                id: id, chapterIndex: ch, chapterTitle: chTitle, accentHex: accent, roomTitle: roomTitle,
                isBoss: false, template: tpl, toolEmoji: tool.0, toolName: tool.1,
                clueSummary: bank.0,
                clueDetail: KText("Open the lockbox and tap ONLY the 3 items matching this rule!", "打开机关盒，只点击符合这条规律的 3 样物品！"),
                puzzleKind: .logicPick,
                digitCode: [], colorSeq: [], switchTarget: [], sumValues: [], sumTarget: 0, sumUnit: "",
                noteSeq: [], symbolPool: [], symbolTarget: [], arrowSeq: [],
                logicPrompt: bank.0, logicOptions: bank.1, mirrorPool: [], mirrorTarget: [],
                answerCheat: KText("Select: \(rightEN)!", "只选择：\(rightZH)！")
            )

        case 8: // Mirror Symmetry Tile Lock
            let pools: [[String]] = [
                ["☀️", "⭐", "💎", "🌈"],
                ["🌸", "🦋", "🍀", "🐝"],
                ["🎈", "🎁", "🎂", "🎀"],
                ["⚓", "🐚", "⭐", "🐠"],
                ["🎵", "🎹", "🔔", "🎺"]
            ]
            let pool = pools[ch % pools.count]
            let target = [((ch + 0) % 3) + 1, ((ch + 1) % 3) + 1, ((ch + 2) % 3) + 1]
            let vis = target.map { pool[$0] }.joined(separator: " / ")
            return DoorsLevelDef(
                id: id, chapterIndex: ch, chapterTitle: chTitle, accentHex: accent, roomTitle: roomTitle,
                isBoss: false, template: tpl, toolEmoji: tool.0, toolName: tool.1,
                clueSummary: KText("🪞 Mirror Right = Left (\(vis))", "🪞 左右镜面对称（\(vis)）"),
                clueDetail: KText("Tap the 3 Right tiles on the mosaic lock to mirror the Left icons!", "点击右侧 3 格彩绘砖，使其与左侧完全镜面对称！"),
                puzzleKind: .mirrorGrid,
                digitCode: [], colorSeq: [], switchTarget: [], sumValues: [], sumTarget: 0, sumUnit: "",
                noteSeq: [], symbolPool: [], symbolTarget: [], arrowSeq: [],
                logicPrompt: KText("", ""), logicOptions: [], mirrorPool: pool, mirrorTarget: target,
                answerCheat: KText("Set Right side top-to-bottom to \(vis)!", "右侧从上到下调为 \(vis)！")
            )

        default: // Slot 9: Milestone Boss Room (10, 20, ..., 100) — 4-Digit Boss Vault + Dual Key Combine!
            let c0 = ((ch * 3 + 1) % 8) + 1
            let c1 = ((ch * 5 + 3) % 8) + 1
            let c2 = ((ch * 2 + 7) % 8) + 1
            let c3 = ((ch * 7 + 2) % 8) + 1
            let code = [c0, c1, c2, c3]
            let codeStr = code.map(String.init).joined(separator: " - ")
            return DoorsLevelDef(
                id: id, chapterIndex: ch, chapterTitle: chTitle, accentHex: "D99B00", roomTitle: roomTitle,
                isBoss: true, template: tpl, toolEmoji: tool.0, toolName: tool.1,
                clueSummary: KText("👑 Boss Vault Code: \(codeStr)", "👑 Boss 宝箱密码：\(codeStr)"),
                clueDetail: KText("You also uncovered Boss Key Half A! Unlock the Carved Chest for Half B, then Combine both halves!", "同时获得了「Boss 钥匙（上半）」！用这 4 位密码打开雕花宝箱拿「下半」，再拼合出黄金主钥匙！"),
                puzzleKind: .bossDualLock,
                digitCode: code, colorSeq: [], switchTarget: [], sumValues: [], sumTarget: 0, sumUnit: "",
                noteSeq: [], symbolPool: [], symbolTarget: [], arrowSeq: [],
                logicPrompt: KText("", ""), logicOptions: [], mirrorPool: [], mirrorTarget: [],
                answerCheat: KText("Dial \(codeStr) on Carved Chest → Take Half B → Combine Half A + Half B → Open Boss Door!", "宝箱输入 \(codeStr) → 拿取下半 → 拼合两半钥匙 → 打开黄金 Boss 大门！")
            )
        }
    }
}
