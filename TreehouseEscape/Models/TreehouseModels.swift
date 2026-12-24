import Foundation
import SwiftUI

enum KidsRoomID: String, CaseIterable, Codable, Identifiable {
    case treehouse  // Room 1: My Sunny Bedroom
    case bakery     // Room 2: The Sunny School Classroom
    case dinoLab    // Room 3: Family Kitchen & Living Room

    var id: String { rawValue }

    var badgeNumber: String {
        switch self {
        case .treehouse: return "1"
        case .bakery:    return "2"
        case .dinoLab:   return "3"
        }
    }

    var title: KText {
        switch self {
        case .treehouse: return KText("My Sunny Bedroom", "我的阳光小卧室")
        case .bakery:    return KText("The Sunny Classroom", "阳光小学教室")
        case .dinoLab:   return KText("Family Kitchen & Living Room", "温馨客厅与厨房")
        }
    }

    var skillTag: KText {
        switch self {
        case .treehouse: return KText("Counting · Color Mixing · Patterns", "数数 · 色彩混合 · 找规律")
        case .bakery:    return KText("Chalkboard Math · Xylophone · Science", "黑板加法 · 木琴音乐 · 科学量杯")
        case .dinoLab:   return KText("Kitchen Clues · Planets · RC Car Coding", "厨房寻踪 · 太阳系 · 遥控车编程")
        }
    }

    var previewImageName: String {
        switch self {
        case .treehouse: return "bed_w1"
        case .bakery:    return "cls_w1"
        case .dinoLab:   return "hom_w1"
        }
    }

    var storyIntro: KText {
        switch self {
        case .treehouse:
            return KText(
                "Saturday morning pancakes are ready downstairs, but your bedroom door latch jammed! Search your desk, toy chest, bookshelf, and under your bed to assemble the Brass Room Key.",
                "周六早上的松饼香飘上楼啦，可卧室门锁卡住了！快在书桌、玩具箱、书架和床底下寻找线索，拼好黄铜卧室钥匙出门吃早餐吧！"
            )
        case .bakery:
            return KText(
                "The recess bell is about to ring, and the classroom door is stuck! Solve the green chalkboard math riddle, chime the rainbow xylophone, measure 11 mL in science class, and craft the Golden Hall Pass.",
                "下课铃快响啦，可教室门卡住了！解开绿黑板加法题、敲响音乐角彩虹木琴、在科学桌量出 11 mL 溶液，拼好「金色通行徽章」去操场玩吧！"
            )
        case .dinoLab:
            return KText(
                "Your family is waiting outside for a sunny backyard picnic, and the patio door is locked! Sweep flour off the kitchen cutting board, order the living room planets, and drive your red RC car across the play rug.",
                "家人们正在阳光后院等你野餐，可玻璃庭院门锁住了！扫开厨房案板上的面粉、排好客厅行星木板，再开动红皮遥控小车按下地毯开关吧！"
            )
        }
    }

    var victoryCheer: KText {
        switch self {
        case .treehouse:
            return KText(
                "Click! Your blue bedroom door swings open to the smell of warm Saturday pancakes! Next stop: The Sunny Classroom!",
                "咔哒！天蓝色卧室门打开啦，满屋都是周六松饼的香味！下一站：阳光小学教室！"
            )
        case .bakery:
            return KText(
                "Ding-dong! The classroom hallway door opens right on time for sunny recess! Next stop: Family Kitchen & Living Room!",
                "叮铃铃！教室大门准时打开，阳光操场就在眼前！下一站：温馨客厅与厨房！"
            )
        case .dinoLab:
            return KText(
                "Hooray! The French patio doors swing wide into the sunny backyard garden! You solved every real-world room like a Super Detective!",
                "耶！白色法式玻璃门敞开，阳光花园就在眼前！你像超级小侦探一样通关了全部真实房间！"
            )
        }
    }

    var nextRoom: KidsRoomID? {
        switch self {
        case .treehouse: return .bakery
        case .bakery:    return .dinoLab
        case .dinoLab:   return nil
        }
    }

    var emoji: String {
        switch self {
        case .treehouse: return "🛏️"
        case .bakery:    return "🏫"
        case .dinoLab:   return "🏡"
        }
    }

    var accentHex: String {
        switch self {
        case .treehouse: return "2EA86F"
        case .bakery:    return "F06595"
        case .dinoLab:   return "4C7CF3"
        }
    }
}

enum KidsWall: Int, CaseIterable, Codable, Identifiable {
    case front = 0
    case right = 1
    case back  = 2
    case left  = 3

    var id: Int { rawValue }

    var shortLabel: KText {
        switch self {
        case .front: return KText("1", "1")
        case .right: return KText("2", "2")
        case .back:  return KText("3", "3")
        case .left:  return KText("4", "4")
        }
    }

    func imageName(for room: KidsRoomID) -> String {
        switch (room, self) {
        case (.treehouse, .front): return "bed_w1"
        case (.treehouse, .right): return "bed_w2"
        case (.treehouse, .back):  return "bed_w3"
        case (.treehouse, .left):  return "bed_w4"

        case (.bakery, .front):    return "cls_w1"
        case (.bakery, .right):    return "cls_w2"
        case (.bakery, .back):     return "cls_w3"
        case (.bakery, .left):     return "cls_w4"

        case (.dinoLab, .front):   return "hom_w1"
        case (.dinoLab, .right):   return "hom_w2"
        case (.dinoLab, .back):    return "hom_w3"
        case (.dinoLab, .left):    return "hom_w4"
        }
    }

    func title(for room: KidsRoomID) -> KText {
        switch (room, self) {
        case (.treehouse, .front): return KText("Window & Bedroom Door", "阳光窗与卧室门")
        case (.treehouse, .right): return KText("Study Desk & Toy Chest", "书桌与玩具宝箱")
        case (.treehouse, .back):  return KText("Bed & Oak Bookshelf", "小木床与书架")
        case (.treehouse, .left):  return KText("Wardrobe & Night-Light Box", "衣柜与彩虹夜灯盒")

        case (.bakery, .front):    return KText("Chalkboard & Hallway Door", "绿黑板与教室门")
        case (.bakery, .right):    return KText("Teacher Desk & Cubbies", "讲台桌与收纳格")
        case (.bakery, .back):     return KText("Music Xylophone Corner", "音乐角与彩虹木琴")
        case (.bakery, .left):     return KText("Science Bench & Beakers", "科学实验台")

        case (.dinoLab, .front):   return KText("Solar Poster & Patio Door", "星图与后院玻璃门")
        case (.dinoLab, .right):   return KText("Kitchen Counter & Key Safe", "厨房台面与钥匙盒")
        case (.dinoLab, .back):    return KText("Living Room Planet Cabinet", "客厅行星展示柜")
        case (.dinoLab, .left):    return KText("Play Rug & Red RC Car", "客厅地毯与遥控车")
        }
    }

    var turnLeft: KidsWall { KidsWall(rawValue: (rawValue + 3) % 4) ?? .front }
    var turnRight: KidsWall { KidsWall(rawValue: (rawValue + 1) % 4) ?? .front }
}

enum KidsItemID: String, CaseIterable, Codable, Identifiable {
    // Room 1: Sunny Bedroom
    case magnetWand
    case toyBattery
    case rainbowPlug
    case acornTop
    case acornBottom
    case acornKey

    // Room 2: Sunny Classroom
    case whisk
    case ovenMitt
    case frostingBag
    case starLeft
    case starRight
    case starBadge

    // Room 3: Family Kitchen & Living Room
    case fossilBrush
    case powerChip
    case rocketRing
    case rocketCrystal
    case rocketKey

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .magnetWand:    return "🧲"
        case .toyBattery:    return "🔋"
        case .rainbowPlug:   return "🔌"
        case .acornTop:      return "🗝️"
        case .acornBottom:   return "🔧"
        case .acornKey:      return "🔑"

        case .whisk:         return "🥄"
        case .ovenMitt:      return "🧤"
        case .frostingBag:   return "🧪"
        case .starLeft:      return "🌗"
        case .starRight:     return "🌓"
        case .starBadge:     return "⭐"

        case .fossilBrush:   return "🖌️"
        case .powerChip:     return "🔋"
        case .rocketRing:    return "⭕"
        case .rocketCrystal: return "💎"
        case .rocketKey:     return "🔑"
        }
    }

    var name: KText {
        switch self {
        case .magnetWand:    return KText("Toy Magnet", "马蹄小磁铁")
        case .toyBattery:    return KText("AA Battery", "5号小电池")
        case .rainbowPlug:   return KText("Night-Light Plug", "夜灯电源插头")
        case .acornTop:      return KText("Key Handle (Top)", "钥匙柄（上半）")
        case .acornBottom:   return KText("Key Blade (Bottom)", "钥匙齿（下半）")
        case .acornKey:      return KText("Brass Bedroom Key", "完整卧室钥匙")

        case .whisk:         return KText("Wooden Stir Spoon", "木质搅拌勺")
        case .ovenMitt:      return KText("Safety Gloves", "科学隔热手套")
        case .frostingBag:   return KText("Blue Lab Solution", "蓝色实验液")
        case .starLeft:      return KText("Hall Pass (Left)", "星章（左半）")
        case .starRight:     return KText("Hall Pass (Right)", "星章（右半）")
        case .starBadge:     return KText("Golden Hall Pass", "完整金色通行星章")

        case .fossilBrush:   return KText("Pastry Brush", "厨房小毛刷")
        case .powerChip:     return KText("RC Car Battery", "遥控车电池组")
        case .rocketRing:    return KText("Patio Key Ring", "庭院钥匙环")
        case .rocketCrystal: return KText("Key Star Charm", "钥匙星形挂饰")
        case .rocketKey:     return KText("Backyard Patio Key", "完整后院门钥匙")
        }
    }

    var tip: KText {
        switch self {
        case .magnetWand:    return KText("A strong red horseshoe magnet from your study desk! Reach shiny things under the bed.", "书桌上的红色小磁铁！能把滚进床底的金属东西吸出来。")
        case .toyBattery:    return KText("Powers up the 3-bulb Rainbow Night-Light Box on Wall 4!", "可以给4号墙的彩虹夜灯盒供电！")
        case .rainbowPlug:   return KText("Plugs into the Rainbow Night-Light Box to unlock the bedroom door latch!", "插到彩虹夜灯盒上就能连通卧室门锁！")
        case .acornTop:      return KText("Top half of your bedroom key! Combine with Key Blade in your Backpack.", "卧室钥匙上半段！在小书包里和「钥匙齿」拼合吧。")
        case .acornBottom:   return KText("Bottom half of your bedroom key! Combine with Key Handle in your Backpack.", "卧室钥匙下半段！在小书包里和「钥匙柄」拼合吧。")
        case .acornKey:      return KText("Your complete Brass Bedroom Key! Opens the blue bedroom door on Wall 1.", "完整的黄铜卧室钥匙！打开1号墙的天蓝色卧室门吧。")

        case .whisk:         return KText("Found in the classroom cubbies—use at the Science Mixing Station on Wall 4!", "从教室收纳格找到的木勺，用来搅拌4号墙的科学烧杯！")
        case .ovenMitt:      return KText("Heat-safe classroom science gloves for opening the warm warming cabinet!", "科学课隔热手套，戴上就能安全打开暖呼呼的恒温箱！")
        case .frostingBag:   return KText("Pour into the measuring beaker on the Science Table!", "倒进4号墙科学桌的玻璃量杯里做配比实验！")
        case .starLeft:      return KText("Left half of the Golden Hall Pass! Combine with the Right half.", "金色通行星章左半块！和小书包里的右半块拼合吧。")
        case .starRight:     return KText("Right half of the Golden Hall Pass! Combine with the Left half.", "金色通行星章右半块！和小书包里的左半块拼合吧。")
        case .starBadge:     return KText("Complete Golden Hall Pass! Unlocks the wooden classroom hallway door!", "完整的金色通行星章！打开1号墙的木质教室大门去课间玩吧！")

        case .fossilBrush:   return KText("A clean wooden kitchen brush—great for sweeping white flour off the cutting board!", "干净的木柄厨房小刷，刚好扫开案板上的面粉找线索！")
        case .powerChip:     return KText("Pop into the red RC Toy Car on the living room play rug!", "装进客厅地毯上的红色遥控小车里，启动它去按星形开关！")
        case .rocketRing:    return KText("Metal key ring from the blue kitchen safe! Combine with the Key Star Charm.", "蓝色厨房钥匙盒里的钥匙环！和星形挂饰拼合吧。")
        case .rocketCrystal: return KText("Sparkly star charm from the living room planet cabinet! Combine with Patio Key Ring.", "客厅行星柜抽屉里的星形挂饰！和庭院钥匙环拼合吧。")
        case .rocketKey:     return KText("Complete Backyard Patio Key! Opens the white French glass door to the garden!", "完整的后院门钥匙！打开1号墙法式玻璃门去花园野餐吧！")
        }
    }

    static func craft(_ a: KidsItemID, _ b: KidsItemID) -> KidsItemID? {
        let s = Set([a, b])
        if s == Set([.acornTop, .acornBottom]) { return .acornKey }
        if s == Set([.starLeft, .starRight]) { return .starBadge }
        if s == Set([.rocketRing, .rocketCrystal]) { return .rocketKey }
        return nil
    }
}

enum KidsModalID: String, Identifiable {
    // Room 1: Bedroom
    case treeBirdWindow
    case treeEasel
    case treeToyChest
    case treePatternShelf
    case treeKnotHole
    case treeRainbowBox
    case treeTrapdoor

    // Room 2: Classroom
    case bakeMenuBoard
    case bakeCashRegister
    case bakeCandyBells
    case bakeCookieOven
    case bakeMixer
    case bakeExitDoor

    // Room 3: Family Kitchen & Living Room
    case dinoPlanetBanner
    case dinoSandbox
    case dinoLocker
    case dinoPlanetConsole
    case dinoCodingGrid
    case dinoRocketHatch

    var id: String { rawValue }

    var title: KText {
        switch self {
        case .treeBirdWindow:    return KText("Bedroom Window Birdhouses", "窗外树梢彩色鸟屋")
        case .treeEasel:         return KText("Study Desk Color Poster", "书桌混色艺术海报")
        case .treeToyChest:      return KText("Wooden Toy Chest Lock", "木质玩具宝箱密码锁")
        case .treePatternShelf:  return KText("Bookshelf Puzzle Cubby", "书架找规律暗格")
        case .treeKnotHole:      return KText("Under the Wooden Bed", "小木床床底缝隙")
        case .treeRainbowBox:    return KText("Smart Rainbow Night-Light", "三灯彩虹夜灯盒")
        case .treeTrapdoor:      return KText("Blue Wooden Bedroom Door", "天蓝色木质卧室门")

        case .bakeMenuBoard:     return KText("Green Chalkboard Math Riddle", "绿黑板趣味加法题")
        case .bakeCashRegister:  return KText("Teacher Desk Supply Box", "讲台粉色数字密码盒")
        case .bakeCandyBells:    return KText("Classroom Rainbow Xylophone", "音乐角彩虹木琴")
        case .bakeCookieOven:    return KText("Warm Science Cabinet", "科学恒温玻璃箱")
        case .bakeMixer:         return KText("11 mL Science Beaker Station", "11 mL 科学量杯配比台")
        case .bakeExitDoor:      return KText("Classroom Hallway Door", "木质教室走廊大门")

        case .dinoPlanetBanner:  return KText("Living Room Solar System Poster", "客厅太阳系科普海报")
        case .dinoSandbox:       return KText("Flour-Dusted Cutting Board", "厨房撒粉木案板")
        case .dinoLocker:        return KText("Blue Kitchen Key Safe", "蓝色厨房墙面钥匙盒")
        case .dinoPlanetConsole: return KText("Living Room 3D Planet Plaque", "客厅立体行星木板")
        case .dinoCodingGrid:    return KText("Living Room Play Rug & RC Car", "客厅方格地毯与红遥控车")
        case .dinoRocketHatch:   return KText("French Backyard Patio Door", "法式玻璃后院大门")
        }
    }
}

struct KidsClueSticker: Identifiable, Codable, Hashable {
    let id: String
    let emoji: String
    let title: KText
    let note: KText
}

struct KidsHintStep {
    let pipSay: KText
    let clue: KText
    let answer: KText
}

struct KidsRoomRecord: Codable, Hashable {
    var completed: Bool = false
    var bestStars: Int = 0
    var bestSeconds: Int? = nil
}

enum KidsRoute: Equatable {
    case title
    case map
    case playing(KidsRoomID)
}
