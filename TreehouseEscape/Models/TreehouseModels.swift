import Foundation
import SwiftUI

enum KidsRoomID: String, CaseIterable, Codable, Identifiable {
    case treehouse   // Room 1: My Sunny Bedroom
    case bakery      // Room 2: The Sunny Classroom
    case dinoLab     // Room 3: Family Kitchen & Living Room
    case library       // Room 4: The Neighborhood Library
    case greenhouse    // Room 5: The Sunny Greenhouse
    case artStudio     // Room 6: Family Art & Music Studio
    case cornerBakery  // Room 7: The Corner Bakery
    case scienceMuseum // Room 8: Children's Science Museum
    case petShop       // Room 9: The Cozy Pet Shop

    var id: String { rawValue }

    var badgeNumber: String {
        switch self {
        case .treehouse:     return "1"
        case .bakery:        return "2"
        case .dinoLab:       return "3"
        case .library:       return "4"
        case .greenhouse:    return "5"
        case .artStudio:     return "6"
        case .cornerBakery:  return "7"
        case .scienceMuseum: return "8"
        case .petShop:       return "9"
        }
    }

    var title: KText {
        switch self {
        case .treehouse:     return KText("My Sunny Bedroom", "我的阳光小卧室")
        case .bakery:        return KText("The Sunny Classroom", "阳光小学教室")
        case .dinoLab:       return KText("Family Kitchen & Living Room", "温馨客厅与厨房")
        case .library:       return KText("The Neighborhood Library", "阳光社区图书馆")
        case .greenhouse:    return KText("The Sunny Greenhouse", "阳光植物温室")
        case .artStudio:     return KText("Family Art & Music Studio", "家庭艺术与音乐画室")
        case .cornerBakery:  return KText("The Corner Bakery", "街角面包甜品店")
        case .scienceMuseum: return KText("Children's Science Museum", "儿童科学博物馆")
        case .petShop:       return KText("The Cozy Pet Shop", "阳光萌宠小店")
        }
    }

    var skillTag: KText {
        switch self {
        case .treehouse:     return KText("Counting · Color Mixing · Patterns", "数数 · 色彩混合 · 找规律")
        case .bakery:        return KText("Chalkboard Math · Xylophone · Science", "黑板加法 · 木琴音乐 · 科学量杯")
        case .dinoLab:       return KText("Kitchen Clues · Planets · RC Car Coding", "厨房寻踪 · 太阳系 · 遥控车编程")
        case .library:       return KText("Wall Clocks · Alphabet · Word Opposites", "读时钟 · 字母归架 · 反义词还书")
        case .greenhouse:    return KText("Botany · Butterfly Cycle · 15 L Tank", "植物数数 · 蝴蝶蜕变 · 15 L 蓄水")
        case .artStudio:     return KText("Geometry Sides · Piano · Symmetry Mosaic", "图形边数 · 迷你钢琴 · 镜面对称")
        case .cornerBakery:  return KText("Pastry Count · Cake Fractions · Coins", "甜品数数 · 蛋糕分数 · 零钱凑数")
        case .scienceMuseum: return KText("Fossils · Magnetism Lab · Electric Circuit", "化石数数 · 磁铁实验 · 点亮电路")
        case .petShop:       return KText("Pet Care · Healthy Diet · Balance Scale", "玩具数数 · 动物食谱 · 天平配重")
        }
    }

    var previewImageName: String {
        switch self {
        case .treehouse:     return "bed_w1"
        case .bakery:        return "cls_w1"
        case .dinoLab:       return "hom_w1"
        case .library:       return "lib_w1"
        case .greenhouse:    return "grn_w1"
        case .artStudio:     return "art_w1"
        case .cornerBakery:  return "bak_w1"
        case .scienceMuseum: return "mus_w1"
        case .petShop:       return "pet_w1"
        }
    }

    var storyIntro: KText {
        switch self {
        case .treehouse:
            return KText(
                "Saturday morning pancakes are ready downstairs, but your bedroom door latch jammed! Search your desk, toy chest, bookshelf, and under your bed to assemble the Brass Bedroom Key.",
                "周六早上的松饼香飘上楼啦，可卧室门锁卡住了！快在书桌、玩具箱、书架和床底下寻找线索，拼好黄铜卧室钥匙出门吃早餐吧！"
            )
        case .bakery:
            return KText(
                "The recess bell is about to ring, and the classroom door is stuck! Solve the green chalkboard math riddle, chime the rainbow xylophone, measure 11 mL in science class, and craft the Golden Hall Pass.",
                "下课铃快响啦，可教室门卡住了！解开绿黑板加法题、敲响音乐角彩虹木琴、在科学桌量出 11 mL 溶液，拼好「金色通行星章」去操场玩吧！"
            )
        case .dinoLab:
            return KText(
                "Your family is waiting outside for a sunny backyard picnic, and the patio door is locked! Sweep flour off the kitchen cutting board, order the living room planets, and drive your red RC car across the play rug.",
                "家人们正在阳光后院等你野餐，可玻璃庭院门锁住了！扫开厨房案板上的面粉、排好客厅行星木板，再开动红皮遥控小车按下地毯开关吧！"
            )
        case .library:
            return KText(
                "Garden storytime is starting outside, and the library reading-room door clicked shut! Read the 3 wall clocks, inspect tiny book clues with a magnifying glass, sort A–D storybooks, and craft the Golden Bookmark Key.",
                "花园故事会马上开始啦，可图书馆阅览室木门反锁了！读出墙上三面时钟、用放大镜看微缩故事书、把 A–D 绘本排好顺序，拼出「金色书签钥匙」吧！"
            )
        case .greenhouse:
            return KText(
                "Monarch butterflies are fluttering in the orchard outside, and the sliding glass greenhouse door won't budge! Count leaves and petals, water dry seedlings, order the butterfly life cycle, and fill the 15 L solar water tank.",
                "阳光果园里的蝴蝶正在等你，可玻璃温室移门卡住了！数出三盆植物叶片花瓣、给干土幼苗浇水、排好蝴蝶成长四阶段，再给太阳能水箱精确蓄水 15 L 吧！"
            )
        case .artStudio:
            return KText(
                "The weekend Neighborhood Art Show starts in 5 minutes, and the studio balcony door locked! Count polygon sides, snip the ribbon art tube, play a rising piano arpeggio, and complete the stained-glass mirror mosaic.",
                "社区艺术展 5 分钟后开场，可画室阳台门锁住了！数出几何画的边数、用手工剪刀剪开彩带画筒、弹响迷你钢琴琶音，再补全左右镜面对称彩绘墙吧！"
            )
        case .cornerBakery:
            return KText(
                "Fresh croissants just came out of the oven, and the bakery front door latched shut! Count display treats, dust flour off the prep board, complete 8/8 whole cake fractions, and ring up 45¢ at the vintage register.",
                "热腾腾的可颂刚出炉，可面包店薄荷绿大门反锁了！数出甜品橱窗点心、刷开案板面粉线索、拼满 8/8 完整蛋糕分数，并在复古收银机凑出 45¢ 吧！"
            )
        case .scienceMuseum:
            return KText(
                "The outdoor Dino Parade is starting in the museum courtyard, and the gallery door clicked shut! Count fossil exhibits, reveal UV ink clues, test which items attract a magnet, and power up the 3-switch circuit wall.",
                "博物馆庭院的恐龙巡游快开始啦，可展厅木门锁住了！数清化石展柜展品、用紫外线手电照出隐藏笔记、完成磁铁吸物实验，并点亮三开关电路墙吧！"
            )
        case .petShop:
            return KText(
                "Sunny puppy playtime is starting in the park outside, and the yellow Dutch garden door stuck! Count pet toys, brush the sandy paw mat, match every pet's healthy snack, and balance the 12 g brass scale.",
                "公园草地上的小狗派对快开场啦，可黄色花园荷兰门锁住了！数清萌宠玩具架、刷净爪印草垫线索、给四只小动物配好健康零食，并配平 12 g 黄铜天平吧！"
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
                "Hooray! The French patio doors swing wide into the sunny backyard picnic! Next stop: The Neighborhood Library!",
                "耶！法式玻璃门敞开，阳光花园野餐开始啦！下一站：阳光社区图书馆！"
            )
        case .library:
            return KText(
                "Wonderful reading! The arched oak library door opens onto the sunny storytime courtyard! Next stop: The Sunny Greenhouse!",
                "小小图书管理员太棒啦！拱形橡木门通向阳光故事花园！下一站：阳光植物温室！"
            )
        case .greenhouse:
            return KText(
                "Splendid science! The glass greenhouse door glides open to a garden full of butterflies! Next stop: Family Art & Music Studio!",
                "小小植物学家真厉害！玻璃温室大门滑开，漫天蝴蝶飞舞！下一站：家庭艺术与音乐画室！"
            )
        case .artStudio:
            return KText(
                "Bravo! The mint studio balcony door swings open to applause at the Art Show! Next stop: The Corner Bakery!",
                "太精彩了！薄荷绿画室门打开，艺术展掌声雷动！下一站：街角面包甜品店！"
            )
        case .cornerBakery:
            return KText(
                "Ding! The mint bakery door opens to morning sunshine and sweet smells! Next stop: Children's Science Museum!",
                "叮当！薄荷绿面包店大门敞开，满街都是烘焙香气！下一站：儿童科学博物馆！"
            )
        case .scienceMuseum:
            return KText(
                "Eureka! The Museum Exit door opens right onto the sunny courtyard! Final stop: The Cozy Pet Shop!",
                "小小科学家太棒啦！展厅大门打开通向阳光庭院！最后一站：阳光萌宠小店！"
            )
        case .petShop:
            return KText(
                "Woohoo! The sunny yellow garden door swings wide to the park! You mastered all 9 real-world rooms like a Grand Detective!",
                "耶！黄色花园大门通向阳光草坪！你像超级大侦探一样通关了全部 9 间真实生活房间！"
            )
        }
    }

    var nextRoom: KidsRoomID? {
        switch self {
        case .treehouse:     return .bakery
        case .bakery:        return .dinoLab
        case .dinoLab:       return .library
        case .library:       return .greenhouse
        case .greenhouse:    return .artStudio
        case .artStudio:     return .cornerBakery
        case .cornerBakery:  return .scienceMuseum
        case .scienceMuseum: return .petShop
        case .petShop:       return nil
        }
    }

    var emoji: String {
        switch self {
        case .treehouse:     return "🛏️"
        case .bakery:        return "🏫"
        case .dinoLab:       return "🏡"
        case .library:       return "📚"
        case .greenhouse:    return "🌿"
        case .artStudio:     return "🎨"
        case .cornerBakery:  return "🥐"
        case .scienceMuseum: return "🦕"
        case .petShop:       return "🐾"
        }
    }

    var accentHex: String {
        switch self {
        case .treehouse:     return "2EA86F"
        case .bakery:        return "F06595"
        case .dinoLab:       return "4C7CF3"
        case .library:       return "8F5CE0"
        case .greenhouse:    return "1FA389"
        case .artStudio:     return "F08C00"
        case .cornerBakery:  return "E65A8C"
        case .scienceMuseum: return "3B6EE8"
        case .petShop:       return "E57038"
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
        case (.treehouse, .front):  return "bed_w1"
        case (.treehouse, .right):  return "bed_w2"
        case (.treehouse, .back):   return "bed_w3"
        case (.treehouse, .left):   return "bed_w4"

        case (.bakery, .front):     return "cls_w1"
        case (.bakery, .right):     return "cls_w2"
        case (.bakery, .back):      return "cls_w3"
        case (.bakery, .left):      return "cls_w4"

        case (.dinoLab, .front):    return "hom_w1"
        case (.dinoLab, .right):    return "hom_w2"
        case (.dinoLab, .back):     return "hom_w3"
        case (.dinoLab, .left):     return "hom_w4"

        case (.library, .front):    return "lib_w1"
        case (.library, .right):    return "lib_w2"
        case (.library, .back):     return "lib_w3"
        case (.library, .left):     return "lib_w4"

        case (.greenhouse, .front): return "grn_w1"
        case (.greenhouse, .right): return "grn_w2"
        case (.greenhouse, .back):  return "grn_w3"
        case (.greenhouse, .left):  return "grn_w4"

        case (.artStudio, .front):     return "art_w1"
        case (.artStudio, .right):     return "art_w2"
        case (.artStudio, .back):      return "art_w3"
        case (.artStudio, .left):      return "art_w4"

        case (.cornerBakery, .front):  return "bak_w1"
        case (.cornerBakery, .right):  return "bak_w2"
        case (.cornerBakery, .back):   return "bak_w3"
        case (.cornerBakery, .left):   return "bak_w4"

        case (.scienceMuseum, .front): return "mus_w1"
        case (.scienceMuseum, .right): return "mus_w2"
        case (.scienceMuseum, .back):  return "mus_w3"
        case (.scienceMuseum, .left):  return "mus_w4"

        case (.petShop, .front):       return "pet_w1"
        case (.petShop, .right):       return "pet_w2"
        case (.petShop, .back):        return "pet_w3"
        case (.petShop, .left):        return "pet_w4"
        }
    }

    func title(for room: KidsRoomID) -> KText {
        switch (room, self) {
        case (.treehouse, .front):     return KText("Window & Bedroom Door", "阳光窗与卧室门")
        case (.treehouse, .right):     return KText("Study Desk & Toy Chest", "书桌与玩具宝箱")
        case (.treehouse, .back):      return KText("Bed & Oak Bookshelf", "小木床与书架")
        case (.treehouse, .left):      return KText("Wardrobe & Night-Light Box", "衣柜与彩虹夜灯盒")

        case (.bakery, .front):        return KText("Chalkboard & Hallway Door", "绿黑板与教室门")
        case (.bakery, .right):        return KText("Teacher Desk & Cubbies", "讲台桌与收纳格")
        case (.bakery, .back):         return KText("Music Xylophone Corner", "音乐角与彩虹木琴")
        case (.bakery, .left):         return KText("Science Bench & Beakers", "科学实验台")

        case (.dinoLab, .front):       return KText("Solar Poster & Patio Door", "星图与后院玻璃门")
        case (.dinoLab, .right):       return KText("Kitchen Counter & Key Safe", "厨房台面与钥匙盒")
        case (.dinoLab, .back):        return KText("Living Room Planet Cabinet", "客厅行星展示柜")
        case (.dinoLab, .left):        return KText("Play Rug & Red RC Car", "客厅地毯与遥控车")

        case (.library, .front):       return KText("Wall Clocks & Courtyard Door", "挂钟与花园橡木门")
        case (.library, .right):       return KText("Reading Table & Book Lockbox", "阅览桌与紫密码箱")
        case (.library, .back):        return KText("Rainbow Story Bookshelf", "绘本归架书柜")
        case (.library, .left):        return KText("Checkout Desk & Stamp Machine", "还书台与印章机")

        case (.greenhouse, .front):    return KText("Flower Sill & Glass Door", "窗台花盆与温室门")
        case (.greenhouse, .right):    return KText("Potting Bench & Seed Lockbox", "花艺台与种子密码盒")
        case (.greenhouse, .back):     return KText("Butterfly Habitat & Science Board", "蝴蝶生态箱与成长板")
        case (.greenhouse, .left):     return KText("15 L Solar Rainwater Tank", "15 L 太阳能蓄水箱")

        case (.artStudio, .front):     return KText("Shape Gallery & Balcony Door", "几何画廊与画室门")
        case (.artStudio, .right):     return KText("Craft Table & Paint Lockbox", "手工桌与颜料密码盒")
        case (.artStudio, .back):      return KText("Mini Piano Music Corner", "迷你钢琴音乐角")
        case (.artStudio, .left):      return KText("Mirror Symmetry Mosaic Wall", "彩绘镜面对称墙")

        case (.cornerBakery, .front):  return KText("Pastry Case & Bakery Door", "甜品橱窗与面包店门")
        case (.cornerBakery, .right):  return KText("Prep Counter & Recipe Box", "烘焙台与粉色密码盒")
        case (.cornerBakery, .back):   return KText("Cake Fraction Stand & Oven", "蛋糕分数台与复古烤箱")
        case (.cornerBakery, .left):   return KText("Vintage Coin Cash Register", "复古收银机与零钱盘")

        case (.scienceMuseum, .front): return KText("Fossil Display & Exit Door", "化石展柜与展厅大门")
        case (.scienceMuseum, .right): return KText("Discovery Bench & Specimen Box", "探索工作台与标本箱")
        case (.scienceMuseum, .back):  return KText("Magnetism Discovery Wall", "磁铁吸物科学实验墙")
        case (.scienceMuseum, .left):  return KText("Electric Circuit Discovery Wall", "三开关电路实验墙")

        case (.petShop, .front):       return KText("Pet Toy Shelf & Park Door", "萌宠玩具架与公园门")
        case (.petShop, .right):       return KText("Grooming Table & Treat Box", "美容台与爪印密码箱")
        case (.petShop, .back):        return KText("Pet Snack Bar Bowls", "萌宠健康零食喂食台")
        case (.petShop, .left):        return KText("12 g Brass Balance Scale", "12 g 黄铜双盘天平")
        }
    }

    var turnLeft: KidsWall { KidsWall(rawValue: (rawValue + 3) % 4) ?? .front }
    var turnRight: KidsWall { KidsWall(rawValue: (rawValue + 1) % 4) ?? .front }
}

enum KidsItemID: String, CaseIterable, Codable, Identifiable {
    // Room 1: Sunny Bedroom
    case magnetWand, toyBattery, rainbowPlug, acornTop, acornBottom, acornKey

    // Room 2: Sunny Classroom
    case whisk, ovenMitt, frostingBag, starLeft, starRight, starBadge

    // Room 3: Family Kitchen & Living Room
    case fossilBrush, powerChip, rocketRing, rocketCrystal, rocketKey

    // Room 4: The Neighborhood Library
    case magGlass, libStampInk, libBookTop, libBookTassel, libKey

    // Room 5: The Sunny Greenhouse
    case waterCan, solarCell, waterValve, sunKeyRing, sunKeyStem, sunKey

    // Room 6: Family Art & Music Studio
    case craftScissors, goldMosaic, studioPlug, artKeyHead, artKeyShaft, artKey

    // Room 7: The Corner Bakery
    case pastryBrush, receiptRoll, pretzelRing, brassStem, bakeryKey

    // Room 8: Children's Science Museum
    case uvFlashlight, circuitBattery, dinoBow, fossilShaft, museumKey

    // Room 9: The Cozy Pet Shop
    case petBrush, scalePin, pawBow, collarShaft, petKey

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .magnetWand:     return "🧲"
        case .toyBattery:     return "🔋"
        case .rainbowPlug:    return "🔌"
        case .acornTop:       return "🗝️"
        case .acornBottom:    return "🔧"
        case .acornKey:       return "🔑"

        case .whisk:          return "🥄"
        case .ovenMitt:       return "🧤"
        case .frostingBag:    return "🧪"
        case .starLeft:       return "🌗"
        case .starRight:      return "🌓"
        case .starBadge:      return "⭐"

        case .fossilBrush:    return "🖌️"
        case .powerChip:      return "🔋"
        case .rocketRing:     return "⭕"
        case .rocketCrystal:  return "💎"
        case .rocketKey:      return "🔑"

        case .magGlass:       return "🔍"
        case .libStampInk:    return "🟣"
        case .libBookTop:     return "🔖"
        case .libBookTassel:  return "✨"
        case .libKey:         return "🔑"

        case .waterCan:       return "🚿"
        case .solarCell:      return "☀️"
        case .waterValve:     return "⚙️"
        case .sunKeyRing:     return "🌻"
        case .sunKeyStem:     return "🌿"
        case .sunKey:         return "🔑"

        case .craftScissors:  return "✂️"
        case .goldMosaic:     return "🟨"
        case .studioPlug:     return "🔌"
        case .artKeyHead:     return "🎨"
        case .artKeyShaft:    return "🗝️"
        case .artKey:         return "🔑"

        case .pastryBrush:    return "🖌️"
        case .receiptRoll:    return "🧾"
        case .pretzelRing:    return "🥨"
        case .brassStem:      return "🗝️"
        case .bakeryKey:      return "🔑"

        case .uvFlashlight:   return "🔦"
        case .circuitBattery: return "🔋"
        case .dinoBow:        return "🦕"
        case .fossilShaft:    return "🦴"
        case .museumKey:      return "🔑"

        case .petBrush:       return "🪮"
        case .scalePin:       return "📍"
        case .pawBow:         return "🐾"
        case .collarShaft:    return "🗝️"
        case .petKey:         return "🔑"
        }
    }

    var name: KText {
        switch self {
        case .magnetWand:     return KText("Toy Magnet", "马蹄小磁铁")
        case .toyBattery:     return KText("AA Battery", "5号小电池")
        case .rainbowPlug:    return KText("Night-Light Plug", "夜灯电源插头")
        case .acornTop:       return KText("Key Handle (Top)", "钥匙柄（上半）")
        case .acornBottom:    return KText("Key Blade (Bottom)", "钥匙齿（下半）")
        case .acornKey:       return KText("Brass Bedroom Key", "完整卧室钥匙")

        case .whisk:          return KText("Wooden Stir Spoon", "木质搅拌勺")
        case .ovenMitt:       return KText("Safety Gloves", "科学隔热手套")
        case .frostingBag:    return KText("Blue Lab Solution", "蓝色实验液")
        case .starLeft:       return KText("Hall Pass (Left)", "星章（左半）")
        case .starRight:      return KText("Hall Pass (Right)", "星章（右半）")
        case .starBadge:      return KText("Golden Hall Pass", "完整金色通行星章")

        case .fossilBrush:    return KText("Pastry Brush", "厨房小毛刷")
        case .powerChip:      return KText("RC Car Battery", "遥控车电池组")
        case .rocketRing:     return KText("Patio Key Ring", "庭院钥匙环")
        case .rocketCrystal:  return KText("Key Star Charm", "钥匙星形挂饰")
        case .rocketKey:      return KText("Backyard Patio Key", "完整后院门钥匙")

        case .magGlass:       return KText("Magnifying Glass", "黄铜放大镜")
        case .libStampInk:    return KText("Library Stamp Ink", "图书馆印章墨盒")
        case .libBookTop:     return KText("Bookmark Top", "书签钥匙头")
        case .libBookTassel:  return KText("Golden Tassel", "金色书签穗")
        case .libKey:         return KText("Golden Bookmark Key", "完整金色书签钥匙")

        case .waterCan:       return KText("Green Watering Can", "薄荷绿洒水壶")
        case .solarCell:      return KText("Solar Panel Cell", "太阳能电池片")
        case .waterValve:     return KText("Brass Water Valve", "黄铜水管阀门")
        case .sunKeyRing:     return KText("Sunflower Ring", "向日葵钥匙环")
        case .sunKeyStem:     return KText("Leaf Key Stem", "绿叶钥匙杆")
        case .sunKey:         return KText("Sunflower Garden Key", "完整向日葵温室钥匙")

        case .craftScissors:  return KText("Craft Scissors", "儿童手工剪刀")
        case .goldMosaic:     return KText("Gold Mosaic Tile", "金色马赛克砖")
        case .studioPlug:     return KText("Studio Light Plug", "画室灯箱插头")
        case .artKeyHead:     return KText("Palette Key Head", "调色盘钥匙头")
        case .artKeyShaft:    return KText("Brass Key Shaft", "黄铜钥匙杆")
        case .artKey:         return KText("Master Artist Key", "完整艺术画室钥匙")

        case .pastryBrush:    return KText("Blue Pastry Brush", "蓝色硅胶烘焙刷")
        case .receiptRoll:    return KText("Pink Receipt Roll", "粉色收银纸卷")
        case .pretzelRing:    return KText("Golden Pretzel Bow", "金色椒盐钥匙头")
        case .brassStem:      return KText("Brass Key Blade", "黄铜钥匙齿")
        case .bakeryKey:      return KText("Golden Pretzel Key", "完整面包店金钥匙")

        case .uvFlashlight:   return KText("Purple UV Flashlight", "紫色紫外线手电")
        case .circuitBattery: return KText("9V Museum Battery", "9V 科学电池")
        case .dinoBow:        return KText("Brass Dino Key Head", "黄铜恐龙钥匙头")
        case .fossilShaft:    return KText("Steel Key Shaft", "精钢钥匙杆")
        case .museumKey:      return KText("Golden Dino Key", "完整恐龙博物馆钥匙")

        case .petBrush:       return KText("Soft Pet Brush", "柔软宠物梳")
        case .scalePin:       return KText("Brass Scale Pointer", "黄铜天平指针")
        case .pawBow:         return KText("Golden Paw Head", "金色爪印钥匙头")
        case .collarShaft:    return KText("Silver Key Blade", "银色项圈钥匙齿")
        case .petKey:         return KText("Golden Paw-Tag Key", "完整金色爪印钥匙")
        }
    }

    var tip: KText {
        switch self {
        case .magnetWand:     return KText("A strong red horseshoe magnet! Reach shiny metal things under the bed.", "书桌上的红色小磁铁！能把滚进床底的金属东西吸出来。")
        case .toyBattery:     return KText("Powers up the 3-bulb Rainbow Night-Light Box on Wall 4!", "可以给4号墙的彩虹夜灯盒供电！")
        case .rainbowPlug:    return KText("Plugs into the Rainbow Night-Light Box to unlock the bedroom door latch!", "插到彩虹夜灯盒上就能连通卧室门锁！")
        case .acornTop:       return KText("Top half of your bedroom key! Combine with Key Blade in your Backpack.", "卧室钥匙上半段！在小书包里和「钥匙齿」拼合吧。")
        case .acornBottom:    return KText("Bottom half of your bedroom key! Combine with Key Handle in your Backpack.", "卧室钥匙下半段！在小书包里和「钥匙柄」拼合吧。")
        case .acornKey:       return KText("Your complete Brass Bedroom Key! Opens the blue bedroom door on Wall 1.", "完整的黄铜卧室钥匙！打开1号墙的天蓝色卧室门吧。")

        case .whisk:          return KText("Use at the Science Beaker Station on Wall 4!", "从教室收纳格找到的木勺，用来搅拌4号墙的科学烧杯！")
        case .ovenMitt:       return KText("Heat-safe classroom science gloves for opening the warm warming cabinet!", "科学课隔热手套，戴上就能安全打开暖呼呼的恒温箱！")
        case .frostingBag:    return KText("Pour into the measuring beaker on the Science Table!", "倒进4号墙科学桌的玻璃量杯里做配比实验！")
        case .starLeft:       return KText("Left half of the Golden Hall Pass! Combine with the Right half.", "金色通行星章左半块！和小书包里的右半块拼合吧。")
        case .starRight:      return KText("Right half of the Golden Hall Pass! Combine with the Left half.", "金色通行星章右半块！和小书包里的左半块拼合吧。")
        case .starBadge:      return KText("Complete Golden Hall Pass! Unlocks the wooden classroom hallway door!", "完整的金色通行星章！打开1号墙的木质教室大门去课间玩吧！")

        case .fossilBrush:    return KText("Great for sweeping white flour off the cutting board!", "干净的木柄厨房小刷，刚好扫开案板上的面粉找线索！")
        case .powerChip:      return KText("Pop into the red RC Toy Car on the living room play rug!", "装进客厅地毯上的红色遥控小车里，启动它去按星形开关！")
        case .rocketRing:     return KText("Combine with the Key Star Charm in your Backpack.", "蓝色厨房钥匙盒里的钥匙环！和星形挂饰拼合吧。")
        case .rocketCrystal:  return KText("Combine with Patio Key Ring in your Backpack.", "客厅行星柜抽屉里的星形挂饰！和庭院钥匙环拼合吧。")
        case .rocketKey:      return KText("Opens the white French glass door to the sunny garden!", "完整的后院门钥匙！打开1号墙法式玻璃门去花园野餐吧！")

        case .magGlass:       return KText("Read super-tiny print inside the open storybook on Wall 2!", "用来看清2号墙摊开故事书里的超小线索字迹！")
        case .libStampInk:    return KText("Insert into the Checkout Return Machine on Wall 4!", "装进4号墙的图书馆还书印章机！")
        case .libBookTop:     return KText("Top half of the library key! Combine with Golden Tassel.", "书签钥匙上半段！和小书包里的「金色书签穗」拼合吧。")
        case .libBookTassel:  return KText("Bottom half of the library key! Combine with Bookmark Top.", "书签钥匙下半段！和小书包里的「书签钥匙头」拼合吧。")
        case .libKey:         return KText("Opens the arched wooden courtyard door on Wall 1!", "完整的金色书签钥匙！打开1号墙花园橡木门去听故事会吧！")

        case .waterCan:       return KText("Water the thirsty dry seedlings on Wall 2's potting bench!", "给2号墙花艺台干巴巴的幼苗花盆浇浇水吧！")
        case .solarCell:      return KText("Powers the 15 L Solar Rainwater Tank on Wall 4!", "装到4号墙的太阳能蓄水箱上供电！")
        case .waterValve:     return KText("Attaches to the 15 L Rainwater Tank pipe on Wall 4!", "拧到4号墙蓄水箱的黄铜水管上！")
        case .sunKeyRing:     return KText("Combine with Leaf Key Stem in your Backpack!", "向日葵钥匙环！和「绿叶钥匙杆」拼合成完整温室钥匙！")
        case .sunKeyStem:     return KText("Combine with Sunflower Ring in your Backpack!", "绿叶钥匙杆！和「向日葵钥匙环」拼合成完整温室钥匙！")
        case .sunKey:         return KText("Slides open the glass Greenhouse Door on Wall 1!", "完整的向日葵温室钥匙！拉开1号墙玻璃温室大门吧！")

        case .craftScissors:  return KText("Snip the bright red ribbon tied around the Art Tube on Wall 2!", "用来剪开2号墙绑着红丝带的画筒！")
        case .goldMosaic:     return KText("Pop into the Mirror Symmetry Mosaic frame on Wall 4!", "镶进4号墙的彩绘镜面对称墙框架！")
        case .studioPlug:     return KText("Plugs into the Stained-Glass Mosaic Frame on Wall 4!", "插到4号墙彩绘镜面对称墙的灯箱插座上！")
        case .artKeyHead:     return KText("Combine with Brass Key Shaft in your Backpack!", "调色盘钥匙头！和「黄铜钥匙杆」拼合成完整画室钥匙！")
        case .artKeyShaft:    return KText("Combine with Palette Key Head in your Backpack!", "黄铜钥匙杆！和「调色盘钥匙头」拼合成完整画室钥匙！")
        case .artKey:         return KText("Opens the mint-green Studio Balcony Door on Wall 1!", "完整的艺术画室钥匙！打开1号墙薄荷绿画室阳台门吧！")

        case .pastryBrush:    return KText("Dust white flour off the prep board on Wall 2 to read the baker's secret note!", "用来轻轻刷开2号墙案板上的面粉，看清面包师的秘密笔记！")
        case .receiptRoll:    return KText("Load into the vintage mint Cash Register on Wall 4!", "装进4号墙薄荷绿复古收银机的纸卷槽！")
        case .pretzelRing:    return KText("Top half of the bakery key! Combine with Brass Key Blade.", "面包店钥匙上半段！和小书包里的「黄铜钥匙齿」拼合吧。")
        case .brassStem:      return KText("Bottom half of the bakery key! Combine with Golden Pretzel Bow.", "面包店钥匙下半段！和小书包里的「金色椒盐钥匙头」拼合吧。")
        case .bakeryKey:      return KText("Unlocks the mint-green Corner Bakery front door on Wall 1!", "完整的面包店金钥匙！打开1号墙薄荷绿店门迎接客人吧！")

        case .uvFlashlight:   return KText("Shine purple UV light on the open Field Notebook on Wall 2!", "用紫色紫外线光照一照2号墙摊开的科学观察笔记吧！")
        case .circuitBattery: return KText("Snap into the battery cradle on Wall 4's Electric Circuit Wall!", "扣进4号墙三开关电路实验墙左侧的电池槽！")
        case .dinoBow:        return KText("Top half of the museum key! Combine with Steel Key Shaft.", "恐龙钥匙上半段！和小书包里的「精钢钥匙杆」拼合吧。")
        case .fossilShaft:    return KText("Bottom half of the museum key! Combine with Brass Dino Key Head.", "恐龙钥匙下半段！和小书包里的「黄铜恐龙钥匙头」拼合吧。")
        case .museumKey:      return KText("Opens the oak Museum Exit Door on Wall 1!", "完整的恐龙博物馆钥匙！打开1号墙展厅大门去庭院看恐龙巡游吧！")

        case .petBrush:       return KText("Gently brush sand & fur off the woven Paw Mat on Wall 2!", "用软梳轻轻刷净2号墙的爪印草垫，露出隐藏提示！")
        case .scalePin:       return KText("Insert into the Brass Balance Scale latch on Wall 4!", "插进4号墙黄铜双盘天平旁的指针卡槽！")
        case .pawBow:         return KText("Top half of the pet shop key! Combine with Silver Key Blade.", "爪印钥匙上半段！和小书包里的「银色项圈钥匙齿」拼合吧。")
        case .collarShaft:    return KText("Bottom half of the pet shop key! Combine with Golden Paw Head.", "爪印钥匙下半段！和小书包里的「金色爪印钥匙头」拼合吧。")
        case .petKey:         return KText("Opens the sunny yellow Dutch Park Door on Wall 1!", "完整的金色爪印钥匙！打开1号墙黄色公园大门吧！")
        }
    }

    static func craft(_ a: KidsItemID, _ b: KidsItemID) -> KidsItemID? {
        let s = Set([a, b])
        if s == Set([.acornTop, .acornBottom]) { return .acornKey }
        if s == Set([.starLeft, .starRight]) { return .starBadge }
        if s == Set([.rocketRing, .rocketCrystal]) { return .rocketKey }
        if s == Set([.libBookTop, .libBookTassel]) { return .libKey }
        if s == Set([.sunKeyRing, .sunKeyStem]) { return .sunKey }
        if s == Set([.artKeyHead, .artKeyShaft]) { return .artKey }
        if s == Set([.pretzelRing, .brassStem]) { return .bakeryKey }
        if s == Set([.dinoBow, .fossilShaft]) { return .museumKey }
        if s == Set([.pawBow, .collarShaft]) { return .petKey }
        return nil
    }
}

enum KidsModalID: String, Identifiable {
    // Room 1: Bedroom
    case treeBirdWindow, treeEasel, treeToyChest, treePatternShelf, treeKnotHole, treeRainbowBox, treeTrapdoor

    // Room 2: Classroom
    case bakeMenuBoard, bakeCashRegister, bakeCandyBells, bakeCookieOven, bakeMixer, bakeExitDoor

    // Room 3: Family Kitchen & Living Room
    case dinoPlanetBanner, dinoSandbox, dinoLocker, dinoPlanetConsole, dinoCodingGrid, dinoRocketHatch

    // Room 4: The Neighborhood Library
    case libClocks, libTinyBook, libLockbox, libBookSort, libCheckout, libExitDoor

    // Room 5: The Sunny Greenhouse
    case grnPetalChart, grnSeedlings, grnSeedBox, grnLifeCycle, grnWaterTank, grnExitDoor

    // Room 6: Family Art & Music Studio
    case artShapeChart, artRibbonTube, artPaintBox, artPiano, artSymmetry, artExitDoor

    // Room 7: The Corner Bakery
    case bakDisplayCase, bakFlourBoard, bakRecipeBox, bakCakeFraction, bakRegister, bakExitDoor

    // Room 8: Children's Science Museum
    case musFossilCase, musNotebook, musSpecimenBox, musMagnetLab, musCircuitWall, musExitDoor

    // Room 9: The Cozy Pet Shop
    case petToyShelf, petPawMat, petTreatBox, petSnackBar, petBalanceScale, petExitDoor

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

        case .libClocks:         return KText("Library Storytime Wall Clocks", "阅览室故事会挂钟")
        case .libTinyBook:       return KText("Tiny-Print Illustrated Storybook", "微缩小字绘本线索")
        case .libLockbox:        return KText("Purple Librarian Book Lockbox", "紫色图书管理员密码箱")
        case .libBookSort:       return KText("A–D Storybooks Shelf Sorter", "A–D 绘本首字母归架")
        case .libCheckout:       return KText("Word-Opposites Return Machine", "反义词还书印章机")
        case .libExitDoor:       return KText("Arched Oak Courtyard Door", "拱形橡木花园大门")

        case .grnPetalChart:     return KText("Greenhouse Windowsill Plants", "温室窗台三盆小植物")
        case .grnSeedlings:      return KText("Thirsty Dry Seedlings Tray", "干巴巴的小幼苗托盘")
        case .grnSeedBox:        return KText("Teal Wooden Seed Lockbox", "青绿色木质种子密码盒")
        case .grnLifeCycle:      return KText("Butterfly Life-Cycle Science Board", "蝴蝶成长四阶段科普板")
        case .grnWaterTank:      return KText("15 L Solar Rainwater Tank", "15 L 太阳能蓄水箱")
        case .grnExitDoor:       return KText("Sliding Glass Greenhouse Door", "推拉玻璃温室大门")

        case .artShapeChart:     return KText("Geometric Polygons Gallery", "几何多边形艺术画廊")
        case .artRibbonTube:     return KText("Ribbon-Tied Art Poster Tube", "绑着红丝带的画筒")
        case .artPaintBox:       return KText("Sky-Blue Paint Supply Lockbox", "天蓝色颜料密码箱")
        case .artPiano:          return KText("Mini Acoustic Piano Melody", "迷你立式钢琴旋律台")
        case .artSymmetry:       return KText("Stained-Glass Mirror Mosaic", "彩绘镜面对称马赛克墙")
        case .artExitDoor:       return KText("Mint Studio Balcony Door", "薄荷绿画室阳台大门")

        case .bakDisplayCase:    return KText("Glass Pastry Display Case", "甜品玻璃陈列橱窗")
        case .bakFlourBoard:     return KText("Flour-Dusted Prep Board", "撒粉烘焙木案板")
        case .bakRecipeBox:      return KText("Pink Metal Recipe Lockbox", "粉色金属配方密码盒")
        case .bakCakeFraction:   return KText("8/8 Whole Cake Fraction Tray", "8/8 完整蛋糕分数拼盘")
        case .bakRegister:       return KText("45¢ Vintage Coin Cash Register", "45¢ 复古零钱收银机")
        case .bakExitDoor:       return KText("Mint Corner Bakery Door", "薄荷绿面包店大门")

        case .musFossilCase:     return KText("Dinosaur Fossil & Gem Case", "恐龙化石与晶洞展柜")
        case .musNotebook:       return KText("Secret-Ink Field Notebook", "紫外线隐形观察笔记")
        case .musSpecimenBox:    return KText("Navy Museum Specimen Lockbox", "蓝金博物馆标本密码箱")
        case .musMagnetLab:      return KText("Magnetism Discovery Lab", "磁铁吸物科学实验墙")
        case .musCircuitWall:    return KText("Electric Circuit Switchboard", "三开关电路实验墙")
        case .musExitDoor:       return KText("Oak Museum Exit Door", "博物馆橡木庭院大门")

        case .petToyShelf:       return KText("Pet Shop Toy Display Shelf", "萌宠玩具陈列架")
        case .petPawMat:         return KText("Sandy Woven Paw Mat", "沙尘爪印编织草垫")
        case .petTreatBox:       return KText("Coral Paw-Print Lockbox", "珊瑚橘爪印密码箱")
        case .petSnackBar:       return KText("Healthy Pet Snack Bar", "萌宠健康零食配对台")
        case .petBalanceScale:   return KText("12 g Brass Balance Scale", "12 g 黄铜双盘天平")
        case .petExitDoor:       return KText("Sunny Yellow Park Door", "黄色阳光公园大门")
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
    case doorsMap
    case doorsPlaying(Int)
}
