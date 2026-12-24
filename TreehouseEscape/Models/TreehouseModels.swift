import Foundation
import SwiftUI

enum KidsRoomID: String, CaseIterable, Codable, Identifiable {
    case treehouse
    case bakery
    case dinoLab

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
        case .treehouse: return KText("The Sunny Treehouse", "阳光秘密树屋")
        case .bakery:    return KText("The Candy Bakery", "糖果甜品工坊")
        case .dinoLab:   return KText("The Dino Space Lab", "恐龙太空基地")
        }
    }

    var skillTag: KText {
        switch self {
        case .treehouse: return KText("Counting · Color Mixing · Patterns", "数数 · 混色魔法 · 找规律")
        case .bakery:    return KText("Fun Addition · Music · Recipes", "趣味加法 · 音乐铃 · 甜品配方")
        case .dinoLab:   return KText("Fossils · Planets · Dino Coding", "恐龙化石 · 太阳系 · 路径编程")
        }
    }

    var storyIntro: KText {
        switch self {
        case .treehouse:
            return KText(
                "Pip the Squirrel accidentally locked the Treehouse Rope Ladder! Look around all 4 sunny walls, solve fun brain-teasers, and craft the Golden Acorn Key.",
                "小松鼠皮普不小心把树屋的绳梯锁住啦！看看四面阳光墙，解开好玩的益智小谜题，拼出「金橡果钥匙」放回绳梯吧！"
            )
        case .bakery:
            return KText(
                "Chef Pip's gingerbread door is stuck with rainbow frosting! Add up menu treats, chime the candy bells, mix 11 sprinkle scoops, and craft the Star Cookie.",
                "皮普大厨的姜饼门被彩虹糖霜粘住啦！算算甜品价目表、敲响糖果音乐铃、配出 11 勺糖珠，拼出「星星饼干徽章」吧！"
            )
        case .dinoLab:
            return KText(
                "Captain Pip's friendly Robo-Dino Rocket is ready for lift-off! Brush dino fossils, order the Solar System planets, and guide Robo-Dino to the Power Star.",
                "皮普船长的机械小恐龙火箭准备起飞啦！扫出恐龙脚印化石、排好太阳系行星顺序，再指挥机械恐龙吃到能量星星吧！"
            )
        }
    }

    var victoryCheer: KText {
        switch self {
        case .treehouse:
            return KText(
                "Hooray! The rope ladder drops down with a shower of oak leaves! Next stop: The Candy Bakery!",
                "太棒啦！绳梯伴着橡树叶哗啦放下来了！下一站：香甜的糖果甜品工坊！"
            )
        case .bakery:
            return KText(
                "Yum! The gingerbread door pops open with sweet vanilla sparkles! Next stop: The Dino Space Lab!",
                "耶！姜饼大门伴着甜甜香草星光弹开啦！下一站：超酷的恐龙太空基地！"
            )
        case .dinoLab:
            return KText(
                "3… 2… 1… BLAST OFF! You and Captain Pip completed every single puzzle adventure! Super Explorer!",
                "3… 2… 1… 发射！你和皮普船长通关了全部三座奇趣密室！超级小小探险家！"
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
        case .treehouse: return "🌳"
        case .bakery:    return "🧁"
        case .dinoLab:   return "🦕"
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
        case .front: return KText("1", "前")
        case .right: return KText("2", "右")
        case .back:  return KText("3", "后")
        case .left:  return KText("4", "左")
        }
    }

    func title(for room: KidsRoomID) -> KText {
        switch (room, self) {
        case (.treehouse, .front): return KText("Window & Trapdoor", "鸟屋窗与活板门")
        case (.treehouse, .right): return KText("Art Easel & Toy Chest", "画架与玩具宝箱")
        case (.treehouse, .back):  return KText("Pattern Toy Shelf", "规律玩具架")
        case (.treehouse, .left):  return KText("Knot-Hole & Rainbow Box", "树洞与彩虹灯盒")

        case (.bakery, .front):    return KText("Menu & Gingerbread Door", "价目板与姜饼门")
        case (.bakery, .right):    return KText("Cash Register & Pantry", "收银机与食材架")
        case (.bakery, .back):     return KText("Candy Bells & Cupcakes", "糖果铃与蛋糕罩")
        case (.bakery, .left):     return KText("Cookie Oven & Mixer", "小烤箱与搅拌机")

        case (.dinoLab, .front):   return KText("Planets & Rocket Hatch", "行星图与火箭门")
        case (.dinoLab, .right):   return KText("Fossil Sandbox & Locker", "化石沙盘与密码柜")
        case (.dinoLab, .back):    return KText("Solar System Console", "太阳系排序台")
        case (.dinoLab, .left):    return KText("Robo-Dino Coding Grid", "恐龙编程格子板")
        }
    }

    var turnLeft: KidsWall { KidsWall(rawValue: (rawValue + 3) % 4) ?? .front }
    var turnRight: KidsWall { KidsWall(rawValue: (rawValue + 1) % 4) ?? .front }
}

enum KidsItemID: String, CaseIterable, Codable, Identifiable {
    // Room 1: Treehouse
    case magnetWand
    case toyBattery
    case rainbowPlug
    case acornTop
    case acornBottom
    case acornKey

    // Room 2: Bakery
    case whisk
    case ovenMitt
    case frostingBag
    case starLeft
    case starRight
    case starBadge

    // Room 3: Dino Lab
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
        case .rainbowPlug:   return "🌈"
        case .acornTop:      return "🎩"
        case .acornBottom:   return "🌰"
        case .acornKey:      return "🔑"

        case .whisk:         return "🥄"
        case .ovenMitt:      return "🧤"
        case .frostingBag:   return "🧁"
        case .starLeft:      return "🌗"
        case .starRight:     return "🌓"
        case .starBadge:     return "⭐"

        case .fossilBrush:   return "🖌️"
        case .powerChip:     return "⚡"
        case .rocketRing:    return "⭕"
        case .rocketCrystal: return "💎"
        case .rocketKey:     return "🚀"
        }
    }

    var name: KText {
        switch self {
        case .magnetWand:    return KText("Magnet Wand", "磁铁小魔棒")
        case .toyBattery:    return KText("Sunny Battery", "阳光小电池")
        case .rainbowPlug:   return KText("Rainbow Plug", "彩虹插头")
        case .acornTop:      return KText("Acorn Cap (Top)", "橡果帽（上半）")
        case .acornBottom:   return KText("Acorn Nut (Bottom)", "橡果仁（下半）")
        case .acornKey:      return KText("Golden Acorn Key", "金橡果钥匙")

        case .whisk:         return KText("Bakery Whisk", "打蛋搅拌棒")
        case .ovenMitt:      return KText("Oven Mitt", "隔热小手套")
        case .frostingBag:   return KText("Frosting Bag", "彩色糖霜袋")
        case .starLeft:      return KText("Star Cookie (Left)", "星星饼干（左半）")
        case .starRight:     return KText("Star Cookie (Right)", "星星饼干（右半）")
        case .starBadge:     return KText("Golden Star Cookie", "完整星星金饼干")

        case .fossilBrush:   return KText("Fossil Brush", "化石小毛刷")
        case .powerChip:     return KText("Dino Power Chip", "恐龙能量芯片")
        case .rocketRing:    return KText("Rocket Key Ring", "火箭钥匙环")
        case .rocketCrystal: return KText("Star Crystal", "星光能量晶石")
        case .rocketKey:     return KText("Rocket Launch Key", "火箭发射总钥匙")
        }
    }

    var tip: KText {
        switch self {
        case .magnetWand:    return KText("A strong toy magnet! Great for pulling shiny things out of deep tree holes.", "吸力超强的小磁铁棒，能把深树洞里亮闪闪的东西吸出来！")
        case .toyBattery:    return KText("Powers up the Rainbow Lantern Box!", "可以给彩虹灯盒提供电力！")
        case .rainbowPlug:   return KText("Connects the Rainbow Lantern Box to the fairy lights!", "插在彩虹灯盒上就能点亮树屋彩灯！")
        case .acornTop:      return KText("Top cap of the Acorn Key! Combine it with the Acorn Nut in your Backpack.", "橡果钥匙的上半截！在背包里和「橡果仁」合成吧。")
        case .acornBottom:   return KText("Bottom half of the Acorn Key! Combine it with the Acorn Cap in your Backpack.", "橡果钥匙的下半截！在背包里和「橡果帽」合成吧。")
        case .acornKey:      return KText("Hooray! Opens the unlatched Treehouse Trapdoor!", "太棒了！用来打开树屋活板门放下绳梯！")

        case .whisk:         return KText("Attach to the Smart Cupcake Mixer on Wall 4.", "装在4号墙的智能甜品搅拌机上吧。")
        case .ovenMitt:      return KText("Protects your hands when reaching into the warm Cookie Oven!", "戴上隔热手套，就能安全拿出热乎乎的烤盘啦！")
        case .frostingBag:   return KText("Add colorful sprinkles to the Smart Cupcake Mixer!", "装在甜品搅拌机上用来挤彩糖！")
        case .starLeft:      return KText("Left half of the Star Cookie! Combine with the Right half.", "星星饼干的左半边！在背包里和右半边拼起来。")
        case .starRight:     return KText("Right half of the Star Cookie! Combine with the Left half.", "星星饼干的右半边！在背包里和左半边拼起来。")
        case .starBadge:     return KText("Complete Golden Star Cookie! Fits right into the Gingerbread Door!", "完整的星星金饼干！放进姜饼门中央凹槽就能开门啦！")

        case .fossilBrush:   return KText("Gently brush away sand in the Dino Fossil Sandbox!", "轻轻刷开恐龙化石沙盘里的细沙！")
        case .powerChip:     return KText("Insert into Robo-Dino to turn on the Coding Grid!", "插进机械恐龙背部，启动编程格子板！")
        case .rocketRing:    return KText("Outer ring of the Rocket Launch Key! Combine with Star Crystal.", "火箭钥匙外环！在背包里和「星光能量晶石」合成。")
        case .rocketCrystal: return KText("Glowing star gem! Combine with Rocket Key Ring.", "闪亮的星光晶石！和「火箭钥匙环」合成总钥匙。")
        case .rocketKey:     return KText("Complete Rocket Launch Key! Opens the powered Rocket Launch Hatch!", "完整的火箭发射总钥匙！打开通电后的火箭发射门吧！")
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
    // Room 1
    case treeBirdWindow
    case treeEasel
    case treeToyChest
    case treePatternShelf
    case treeKnotHole
    case treeRainbowBox
    case treeTrapdoor

    // Room 2
    case bakeMenuBoard
    case bakeCashRegister
    case bakeCandyBells
    case bakeCookieOven
    case bakeMixer
    case bakeExitDoor

    // Room 3
    case dinoPlanetBanner
    case dinoSandbox
    case dinoLocker
    case dinoPlanetConsole
    case dinoCodingGrid
    case dinoRocketHatch

    var id: String { rawValue }

    var title: KText {
        switch self {
        case .treeBirdWindow:    return KText("Sunny Birdhouse Window", "阳光小鸟窗")
        case .treeEasel:         return KText("Color Mixing Easel", "色彩魔法画架")
        case .treeToyChest:      return KText("Animal Number Toy Chest", "数字密码玩具箱")
        case .treePatternShelf:  return KText("Pattern Puzzle Toy Shelf", "找规律玩具架")
        case .treeKnotHole:      return KText("Secret Tree Knot-Hole", "神秘小树洞")
        case .treeRainbowBox:    return KText("Rainbow Lantern Mixer", "彩虹灯混色盒")
        case .treeTrapdoor:      return KText("Treehouse Trapdoor", "树屋绳梯活板门")

        case .bakeMenuBoard:     return KText("Bakery Math Menu", "甜品店加法价目板")
        case .bakeCashRegister:  return KText("Toy Cash Register", "复古小收银机")
        case .bakeCandyBells:    return KText("Rainbow Candy Bells", "彩虹糖果音乐铃")
        case .bakeCookieOven:    return KText("Warm Cookie Oven", "暖呼呼饼干烤箱")
        case .bakeMixer:         return KText("11-Scoop Sprinkle Mixer", "11勺糖珠搅拌机")
        case .bakeExitDoor:      return KText("Gingerbread Bakery Door", "姜饼甜品屋大门")

        case .dinoPlanetBanner:  return KText("Solar System Poster", "太阳系行星科普图")
        case .dinoSandbox:       return KText("Dino Fossil Sandbox", "恐龙化石考古沙盘")
        case .dinoLocker:        return KText("Space Gear Locker", "太空数字密码柜")
        case .dinoPlanetConsole: return KText("Planet Order Console", "行星轨道排序台")
        case .dinoCodingGrid:    return KText("Robo-Dino Coding Grid", "机械恐龙编程格")
        case .dinoRocketHatch:   return KText("Rocket Launch Hatch", "火箭发射舱门")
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
