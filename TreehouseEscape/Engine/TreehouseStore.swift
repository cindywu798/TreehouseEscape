import Combine
import Foundation
import SwiftUI

struct KidsRoomState: Codable {
    var wall: KidsWall = .front
    var backpack: [KidsItemID] = []
    var stickers: [KidsClueSticker] = []
    var elapsedSeconds: Int = 0
    var hintsUsed: Int = 0
    var escaped: Bool = false

    // MARK: Room 1 — Sunny Treehouse
    var magnetTaken: Bool = false
    var chestDigits: [Int] = [0, 0, 0] // target: 3, 5, 2 (Red, Blue, Yellow birds)
    var chestUnlocked: Bool = false
    var chestLootTaken: Bool = false

    var knotHoleFished: Bool = false // uses magnetWand -> gives acornBottom

    // Pattern Shelf: 3 fun patterns (0: Shape ▲=2, 1: Fruit 🍎=0, 2: Skip-count 8=1)
    var patternChoices: [Int] = [-1, -1, -1]
    var patternSolved: Bool = false
    var plugTaken: Bool = false

    // Rainbow Lantern Mixer: needs battery + plug + 3 color-mix answers (0=Orange, 1=Green, 2=Purple)
    var batteryInserted: Bool = false
    var plugInserted: Bool = false
    var lanternColors: [Int] = [0, 0, 0] // options per slot: 0:Pink, 1:Orange, 2:Green, 3:Purple -> target [1, 2, 3]
    var rainbowSolved: Bool = false // unlocks trapdoor latch

    // MARK: Room 2 — Candy Bakery
    var whiskTaken: Bool = false
    var regDigits: [Int] = [0, 0, 0] // target: 7, 8, 9 (4+3, 5+3, 4+5)
    var regUnlocked: Bool = false
    var regLootTaken: Bool = false // gives ovenMitt + starLeft

    // Rainbow Candy Bells: 5 bells (0:Pink, 1:Blue, 2:Yellow, 3:Mint, 4:Purple) -> target Pink(0), Yellow(2), Mint(3), Blue(1)
    var bellProgress: [Int] = []
    var bellsSolved: Bool = false
    var frostingTaken: Bool = false

    var ovenOpened: Bool = false // needs ovenMitt -> gives starRight

    // Sprinkle Math Mixer: needs whisk + frostingBag + scoops summing to 11 from [+2, +4, +5, +7]
    var whiskAttached: Bool = false
    var frostingAttached: Bool = false
    var scoopSelected: [Bool] = [false, false, false, false]
    var mixerSolved: Bool = false // pops frosting latch off gingerbread door

    // MARK: Room 3 — Dino Space Lab
    var brushTaken: Bool = false
    var sandBrushed: Bool = false // needs fossilBrush -> reveals 3-5-4 dino toes
    var lockerDigits: [Int] = [0, 0, 0] // target: 3, 5, 4
    var lockerUnlocked: Bool = false
    var lockerLootTaken: Bool = false // gives rocketRing + powerChip

    // Solar System Planet Order: Mercury(0), Earth(1), Mars(2), Saturn(3)
    var planetProgress: [Int] = []
    var planetsSolved: Bool = false
    var crystalTaken: Bool = false

    // Robo-Dino 4x4 Coding Grid: Start (row 3, col 0), Goal Star (row 0, col 3), Rocks at (2,1), (1,2), (2,2)
    var chipInserted: Bool = false
    var dinoRow: Int = 3
    var dinoCol: Int = 0
    var codingSolved: Bool = false // powers Patio Door

    // MARK: Room 4 — The Neighborhood Library
    var magTaken: Bool = false
    var libBoxDigits: [Int] = [0, 0, 0] // target: 2, 4, 8 (wall clocks)
    var libBoxUnlocked: Bool = false
    var libBoxLootTaken: Bool = false // gives libBookTop + libStampInk
    var libBookInspected: Bool = false // uses magGlass -> reveals A-B-C-D order
    var libBookProgress: [Int] = [] // target: [0, 1, 2, 3] Animals, Boats, Clouds, Dinosaurs
    var libBookSolved: Bool = false
    var libTasselTaken: Bool = false // gives libBookTassel
    var libInkInserted: Bool = false
    var libOppositeChoices: [Int] = [-1, -1, -1] // target: [0, 1, 2] Cold, Short, Night
    var libCheckoutSolved: Bool = false

    // MARK: Room 5 — The Sunny Greenhouse
    var waterCanTaken: Bool = false
    var grnBoxDigits: [Int] = [0, 0, 0] // target: 4, 6, 3 (Clover, Daisy, Sprout)
    var grnBoxUnlocked: Bool = false
    var grnBoxLootTaken: Bool = false // gives sunKeyRing + solarCell
    var grnSeedlingsWatered: Bool = false // uses waterCan -> gives sunKeyStem
    var grnCycleProgress: [Int] = [] // target: [0, 1, 2, 3] Egg, Caterpillar, Chrysalis, Butterfly
    var grnCycleSolved: Bool = false
    var grnValveTaken: Bool = false // gives waterValve
    var grnSolarInserted: Bool = false
    var grnValveInserted: Bool = false
    var grnBucketsSelected: [Bool] = [false, false, false, false] // [+2, +5, +8, +10] -> sum 15
    var grnTankSolved: Bool = false

    // MARK: Room 6 — Family Art & Music Studio
    var scissorsTaken: Bool = false
    var artBoxDigits: [Int] = [0, 0, 0] // target: 3, 5, 6 (Triangle, Pentagon, Hexagon)
    var artBoxUnlocked: Bool = false
    var artBoxLootTaken: Bool = false // gives artKeyHead + goldMosaic
    var artRibbonSnipped: Bool = false // uses craftScissors -> gives artKeyShaft
    var artPianoProgress: [Int] = [] // target: [0, 2, 3, 4] C(Do), E(Mi), G(Sol), C5(Do)
    var artPianoSolved: Bool = false
    var artPlugTaken: Bool = false // gives studioPlug
    var artTileInserted: Bool = false
    var artPlugInserted: Bool = false
    var artMirrorTiles: [Int] = [0, 0, 0] // options 0:☀️, 1:⭐, 2:💎, 3:🌈 -> target [1, 2, 3]
    var artMosaicSolved: Bool = false

    // MARK: Room 7 — The Corner Bakery
    var pastryBrushTaken: Bool = false
    var bakBoxDigits: [Int] = [0, 0, 0] // target: 5, 3, 6 (Donuts, Cupcakes, Croissants)
    var bakBoxUnlocked: Bool = false
    var bakBoxLootTaken: Bool = false // gives pretzelRing + receiptRoll
    var bakBoardBrushed: Bool = false // uses pastryBrush -> reveals 8/8 & 45¢ clue
    var bakSlicesSelected: [Bool] = [false, false, false, false] // [+1, +2, +3, +5] eighths + 2/8 on stand -> 8/8
    var bakCakeSolved: Bool = false
    var bakStemTaken: Bool = false // gives brassStem
    var bakReceiptInserted: Bool = false
    var bakCoinCents: Int = 0 // target: 45 cents using +5¢, +10¢, +25¢
    var bakRegisterSolved: Bool = false

    // MARK: Room 8 — Children's Science Museum
    var uvFlashlightTaken: Bool = false
    var musBoxDigits: [Int] = [0, 0, 0] // target: 4, 5, 2 (Dino Eggs, Geodes, Ambers)
    var musBoxUnlocked: Bool = false
    var musBoxLootTaken: Bool = false // gives dinoBow + circuitBattery
    var musNotebookRevealed: Bool = false // uses uvFlashlight -> reveals Red ON, Yellow OFF, Blue ON
    var musMagnetPicked: [Bool] = [false, false, false, false, false] // 0:Paperclip(T), 1:Wood(F), 2:Bolt(T), 3:Eraser(F), 4:Key(T)
    var musMagnetSolved: Bool = false
    var musShaftTaken: Bool = false // gives fossilShaft
    var musBatteryInserted: Bool = false
    var musSwitches: [Bool] = [false, false, false] // target: [true, false, true] (Red ON, Yellow OFF, Blue ON)
    var musCircuitSolved: Bool = false

    // MARK: Room 9 — The Cozy Pet Shop
    var petBrushTaken: Bool = false
    var petBoxDigits: [Int] = [0, 0, 0] // target: 6, 2, 5 (Tennis Balls, Red Bones, Blue Fish)
    var petBoxUnlocked: Bool = false
    var petBoxLootTaken: Bool = false // gives pawBow + scalePin
    var petMatBrushed: Bool = false // uses petBrush -> reveals 12 g treat bag clue
    var petDietChoices: [Int] = [-1, -1, -1, -1] // Puppy(0:Bone), Kitty(1:Fish), Bunny(2:Carrot), Parrot(3:Seeds) -> target [0, 1, 2, 3]
    var petSnackSolved: Bool = false
    var petShaftTaken: Bool = false // gives collarShaft
    var petPinInserted: Bool = false
    var petWeightsSelected: [Bool] = [false, false, false, false] // [2, 3, 5, 7] g -> target 12 g (5+7 or 2+3+7)
    var petScaleSolved: Bool = false
}

@MainActor
final class TreehouseStore: ObservableObject {
    @Published var lang: KidsLang {
        didSet {
            guard !suppressSave else { return }
            UserDefaults.standard.set(lang.rawValue, forKey: "TreehouseEscape.lang")
        }
    }

    @Published var route: KidsRoute = .title
    @Published var activeRoom: KidsRoomID = .treehouse
    @Published var sessions: [KidsRoomID: KidsRoomState]
    @Published var records: [KidsRoomID: KidsRoomRecord]

    @Published var activeModal: KidsModalID? = nil
    @Published var selectedItem: KidsItemID? = nil
    @Published var combineMode: Bool = false
    @Published var inspectingItem: KidsItemID? = nil

    @Published var showSketchpad: Bool = false
    @Published var showStickers: Bool = false
    @Published var showPipHint: Bool = false
    @Published var showSettings: Bool = false
    @Published var showVictory: Bool = false
    @Published var sparkleScan: Bool = false

    @Published var pipToast: String? = nil
    @Published var pipToastHappy: Bool = false

    @Published var soundEnabled: Bool {
        didSet { MarimbaSoundEngine.shared.isSoundEnabled = soundEnabled }
    }
    @Published var hapticsEnabled: Bool {
        didSet { KidsHaptics.shared.isEnabled = hapticsEnabled }
    }

    private var suppressSave = false
    private var toastTask: Task<Void, Never>?
    private var timerCancellable: AnyCancellable?

    init() {
        let saved = UserDefaults.standard.string(forKey: "TreehouseEscape.lang")
            .flatMap(KidsLang.init(rawValue:)) ?? .en
        self.lang = saved
        self.soundEnabled = MarimbaSoundEngine.shared.isSoundEnabled
        self.hapticsEnabled = KidsHaptics.shared.isEnabled
        self.sessions = Self.loadSessions()
        self.records = Self.loadRecords()

        timerCancellable = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    var state: KidsRoomState {
        get { sessions[activeRoom] ?? KidsRoomState() }
        set {
            sessions[activeRoom] = newValue
            saveAll()
        }
    }

    func t(_ text: KText) -> String { text.value(lang) }
    func t(_ en: String, _ zh: String) -> String { lang == .en ? en : zh }

    func toggleLang() {
        lang = lang.toggled
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playWoodPop()
    }

    func enterRoom(_ room: KidsRoomID) {
        activeRoom = room
        activeModal = nil
        selectedItem = nil
        combineMode = false
        showSketchpad = false
        showStickers = false
        showPipHint = false
        showVictory = false
        route = .playing(room)
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playPickupSparkle()
        cheerToast(t("Pip says: Let's explore \(room.title.en)!", "皮普说：一起探索「\(room.title.zh)」吧！"), happy: true)
    }

    func resetRoom(_ room: KidsRoomID) {
        sessions[room] = KidsRoomState()
        if activeRoom == room {
            activeModal = nil
            selectedItem = nil
            combineMode = false
            showVictory = false
        }
        saveAll()
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playWoodPop()
        cheerToast(t("Room reset! Ready to play again!", "房间已重置，可以重新挑战啦！"), happy: false)
    }

    func turnLeft() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
            var s = state
            s.wall = s.wall.turnLeft
            state = s
        }
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playWoodPop()
    }

    func turnRight() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
            var s = state
            s.wall = s.wall.turnRight
            state = s
        }
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playWoodPop()
    }

    func goToWall(_ wall: KidsWall) {
        guard wall != state.wall else { return }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
            var s = state
            s.wall = wall
            state = s
        }
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playWoodPop()
    }

    func openModal(_ modal: KidsModalID) {
        activeModal = modal
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playWoodPop()
        autoLogSticker(for: modal)
    }

    func closeModal() {
        activeModal = nil
        KidsHaptics.shared.pop()
    }

    func triggerSparkleScan() {
        sparkleScan = true
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playPickupSparkle()
        Task {
            try? await Task.sleep(nanoseconds: 2_600_000_000)
            sparkleScan = false
        }
    }

    func cheerToast(_ msg: String, happy: Bool) {
        toastTask?.cancel()
        withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) {
            pipToast = msg
            pipToastHappy = happy
        }
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 3_400_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.25)) { pipToast = nil }
        }
    }

    private func tick() {
        guard case .playing(let rm) = route,
              activeRoom == rm,
              !(sessions[rm]?.escaped ?? false),
              !showVictory else { return }
        var s = state
        s.elapsedSeconds += 1
        sessions[rm] = s
        if s.elapsedSeconds % 15 == 0 { saveAll() }
    }

    func formattedTime(_ sec: Int) -> String {
        String(format: "%02d:%02d", sec / 60, sec % 60)
    }

    private func addSticker(_ sticker: KidsClueSticker) {
        var s = state
        guard !s.stickers.contains(where: { $0.id == sticker.id }) else { return }
        s.stickers.append(sticker)
        state = s
    }

    private func autoLogSticker(for modal: KidsModalID) {
        switch modal {
        case .treeBirdWindow:
            addSticker(KidsClueSticker(
                id: "birds", emoji: "🐦",
                title: KText("Window Birdhouse Count", "窗外鸟屋小鸟数"),
                note: KText("Red house = 3 birds, Blue house = 5 birds, Yellow house = 2 birds.", "红鸟屋 = 3只，蓝鸟屋 = 5只，黄鸟屋 = 2只。")
            ))
        case .treeEasel:
            addSticker(KidsClueSticker(
                id: "colors", emoji: "🎨",
                title: KText("Study Desk Color Poster", "书桌混色海报"),
                note: KText("Red + Yellow = Orange · Blue + Yellow = Green · Red + Blue = Purple.", "红+黄 = 橙色 · 蓝+黄 = 绿色 · 红+蓝 = 紫色。")
            ))
        case .bakeMenuBoard:
            addSticker(KidsClueSticker(
                id: "menu", emoji: "🍎",
                title: KText("Chalkboard Math Riddle", "绿黑板加法题"),
                note: KText("Apple = 4, Pencil = 3, Book = 5. Supply Box = (4+3), (5+3), (4+5)!", "苹果=4，铅笔=3，书本=5。密码盒 = (4+3), (5+3), (4+5)！")
            ))
        case .dinoPlanetBanner:
            addSticker(KidsClueSticker(
                id: "planets", emoji: "🪐",
                title: KText("Living Room Solar Poster", "客厅太阳系海报"),
                note: KText("Closest to Sun → Farthest: Mercury (1), Earth (3), Mars (4), Saturn (6).", "离太阳由近到远：水星(1) → 地球(3) → 火星(4) → 土星(6)。")
            ))
        case .libClocks:
            addSticker(KidsClueSticker(
                id: "clocks", emoji: "⏰",
                title: KText("Library Wall Clocks", "阅览室故事挂钟"),
                note: KText("Red = 2:00, Blue = 4:00, Yellow = 8:00 → Lockbox code 2 - 4 - 8!", "红钟 = 2点，蓝钟 = 4点，黄钟 = 8点 → 密码箱 2 - 4 - 8！")
            ))
        case .grnPetalChart:
            addSticker(KidsClueSticker(
                id: "petals", emoji: "🌼",
                title: KText("Greenhouse Plant Count", "温室植物数数"),
                note: KText("Clover = 4 leaves, Daisy = 6 petals, Sprout = 3 leaves → Seed Box 4 - 6 - 3!", "四叶草=4片叶，雏菊=6瓣花，嫩芽=3片叶 → 种子盒 4 - 6 - 3！")
            ))
        case .artShapeChart:
            addSticker(KidsClueSticker(
                id: "shapes", emoji: "🔷",
                title: KText("Polygon Sides Gallery", "几何图形边数"),
                note: KText("Triangle = 3 sides, Pentagon = 5 sides, Hexagon = 6 sides → Paint Box 3 - 5 - 6!", "三角形=3边，五边形=5边，六边形=6边 → 颜料箱 3 - 5 - 6！")
            ))
        case .bakDisplayCase:
            addSticker(KidsClueSticker(
                id: "pastries", emoji: "🍩",
                title: KText("Pastry Display Count", "甜品橱窗数量"),
                note: KText("5 Pink Donuts · 3 Cherry Cupcakes · 6 Golden Croissants → Recipe Box 5 - 3 - 6!", "5个粉甜甜圈 · 3个樱桃纸杯蛋糕 · 6个黄金可颂 → 配方箱 5 - 3 - 6！")
            ))
        case .musFossilCase:
            addSticker(KidsClueSticker(
                id: "fossils", emoji: "🦕",
                title: KText("Fossil Display Count", "化石展柜数量"),
                note: KText("4 Dino Eggs · 5 Purple Geodes · 2 Golden Ambers → Specimen Box 4 - 5 - 2!", "4颗恐龙蛋 · 5块紫晶洞 · 2块金琥珀 → 标本箱 4 - 5 - 2！")
            ))
        case .petToyShelf:
            addSticker(KidsClueSticker(
                id: "pettoys", emoji: "🎾",
                title: KText("Pet Toy Shelf Count", "萌宠玩具数量"),
                note: KText("6 Tennis Balls · 2 Red Dog Bones · 5 Blue Plush Fish → Treat Box 6 - 2 - 5!", "6颗黄网球 · 2根红骨头 · 5条蓝鱼玩偶 → 零食箱 6 - 2 - 5！")
            ))
        default:
            break
        }
    }

    // MARK: - Backpack & Crafting

    func addItem(_ item: KidsItemID) {
        var s = state
        guard !s.backpack.contains(item) else { return }
        s.backpack.append(item)
        state = s
        KidsHaptics.shared.cheer()
        MarimbaSoundEngine.shared.playPickupSparkle()
        cheerToast(t("Yay! Found \(item.name.en)!", "太棒了！找到「\(item.name.zh)」！"), happy: true)
    }

    func useUpItem(_ item: KidsItemID) {
        var s = state
        s.backpack.removeAll { $0 == item }
        state = s
        if selectedItem == item { selectedItem = nil }
    }

    func tapBackpackItem(_ item: KidsItemID) {
        if combineMode {
            if let first = selectedItem {
                if first == item {
                    selectedItem = nil
                    combineMode = false
                    KidsHaptics.shared.pop()
                    return
                }
                if let crafted = KidsItemID.craft(first, item) {
                    var s = state
                    s.backpack.removeAll { $0 == first || $0 == item }
                    s.backpack.append(crafted)
                    state = s
                    selectedItem = crafted
                    combineMode = false
                    KidsHaptics.shared.cheer()
                    MarimbaSoundEngine.shared.playMagicCraft()
                    cheerToast(t("Awesome! You assembled \(crafted.name.en)!", "拼合成功！得到「\(crafted.name.zh)」！"), happy: true)
                } else {
                    combineMode = false
                    KidsHaptics.shared.boing()
                    MarimbaSoundEngine.shared.playBoing()
                    cheerToast(t("Hmm, those two don't snap together. Try another pair!", "咦，这两件拼不到一起哦，换一对试试吧！"), happy: false)
                }
            } else {
                selectedItem = item
                KidsHaptics.shared.pop()
            }
            return
        }

        selectedItem = (selectedItem == item) ? nil : item
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playWoodPop()
    }

    func toggleCombine() {
        combineMode.toggle()
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playWoodPop()
        if combineMode {
            cheerToast(t("Tap two matching halves in your Backpack to snap them together!", "点击小书包里两半匹配的物品，把它们拼成完整的吧！"), happy: false)
        }
    }

    // MARK: - ROOM 1: MY SUNNY BEDROOM

    func pickupMagnetWand() {
        guard !state.magnetTaken else { return }
        var s = state; s.magnetTaken = true; state = s
        addItem(.magnetWand)
    }

    func stepChestDigit(at idx: Int, delta: Int) {
        guard !state.chestUnlocked else { return }
        var s = state
        s.chestDigits[idx] = (s.chestDigits[idx] + delta + 10) % 10
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if s.chestDigits == [3, 5, 2] {
            s.chestUnlocked = true
            state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            cheerToast(t("Awesome counting! The Wooden Toy Chest popped open!", "数得真准！木质玩具宝箱弹开啦！"), happy: true)
        } else {
            state = s
        }
    }

    func collectChestLoot() {
        guard state.chestUnlocked && !state.chestLootTaken else { return }
        var s = state; s.chestLootTaken = true; state = s
        addItem(.acornTop)
        addItem(.toyBattery)
        cheerToast(t("Found Key Handle & AA Battery!", "获得「钥匙柄（上半）」和「5号小电池」！"), happy: true)
    }

    func fishKnotHole() {
        guard !state.knotHoleFished else { return }
        if selectedItem == .magnetWand {
            useUpItem(.magnetWand)
            var s = state; s.knotHoleFished = true; state = s
            addItem(.acornBottom)
            cheerToast(t("Click! Your Toy Magnet pulled out the Key Blade (Bottom)!", "咔哒！马蹄小磁铁把「钥匙齿（下半）」吸出来啦！"), happy: true)
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Too far under the bed! Select the Toy Magnet from your Backpack first.", "滚进床底太深啦！先选中小书包里的「马蹄小磁铁」吧。"), happy: false)
        }
    }

    func pickPatternAnswer(row: Int, choice: Int) {
        guard !state.patternSolved else { return }
        var s = state
        s.patternChoices[row] = choice
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        // Row 0: ★ ● ▲ ★ ● [▲=2], Row 1: 🍎 🍌 🍎 🍌 [🍎=0], Row 2: 2, 4, 6, [8=1]
        if s.patternChoices == [2, 0, 1] {
            s.patternSolved = true
            state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            cheerToast(t("Pattern Genius! The Bookshelf puzzle cubby clicked open!", "找规律小天才！实木书架暗格弹开啦！"), happy: true)
        } else {
            state = s
        }
    }

    func collectRainbowPlug() {
        guard state.patternSolved && !state.plugTaken else { return }
        var s = state; s.plugTaken = true; state = s
        addItem(.rainbowPlug)
    }

    func insertTreeBattery() {
        guard !state.batteryInserted else { return }
        if selectedItem == .toyBattery {
            useUpItem(.toyBattery)
            var s = state; s.batteryInserted = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playPickupSparkle()
            cheerToast(t("AA Battery clicked in!", "5号小电池装好啦！"), happy: true)
            checkRainbowSolved()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Select the AA Battery from your Backpack first!", "请先从小书包选中「5号小电池」！"), happy: false)
        }
    }

    func insertRainbowPlug() {
        guard !state.plugInserted else { return }
        if selectedItem == .rainbowPlug {
            useUpItem(.rainbowPlug)
            var s = state; s.plugInserted = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playPickupSparkle()
            cheerToast(t("Night-Light Plug connected!", "夜灯电源插头插好啦！"), happy: true)
            checkRainbowSolved()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Select the Night-Light Plug from your Backpack first!", "请先从小书包选中「夜灯电源插头」！"), happy: false)
        }
    }

    func cycleLanternColor(at idx: Int) {
        guard !state.rainbowSolved else { return }
        var s = state
        s.lanternColors[idx] = (s.lanternColors[idx] + 1) % 4
        state = s
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playCandyBell(index: s.lanternColors[idx])
        checkRainbowSolved()
    }

    private func checkRainbowSolved() {
        var s = state
        guard !s.rainbowSolved, s.batteryInserted, s.plugInserted, s.lanternColors == [1, 2, 3] else { return }
        s.rainbowSolved = true
        state = s
        KidsHaptics.shared.cheer()
        MarimbaSoundEngine.shared.playMagicCraft()
        cheerToast(t("Rainbow Night-Light glowing! The Bedroom Door latch unlocked!", "彩虹夜灯亮啦！1号墙卧室门智能锁扣已松开！"), happy: true)
    }

    func tryEscapeTreehouse() {
        if !state.rainbowSolved {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Sync the Rainbow Night-Light Box on Wall 4 first!", "先去4号墙点亮彩虹夜灯盒松开卧室门锁扣吧！"), happy: false)
            return
        }
        if selectedItem == .acornKey {
            useUpItem(.acornKey)
            completeCurrentRoom()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Door latch is open! Select your Brass Bedroom Key!", "门锁扣已松开！快选中拼好的「完整卧室钥匙」吧！"), happy: false)
        }
    }

    // MARK: - ROOM 2: THE SUNNY CLASSROOM

    func pickupWhisk() {
        guard !state.whiskTaken else { return }
        var s = state; s.whiskTaken = true; state = s
        addItem(.whisk)
    }

    func stepRegisterDigit(at idx: Int, delta: Int) {
        guard !state.regUnlocked else { return }
        var s = state
        s.regDigits[idx] = (s.regDigits[idx] + delta + 10) % 10
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if s.regDigits == [7, 8, 9] {
            s.regUnlocked = true
            state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            cheerToast(t("A+ Math! The Teacher's Supply Box popped open!", "满分算术！讲台粉色密码盒弹开啦！"), happy: true)
        } else {
            state = s
        }
    }

    func collectRegisterLoot() {
        guard state.regUnlocked && !state.regLootTaken else { return }
        var s = state; s.regLootTaken = true; state = s
        addItem(.ovenMitt)
        addItem(.starLeft)
        cheerToast(t("Got Safety Gloves & Hall Pass (Left)!", "获得「科学隔热手套」和「星章（左半）」！"), happy: true)
    }

    func tapCandyBell(_ index: Int) {
        MarimbaSoundEngine.shared.playCandyBell(index: index)
        guard !state.bellsSolved else { return }
        let target = [0, 2, 3, 1] // Pink, Yellow, Green, Blue
        var s = state
        if index == target[s.bellProgress.count] {
            s.bellProgress.append(index)
            KidsHaptics.shared.pop()
            if s.bellProgress == target {
                s.bellsSolved = true
                state = s
                KidsHaptics.shared.cheer()
                MarimbaSoundEngine.shared.playMagicCraft()
                cheerToast(t("Bravo! The Music Corner glass display lifted!", "演奏真好听！音乐角玻璃罩打开啦！"), happy: true)
            } else {
                state = s
            }
        } else {
            s.bellProgress = []
            state = s
            KidsHaptics.shared.boing()
            cheerToast(t("Oops! Follow the 4 colored music notes on the stand again!", "哎呀，再对照乐谱架上的 4 个颜色顺序敲一次吧！"), happy: false)
        }
    }

    func collectFrostingBag() {
        guard state.bellsSolved && !state.frostingTaken else { return }
        var s = state; s.frostingTaken = true; state = s
        addItem(.frostingBag)
    }

    func openCookieOven() {
        guard !state.ovenOpened else { return }
        if selectedItem == .ovenMitt {
            useUpItem(.ovenMitt)
            var s = state; s.ovenOpened = true; state = s
            addItem(.starRight)
            cheerToast(t("Safe & warm! You got Hall Pass (Right)!", "戴上手套安全取出「星章（右半）」！"), happy: true)
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Careful, warm cabinet! Select your Safety Gloves first!", "恒温箱暖呼呼的！先戴上小书包里的「科学隔热手套」哦！"), happy: false)
        }
    }

    func attachWhisk() {
        guard !state.whiskAttached else { return }
        if selectedItem == .whisk {
            useUpItem(.whisk)
            var s = state; s.whiskAttached = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playPickupSparkle()
            checkMixerSolved()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Select the Wooden Stir Spoon from your Backpack first!", "请先选中「木质搅拌勺」！"), happy: false)
        }
    }

    func attachFrosting() {
        guard !state.frostingAttached else { return }
        if selectedItem == .frostingBag {
            useUpItem(.frostingBag)
            var s = state; s.frostingAttached = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playPickupSparkle()
            checkMixerSolved()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Select the Blue Lab Solution from your Backpack first!", "请先选中「蓝色实验液」！"), happy: false)
        }
    }

    var currentScoopSum: Int {
        let vals = [2, 4, 5, 7]
        return state.scoopSelected.enumerated().reduce(0) { acc, pair in
            acc + (pair.element ? vals[pair.offset] : 0)
        }
    }

    func toggleScoop(_ idx: Int) {
        guard !state.mixerSolved else { return }
        var s = state
        s.scoopSelected[idx].toggle()
        state = s
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        checkMixerSolved()
    }

    private func checkMixerSolved() {
        var s = state
        guard !s.mixerSolved, s.whiskAttached, s.frostingAttached, currentScoopSum == 11 else { return }
        s.mixerSolved = true
        state = s
        KidsHaptics.shared.cheer()
        MarimbaSoundEngine.shared.playMagicCraft()
        cheerToast(t("Exactly 11 mL! The Classroom Hallway Door latch unlocked!", "精确 11 mL！1号墙教室大门的电铃锁扣松开啦！"), happy: true)
    }

    func tryEscapeBakery() {
        if !state.mixerSolved {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Complete the 11 mL Science Beaker experiment on Wall 4 first!", "先去4号墙科学桌完成 11 mL 量杯实验吧！"), happy: false)
            return
        }
        if selectedItem == .starBadge {
            useUpItem(.starBadge)
            completeCurrentRoom()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Door latch is ready! Select your Golden Hall Pass!", "大门锁扣已松开！快选中拼好的「完整金色通行星章」吧！"), happy: false)
        }
    }

    // MARK: - ROOM 3: FAMILY KITCHEN & LIVING ROOM

    func pickupFossilBrush() {
        guard !state.brushTaken else { return }
        var s = state; s.brushTaken = true; state = s
        addItem(.fossilBrush)
    }

    func brushDinoSandbox() {
        guard !state.sandBrushed else { return }
        if selectedItem == .fossilBrush {
            useUpItem(.fossilBrush)
            var s = state; s.sandBrushed = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            addSticker(KidsClueSticker(
                id: "toes", emoji: "🍪",
                title: KText("Cookie Cutter Dots", "案板饼干糖点数"),
                note: KText("Left → Right cookie cutter dots: Triangle = 3, Star = 5, Square = 4!", "从左到右的饼干压印糖点数：三角=3、星星=5、方形=4！")
            ))
            cheerToast(t("Flour brushed away! Count the cookie sugar dots (3 - 5 - 4)!", "面粉扫干净啦！从左到右数数饼干糖点（3 - 5 - 4）！"), happy: true)
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Flour covers the board! Select the Pastry Brush first!", "案板被面粉盖住啦！先选中「厨房小毛刷」吧！"), happy: false)
        }
    }

    func stepLockerDigit(at idx: Int, delta: Int) {
        guard !state.lockerUnlocked else { return }
        var s = state
        s.lockerDigits[idx] = (s.lockerDigits[idx] + delta + 10) % 10
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if s.lockerDigits == [3, 5, 4] {
            s.lockerUnlocked = true
            state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            cheerToast(t("Blue Kitchen Key Safe unlocked!", "蓝色厨房钥匙盒打开啦！"), happy: true)
        } else {
            state = s
        }
    }

    func collectLockerLoot() {
        guard state.lockerUnlocked && !state.lockerLootTaken else { return }
        var s = state; s.lockerLootTaken = true; state = s
        addItem(.rocketRing)
        addItem(.powerChip)
        cheerToast(t("Got Patio Key Ring & RC Car Battery!", "获得「庭院钥匙环」和「遥控车电池组」！"), happy: true)
    }

    func tapPlanetButton(_ planetIdx: Int) {
        guard !state.planetsSolved else { return }
        var s = state
        let expected = s.planetProgress.count // 0: Mercury, 1: Earth, 2: Mars, 3: Saturn
        if planetIdx == expected {
            s.planetProgress.append(planetIdx)
            KidsHaptics.shared.pop()
            MarimbaSoundEngine.shared.playCandyBell(index: planetIdx)
            if s.planetProgress.count == 4 {
                s.planetsSolved = true
                state = s
                KidsHaptics.shared.cheer()
                MarimbaSoundEngine.shared.playMagicCraft()
                cheerToast(t("Space Detective! The Living Room cabinet drawer popped open!", "小小天文学家！客厅行星展示柜的暗屉打开啦！"), happy: true)
            } else {
                state = s
            }
        } else {
            s.planetProgress = []
            state = s
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Try starting with the planet closest to the Sun (check Wall 1 Solar Poster)!", "再试试从离太阳最近的行星开始点（看看1号墙太阳系海报）！"), happy: false)
        }
    }

    func collectStarCrystal() {
        guard state.planetsSolved && !state.crystalTaken else { return }
        var s = state; s.crystalTaken = true; state = s
        addItem(.rocketCrystal)
    }

    func insertPowerChip() {
        guard !state.chipInserted else { return }
        if selectedItem == .powerChip {
            useUpItem(.powerChip)
            var s = state; s.chipInserted = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            cheerToast(t("Vroom! Red RC Toy Car powered on! Drive to the Gold Star!", "嘀嘀！红色遥控小车通电啦！遥控它开到金色星星开关吧！"), happy: true)
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("RC Car needs batteries! Select the RC Car Battery first.", "遥控车没电啦！先选中「遥控车电池组」。"), happy: false)
        }
    }

    static let dinoRocks: Set<Int> = [1 * 4 + 1, 2 * 4 + 1, 1 * 4 + 2] // (1,1), (2,1), (1,2)

    func moveRoboDino(dr: Int, dc: Int) {
        guard state.chipInserted && !state.codingSolved else { return }
        let nr = state.dinoRow + dr
        let nc = state.dinoCol + dc
        guard nr >= 0 && nr < 4 && nc >= 0 && nc < 4 else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            return
        }
        if Self.dinoRocks.contains(nr * 4 + nc) {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Boing! Steer around the ABC wooden toy blocks!", "哎呀撞到 ABC 积木啦！绕开走吧！"), happy: false)
            return
        }
        var s = state
        s.dinoRow = nr
        s.dinoCol = nc
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if nr == 0 && nc == 3 {
            s.codingSolved = true
            state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            cheerToast(t("RC Driving Pro! The Backyard Patio smart lock clicked open!", "遥控车小冠军！法式玻璃后院门智能锁已通电解锁！"), happy: true)
        } else {
            state = s
        }
    }

    func resetRoboDino() {
        guard !state.codingSolved else { return }
        var s = state
        s.dinoRow = 3
        s.dinoCol = 0
        state = s
        KidsHaptics.shared.pop()
    }

    func tryEscapeDinoLab() {
        if !state.codingSolved {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Drive the Red RC Toy Car to the Gold Star switch on Wall 4 first!", "先去4号墙开动红色遥控小车压下金色星星开关吧！"), happy: false)
            return
        }
        if selectedItem == .rocketKey {
            useUpItem(.rocketKey)
            completeCurrentRoom()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Patio lock is ready! Select your crafted Backyard Patio Key!", "后院门锁已就绪！快选中拼好的「完整后院门钥匙」吧！"), happy: false)
        }
    }

    // MARK: - ROOM 4: THE NEIGHBORHOOD LIBRARY

    func pickupMagGlass() {
        guard !state.magTaken else { return }
        var s = state; s.magTaken = true; state = s
        addItem(.magGlass)
    }

    func inspectTinyBook() {
        guard !state.libBookInspected else { return }
        if selectedItem == .magGlass {
            useUpItem(.magGlass)
            var s = state; s.libBookInspected = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            addSticker(KidsClueSticker(
                id: "abcd", emoji: "📚",
                title: KText("A–D Storybooks Order", "绘本 A–D 字母顺序"),
                note: KText("Sort A → B → C → D: Animals (Green) → Boats (Blue) → Clouds (Yellow) → Dinosaurs (Red)!", "按 A→B→C→D 排好：动物(绿) → 小船(蓝) → 云朵(黄) → 恐龙(红)！")
            ))
            cheerToast(t("Magnified! Now you can read the A → B → C → D storybook order!", "放大看清啦！快按 A → B → C → D 去3号墙给绘本归架！"), happy: true)
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Print is way too tiny! Select your Magnifying Glass first.", "字太小看不清啦！先选中小书包里的「黄铜放大镜」哦。"), happy: false)
        }
    }

    func stepLibBoxDigit(at idx: Int, delta: Int) {
        guard !state.libBoxUnlocked else { return }
        var s = state
        s.libBoxDigits[idx] = (s.libBoxDigits[idx] + delta + 10) % 10
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if s.libBoxDigits == [2, 4, 8] {
            s.libBoxUnlocked = true
            state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            cheerToast(t("Right on time! The Purple Book Lockbox popped open!", "读表真准！紫色图书密码箱弹开啦！"), happy: true)
        } else {
            state = s
        }
    }

    func collectLibBoxLoot() {
        guard state.libBoxUnlocked && !state.libBoxLootTaken else { return }
        var s = state; s.libBoxLootTaken = true; state = s
        addItem(.libBookTop)
        addItem(.libStampInk)
        cheerToast(t("Got Bookmark Top & Library Stamp Ink!", "获得「书签钥匙头」和「图书馆印章墨盒」！"), happy: true)
    }

    func tapLibBook(_ bookIdx: Int) {
        guard !state.libBookSolved else { return }
        var s = state
        let expected = s.libBookProgress.count // 0: Animals(A), 1: Boats(B), 2: Clouds(C), 3: Dinosaurs(D)
        if bookIdx == expected {
            s.libBookProgress.append(bookIdx)
            KidsHaptics.shared.pop()
            MarimbaSoundEngine.shared.playCandyBell(index: bookIdx)
            if s.libBookProgress.count == 4 {
                s.libBookSolved = true
                state = s
                KidsHaptics.shared.cheer()
                MarimbaSoundEngine.shared.playMagicCraft()
                cheerToast(t("Super Librarian! The secret bookshelf drawer clicked open!", "小小图书管理员！书柜暗屉弹开啦！"), happy: true)
            } else {
                state = s
            }
        } else {
            s.libBookProgress = []
            state = s
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Oops! Try sorting alphabetically: A (Animals) → B → C → D!", "哎呀，再按 A(动物) → B(小船) → C(云朵) → D(恐龙) 试试！"), happy: false)
        }
    }

    func collectLibTassel() {
        guard state.libBookSolved && !state.libTasselTaken else { return }
        var s = state; s.libTasselTaken = true; state = s
        addItem(.libBookTassel)
    }

    func insertLibInk() {
        guard !state.libInkInserted else { return }
        if selectedItem == .libStampInk {
            useUpItem(.libStampInk)
            var s = state; s.libInkInserted = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playPickupSparkle()
            cheerToast(t("Stamp Ink loaded! Match all 3 word opposites!", "印章墨盒装好啦！选出三组反义词吧！"), happy: true)
            checkLibCheckoutSolved()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Select Library Stamp Ink from your Backpack first!", "请先选中「图书馆印章墨盒」！"), happy: false)
        }
    }

    func pickLibOpposite(row: Int, choice: Int) {
        guard !state.libCheckoutSolved else { return }
        var s = state
        s.libOppositeChoices[row] = choice
        state = s
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        checkLibCheckoutSolved()
    }

    private func checkLibCheckoutSolved() {
        var s = state
        // Row 0: Hot <-> Cold (0), Row 1: Tall <-> Short (1), Row 2: Day <-> Night (2)
        guard !s.libCheckoutSolved, s.libInkInserted, s.libOppositeChoices == [0, 1, 2] else { return }
        s.libCheckoutSolved = true
        state = s
        KidsHaptics.shared.cheer()
        MarimbaSoundEngine.shared.playMagicCraft()
        cheerToast(t("Stamped & Checked Out! Courtyard Door latch unlocked!", "盖章成功！1号墙橡木花园门智能锁已松开！"), happy: true)
    }

    func tryEscapeLibrary() {
        if !state.libCheckoutSolved {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Finish the Return Stamp Machine on Wall 4 first!", "先去4号墙完成反义词还书印章机吧！"), happy: false)
            return
        }
        if selectedItem == .libKey {
            useUpItem(.libKey)
            completeCurrentRoom()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Courtyard latch is ready! Select your Golden Bookmark Key!", "花园门锁扣已开！快选中拼好的「完整金色书签钥匙」吧！"), happy: false)
        }
    }

    // MARK: - ROOM 5: THE SUNNY GREENHOUSE

    func pickupWaterCan() {
        guard !state.waterCanTaken else { return }
        var s = state; s.waterCanTaken = true; state = s
        addItem(.waterCan)
    }

    func waterSeedlings() {
        guard !state.grnSeedlingsWatered else { return }
        if selectedItem == .waterCan {
            useUpItem(.waterCan)
            var s = state; s.grnSeedlingsWatered = true; state = s
            addItem(.sunKeyStem)
            addSticker(KidsClueSticker(
                id: "butterfly", emoji: "🦋",
                title: KText("Butterfly Life Cycle", "蝴蝶成长四阶段"),
                note: KText("Real nature order: 1. Egg → 2. Caterpillar → 3. Chrysalis → 4. Butterfly!", "自然成长顺序：1.卵 → 2.毛毛虫 → 3.蝶蛹 → 4.蝴蝶！")
            ))
            cheerToast(t("Sprouts bloomed! You uncovered the Leaf Key Stem!", "浇水发芽啦！从花盆里长出了「绿叶钥匙杆」！"), happy: true)
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("The soil is dry! Select the Green Watering Can first.", "泥土干巴巴的！先选中「薄荷绿洒水壶」浇浇水吧。"), happy: false)
        }
    }

    func stepGrnBoxDigit(at idx: Int, delta: Int) {
        guard !state.grnBoxUnlocked else { return }
        var s = state
        s.grnBoxDigits[idx] = (s.grnBoxDigits[idx] + delta + 10) % 10
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if s.grnBoxDigits == [4, 6, 3] {
            s.grnBoxUnlocked = true
            state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            cheerToast(t("Botany Star! The Teal Seed Lockbox clicked open!", "植物小能手！青绿色种子密码盒弹开啦！"), happy: true)
        } else {
            state = s
        }
    }

    func collectGrnBoxLoot() {
        guard state.grnBoxUnlocked && !state.grnBoxLootTaken else { return }
        var s = state; s.grnBoxLootTaken = true; state = s
        addItem(.sunKeyRing)
        addItem(.solarCell)
        cheerToast(t("Got Sunflower Ring & Solar Panel Cell!", "获得「向日葵钥匙环」和「太阳能电池片」！"), happy: true)
    }

    func tapButterflyStage(_ stageIdx: Int) {
        guard !state.grnCycleSolved else { return }
        var s = state
        let expected = s.grnCycleProgress.count // 0: Egg, 1: Caterpillar, 2: Chrysalis, 3: Butterfly
        if stageIdx == expected {
            s.grnCycleProgress.append(stageIdx)
            KidsHaptics.shared.pop()
            MarimbaSoundEngine.shared.playCandyBell(index: stageIdx)
            if s.grnCycleProgress.count == 4 {
                s.grnCycleSolved = true
                state = s
                KidsHaptics.shared.cheer()
                MarimbaSoundEngine.shared.playMagicCraft()
                cheerToast(t("Nature Scientist! The Butterfly Board drawer popped open!", "小小自然科学家！蝴蝶科普板抽屉打开啦！"), happy: true)
            } else {
                state = s
            }
        } else {
            s.grnCycleProgress = []
            state = s
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Start at stage 1: Egg → Caterpillar → Chrysalis → Butterfly!", "再试试从第 1 阶段开始：卵 → 毛毛虫 → 蝶蛹 → 蝴蝶！"), happy: false)
        }
    }

    func collectWaterValve() {
        guard state.grnCycleSolved && !state.grnValveTaken else { return }
        var s = state; s.grnValveTaken = true; state = s
        addItem(.waterValve)
    }

    func insertSolarCell() {
        guard !state.grnSolarInserted else { return }
        if selectedItem == .solarCell {
            useUpItem(.solarCell)
            var s = state; s.grnSolarInserted = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playPickupSparkle()
            checkGrnTankSolved()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Select Solar Panel Cell from your Backpack first!", "请先选中「太阳能电池片」！"), happy: false)
        }
    }

    func insertWaterValve() {
        guard !state.grnValveInserted else { return }
        if selectedItem == .waterValve {
            useUpItem(.waterValve)
            var s = state; s.grnValveInserted = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playPickupSparkle()
            checkGrnTankSolved()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Select Brass Water Valve from your Backpack first!", "请先选中「黄铜水管阀门」！"), happy: false)
        }
    }

    var currentGrnBucketSum: Int {
        let vals = [2, 5, 8, 10]
        return state.grnBucketsSelected.enumerated().reduce(0) { acc, pair in
            acc + (pair.element ? vals[pair.offset] : 0)
        }
    }

    func toggleGrnBucket(_ idx: Int) {
        guard !state.grnTankSolved else { return }
        var s = state
        s.grnBucketsSelected[idx].toggle()
        state = s
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        checkGrnTankSolved()
    }

    private func checkGrnTankSolved() {
        var s = state
        guard !s.grnTankSolved, s.grnSolarInserted, s.grnValveInserted, currentGrnBucketSum == 15 else { return }
        s.grnTankSolved = true
        state = s
        KidsHaptics.shared.cheer()
        MarimbaSoundEngine.shared.playMagicCraft()
        cheerToast(t("Exactly 15 L! The Sliding Glass Greenhouse Door unlocked!", "精确 15 L！1号墙玻璃温室大门的太阳能锁已松开！"), happy: true)
    }

    func tryEscapeGreenhouse() {
        if !state.grnTankSolved {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Fill the 15 L Solar Rainwater Tank on Wall 4 first!", "先去4号墙给太阳能蓄水箱精确蓄水 15 L 吧！"), happy: false)
            return
        }
        if selectedItem == .sunKey {
            useUpItem(.sunKey)
            completeCurrentRoom()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Solar door unlocked! Select your Sunflower Garden Key!", "温室门已供电！快选中拼好的「完整向日葵温室钥匙」吧！"), happy: false)
        }
    }

    // MARK: - ROOM 6: FAMILY ART & MUSIC STUDIO

    func pickupCraftScissors() {
        guard !state.scissorsTaken else { return }
        var s = state; s.scissorsTaken = true; state = s
        addItem(.craftScissors)
    }

    func snipArtRibbon() {
        guard !state.artRibbonSnipped else { return }
        if selectedItem == .craftScissors {
            useUpItem(.craftScissors)
            var s = state; s.artRibbonSnipped = true; state = s
            addItem(.artKeyShaft)
            cheerToast(t("Snip! Inside the art tube is the Brass Key Shaft!", "咔嚓！剪开丝带，画筒里滚出了「黄铜钥匙杆」！"), happy: true)
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Tied tight with red ribbon! Select your Craft Scissors first.", "红丝带系得好紧！先选中「儿童手工剪刀」剪开吧。"), happy: false)
        }
    }

    func stepArtBoxDigit(at idx: Int, delta: Int) {
        guard !state.artBoxUnlocked else { return }
        var s = state
        s.artBoxDigits[idx] = (s.artBoxDigits[idx] + delta + 10) % 10
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if s.artBoxDigits == [3, 5, 6] {
            s.artBoxUnlocked = true
            state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            cheerToast(t("Geometry Whiz! The Sky-Blue Paint Lockbox popped open!", "几何小天才！天蓝色颜料密码箱弹开啦！"), happy: true)
        } else {
            state = s
        }
    }

    func collectArtBoxLoot() {
        guard state.artBoxUnlocked && !state.artBoxLootTaken else { return }
        var s = state; s.artBoxLootTaken = true; state = s
        addItem(.artKeyHead)
        addItem(.goldMosaic)
        cheerToast(t("Got Palette Key Head & Gold Mosaic Tile!", "获得「调色盘钥匙头」和「金色马赛克砖」！"), happy: true)
    }

    func tapArtPiano(_ keyIdx: Int) {
        MarimbaSoundEngine.shared.playCandyBell(index: keyIdx)
        guard !state.artPianoSolved else { return }
        let target = [0, 2, 3, 4] // C(Do) -> E(Mi) -> G(Sol) -> C5(High Do)
        var s = state
        if keyIdx == target[s.artPianoProgress.count] {
            s.artPianoProgress.append(keyIdx)
            KidsHaptics.shared.pop()
            if s.artPianoProgress == target {
                s.artPianoSolved = true
                state = s
                KidsHaptics.shared.cheer()
                MarimbaSoundEngine.shared.playMagicCraft()
                cheerToast(t("Bravo Pianist! The wooden piano bench popped open!", "小小钢琴家！琴凳暗格弹开啦！"), happy: true)
            } else {
                state = s
            }
        } else {
            s.artPianoProgress = []
            state = s
            KidsHaptics.shared.boing()
            cheerToast(t("Follow the rising arpeggio: Do (C) → Mi (E) → Sol (G) → High Do (C5)!", "再按乐谱顺序弹一次：Do(C) → Mi(E) → Sol(G) → 高音Do(C5)！"), happy: false)
        }
    }

    func collectStudioPlug() {
        guard state.artPianoSolved && !state.artPlugTaken else { return }
        var s = state; s.artPlugTaken = true; state = s
        addItem(.studioPlug)
    }

    func insertGoldMosaic() {
        guard !state.artTileInserted else { return }
        if selectedItem == .goldMosaic {
            useUpItem(.goldMosaic)
            var s = state; s.artTileInserted = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playPickupSparkle()
            checkArtMosaicSolved()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Select Gold Mosaic Tile from your Backpack first!", "请先选中「金色马赛克砖」！"), happy: false)
        }
    }

    func insertStudioPlug() {
        guard !state.artPlugInserted else { return }
        if selectedItem == .studioPlug {
            useUpItem(.studioPlug)
            var s = state; s.artPlugInserted = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playPickupSparkle()
            checkArtMosaicSolved()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Select Studio Light Plug from your Backpack first!", "请先选中「画室灯箱插头」！"), happy: false)
        }
    }

    func cycleArtMirrorTile(at idx: Int) {
        guard !state.artMosaicSolved else { return }
        var s = state
        s.artMirrorTiles[idx] = (s.artMirrorTiles[idx] + 1) % 4
        state = s
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playCandyBell(index: s.artMirrorTiles[idx])
        checkArtMosaicSolved()
    }

    private func checkArtMosaicSolved() {
        var s = state
        guard !s.artMosaicSolved, s.artTileInserted, s.artPlugInserted, s.artMirrorTiles == [1, 2, 3] else { return }
        s.artMosaicSolved = true
        state = s
        KidsHaptics.shared.cheer()
        MarimbaSoundEngine.shared.playMagicCraft()
        cheerToast(t("Perfect Mirror Symmetry! The Studio Balcony Door unlocked!", "完美镜面对称！1号墙薄荷绿画室门已亮灯解锁！"), happy: true)
    }

    func tryEscapeArtStudio() {
        if !state.artMosaicSolved {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Complete the Mirror Symmetry Mosaic on Wall 4 first!", "先去4号墙补全彩绘镜面对称墙吧！"), happy: false)
            return
        }
        if selectedItem == .artKey {
            useUpItem(.artKey)
            completeCurrentRoom()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Balcony door is ready! Select your Master Artist Key!", "阳台门锁扣已开！快选中拼好的「完整艺术画室钥匙」吧！"), happy: false)
        }
    }

    // MARK: - ROOM 7: THE CORNER BAKERY

    func pickupPastryBrush() {
        guard !state.pastryBrushTaken else { return }
        var s = state; s.pastryBrushTaken = true; state = s
        addItem(.pastryBrush)
    }

    func brushBakeryBoard() {
        guard !state.bakBoardBrushed else { return }
        if selectedItem == .pastryBrush {
            useUpItem(.pastryBrush)
            var s = state; s.bakBoardBrushed = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            addSticker(KidsClueSticker(
                id: "bakerNote", emoji: "🍰",
                title: KText("Baker's Secret Note", "面包师的秘密笔记"),
                note: KText("Fill the Cake Stand from 2/8 up to 8/8 (1 Whole Cake), and ring up 45¢ on the Cash Register!", "把蛋糕盘从 2/8 补满到 8/8（1整个蛋糕），并在收银机凑出 45¢！")
            ))
            cheerToast(t("Flour dusted off! Read the 8/8 cake & 45¢ register clues!", "面粉刷干净啦！露出 8/8 蛋糕与 45¢ 收银线索！"), happy: true)
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("White flour hides the note! Select your Blue Pastry Brush first.", "白面粉盖住了字迹！先选中「蓝色硅胶烘焙刷」吧。"), happy: false)
        }
    }

    func stepBakBoxDigit(at idx: Int, delta: Int) {
        guard !state.bakBoxUnlocked else { return }
        var s = state
        s.bakBoxDigits[idx] = (s.bakBoxDigits[idx] + delta + 10) % 10
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if s.bakBoxDigits == [5, 3, 6] {
            s.bakBoxUnlocked = true
            state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            cheerToast(t("Sweet counting! The Pink Recipe Lockbox popped open!", "数得真准！粉色金属配方密码盒弹开啦！"), happy: true)
        } else {
            state = s
        }
    }

    func collectBakBoxLoot() {
        guard state.bakBoxUnlocked && !state.bakBoxLootTaken else { return }
        var s = state; s.bakBoxLootTaken = true; state = s
        addItem(.pretzelRing)
        addItem(.receiptRoll)
        cheerToast(t("Got Golden Pretzel Bow & Pink Receipt Roll!", "获得「金色椒盐钥匙头」和「粉色收银纸卷」！"), happy: true)
    }

    var currentBakEighths: Int {
        let vals = [1, 2, 3, 5]
        return 2 + state.bakSlicesSelected.enumerated().reduce(0) { acc, pair in
            acc + (pair.element ? vals[pair.offset] : 0)
        }
    }

    func toggleBakSlice(_ idx: Int) {
        guard !state.bakCakeSolved else { return }
        var s = state
        s.bakSlicesSelected[idx].toggle()
        state = s
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if currentBakEighths == 8 {
            var s2 = state
            s2.bakCakeSolved = true
            state = s2
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            cheerToast(t("8/8 = 1 Whole Cake! The cake stand drawer popped open!", "8/8 = 1 个完整大蛋糕！蛋糕架暗屉弹开啦！"), happy: true)
        }
    }

    func collectBakStem() {
        guard state.bakCakeSolved && !state.bakStemTaken else { return }
        var s = state; s.bakStemTaken = true; state = s
        addItem(.brassStem)
    }

    func insertReceiptRoll() {
        guard !state.bakReceiptInserted else { return }
        if selectedItem == .receiptRoll {
            useUpItem(.receiptRoll)
            var s = state; s.bakReceiptInserted = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playPickupSparkle()
            cheerToast(t("Receipt Roll loaded! Now count out 45¢ in coins!", "收银纸卷装好啦！现在凑出正好 45¢ 零钱吧！"), happy: true)
            checkBakRegisterSolved()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Select Pink Receipt Roll from your Backpack first!", "请先选中「粉色收银纸卷」！"), happy: false)
        }
    }

    func addBakCoin(_ cents: Int) {
        guard !state.bakRegisterSolved else { return }
        var s = state
        if s.bakCoinCents + cents > 45 {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Over 45¢! Tap Clear Coins and try a smaller coin.", "超过 45¢ 啦！点「清零」重新凑出正好 45¢ 吧！"), happy: false)
            return
        }
        s.bakCoinCents += cents
        state = s
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playCandyBell(index: cents == 25 ? 3 : (cents == 10 ? 2 : 1))
        checkBakRegisterSolved()
    }

    func clearBakCoins() {
        guard !state.bakRegisterSolved else { return }
        var s = state; s.bakCoinCents = 0; state = s
        KidsHaptics.shared.pop()
    }

    private func checkBakRegisterSolved() {
        var s = state
        guard !s.bakRegisterSolved, s.bakReceiptInserted, s.bakCoinCents == 45 else { return }
        s.bakRegisterSolved = true
        state = s
        KidsHaptics.shared.cheer()
        MarimbaSoundEngine.shared.playMagicCraft()
        cheerToast(t("Cha-ching! 45¢ paid — the Mint Bakery Door bolt unlocked!", "叮当！正好 45¢ 收银完成，1号墙薄荷绿店门门栓已松开！"), happy: true)
    }

    func tryEscapeCornerBakery() {
        if !state.bakRegisterSolved {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Ring up 45¢ at the Cash Register on Wall 4 first!", "先去4号墙复古收银机装入纸卷并凑出 45¢ 吧！"), happy: false)
            return
        }
        if selectedItem == .bakeryKey {
            useUpItem(.bakeryKey)
            completeCurrentRoom()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Door bolt is open! Select your Golden Pretzel Key!", "门栓已松开！快选中拼好的「完整面包店金钥匙」吧！"), happy: false)
        }
    }

    // MARK: - ROOM 8: CHILDREN'S SCIENCE MUSEUM

    func pickupUvFlashlight() {
        guard !state.uvFlashlightTaken else { return }
        var s = state; s.uvFlashlightTaken = true; state = s
        addItem(.uvFlashlight)
    }

    func revealMuseumNotebook() {
        guard !state.musNotebookRevealed else { return }
        if selectedItem == .uvFlashlight {
            useUpItem(.uvFlashlight)
            var s = state; s.musNotebookRevealed = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            addSticker(KidsClueSticker(
                id: "circuitCode", emoji: "⚡",
                title: KText("UV Circuit Blueprint", "紫外线电路图纸"),
                note: KText("Wall 4 Circuit Switches: 🔴 Red = ON · 🟡 Yellow = OFF · 🔵 Blue = ON! (Only iron & steel stick to magnets!)", "4号墙电路开关：🔴红=开 · 🟡黄=关 · 🔵蓝=开！（磁铁只吸铁和钢哦！）")
            ))
            cheerToast(t("UV glow revealed the Circuit Switch Code (Red ON · Yellow OFF · Blue ON)!", "紫外线照出隐藏笔记：🔴红开 · 🟡黄关 · 🔵蓝开！"), happy: true)
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Invisible ink! Select your Purple UV Flashlight first.", "笔记上是隐形墨水！先选中「紫色紫外线手电」照一照吧。"), happy: false)
        }
    }

    func stepMusBoxDigit(at idx: Int, delta: Int) {
        guard !state.musBoxUnlocked else { return }
        var s = state
        s.musBoxDigits[idx] = (s.musBoxDigits[idx] + delta + 10) % 10
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if s.musBoxDigits == [4, 5, 2] {
            s.musBoxUnlocked = true
            state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            cheerToast(t("Junior Paleontologist! The Navy Specimen Lockbox opened!", "小小古生物学家！蓝金标本密码箱弹开啦！"), happy: true)
        } else {
            state = s
        }
    }

    func collectMusBoxLoot() {
        guard state.musBoxUnlocked && !state.musBoxLootTaken else { return }
        var s = state; s.musBoxLootTaken = true; state = s
        addItem(.dinoBow)
        addItem(.circuitBattery)
        cheerToast(t("Got Brass Dino Key Head & 9V Museum Battery!", "获得「黄铜恐龙钥匙头」和「9V 科学电池」！"), happy: true)
    }

    func tapMagnetObject(_ idx: Int) {
        guard !state.musMagnetSolved else { return }
        let magnetic = [true, false, true, false, true] // Paperclip, Wood, Steel Bolt, Eraser, Iron Key
        if !magnetic[idx] {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Wood and rubber don't stick to magnets! Pick iron & steel items.", "木头和橡皮擦不会被磁铁吸住哦！找找铁和钢制品吧！"), happy: false)
            return
        }
        var s = state
        guard !s.musMagnetPicked[idx] else { return }
        s.musMagnetPicked[idx] = true
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playCandyBell(index: idx % 4)
        if s.musMagnetPicked[0] && s.musMagnetPicked[2] && s.musMagnetPicked[4] {
            s.musMagnetSolved = true
            state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            cheerToast(t("Magnet Pro! All 3 metal items attracted — Exhibit Drawer popped open!", "磁铁实验满分！3 件铁钢物品全吸住了，展品抽屉弹开啦！"), happy: true)
        } else {
            state = s
        }
    }

    func collectFossilShaft() {
        guard state.musMagnetSolved && !state.musShaftTaken else { return }
        var s = state; s.musShaftTaken = true; state = s
        addItem(.fossilShaft)
    }

    func insertCircuitBattery() {
        guard !state.musBatteryInserted else { return }
        if selectedItem == .circuitBattery {
            useUpItem(.circuitBattery)
            var s = state; s.musBatteryInserted = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playPickupSparkle()
            checkMusCircuitSolved()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Select 9V Museum Battery from your Backpack first!", "请先选中「9V 科学电池」！"), happy: false)
        }
    }

    func toggleMusSwitch(_ idx: Int) {
        guard !state.musCircuitSolved else { return }
        var s = state
        s.musSwitches[idx].toggle()
        state = s
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        checkMusCircuitSolved()
    }

    private func checkMusCircuitSolved() {
        var s = state
        guard !s.musCircuitSolved, s.musBatteryInserted, s.musSwitches == [true, false, true] else { return }
        s.musCircuitSolved = true
        state = s
        KidsHaptics.shared.cheer()
        MarimbaSoundEngine.shared.playMagicCraft()
        cheerToast(t("⚡ Circuit Powered! All 7 gallery bulbs glow & the Museum Exit unlocked!", "⚡ 电路接通啦！7 盏灯泡全亮，1号墙展厅大门锁扣已松开！"), happy: true)
    }

    func tryEscapeScienceMuseum() {
        if !state.musCircuitSolved {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Power up the Electric Circuit Wall on Wall 4 first!", "先去4号墙装入电池并按图纸拨好电路开关吧！"), happy: false)
            return
        }
        if selectedItem == .museumKey {
            useUpItem(.museumKey)
            completeCurrentRoom()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Exit latch is powered! Select your Golden Dino Key!", "大门已通电解锁！快选中拼好的「完整恐龙博物馆钥匙」吧！"), happy: false)
        }
    }

    // MARK: - ROOM 9: THE COZY PET SHOP

    func pickupPetBrush() {
        guard !state.petBrushTaken else { return }
        var s = state; s.petBrushTaken = true; state = s
        addItem(.petBrush)
    }

    func brushPawMat() {
        guard !state.petMatBrushed else { return }
        if selectedItem == .petBrush {
            useUpItem(.petBrush)
            var s = state; s.petMatBrushed = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            addSticker(KidsClueSticker(
                id: "scaleClue", emoji: "⚖️",
                title: KText("Pet Treat Weight Tag", "宠物零食重量签"),
                note: KText("The Golden Pet Treats Bag weighs exactly 12 g! Balance the brass scale on Wall 4 with weights totaling 12 g.", "宠物零食袋正好重 12 g！去4号墙用砝码在黄铜天平凑出 12 g 配平吧！")
            ))
            cheerToast(t("Clean & fluffy! You found the 12 g Treat Weight Clue!", "刷干净啦！草垫下面写着「宠物零食袋正好重 12 g」！"), happy: true)
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Covered in sand & fur! Select your Soft Pet Brush first.", "草垫沾满了沙子和浮毛！先选中「柔软宠物梳」刷一刷吧。"), happy: false)
        }
    }

    func stepPetBoxDigit(at idx: Int, delta: Int) {
        guard !state.petBoxUnlocked else { return }
        var s = state
        s.petBoxDigits[idx] = (s.petBoxDigits[idx] + delta + 10) % 10
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if s.petBoxDigits == [6, 2, 5] {
            s.petBoxUnlocked = true
            state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            cheerToast(t("Pawsome counting! The Coral Paw Lockbox clicked open!", "数得真棒！珊瑚橘爪印密码箱弹开啦！"), happy: true)
        } else {
            state = s
        }
    }

    func collectPetBoxLoot() {
        guard state.petBoxUnlocked && !state.petBoxLootTaken else { return }
        var s = state; s.petBoxLootTaken = true; state = s
        addItem(.pawBow)
        addItem(.scalePin)
        cheerToast(t("Got Golden Paw Head & Brass Scale Pointer!", "获得「金色爪印钥匙头」和「黄铜天平指针」！"), happy: true)
    }

    func pickPetDiet(row: Int, choice: Int) {
        guard !state.petSnackSolved else { return }
        var s = state
        s.petDietChoices[row] = choice
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if s.petDietChoices == [0, 1, 2, 3] {
            s.petSnackSolved = true
            state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            cheerToast(t("Junior Vet Star! Every pet got their healthy snack — drawer opened!", "小小萌宠营养师！四只小动物吃得超开心，暗屉弹开啦！"), happy: true)
        } else {
            state = s
        }
    }

    func collectCollarShaft() {
        guard state.petSnackSolved && !state.petShaftTaken else { return }
        var s = state; s.petShaftTaken = true; state = s
        addItem(.collarShaft)
    }

    func insertScalePin() {
        guard !state.petPinInserted else { return }
        if selectedItem == .scalePin {
            useUpItem(.scalePin)
            var s = state; s.petPinInserted = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playPickupSparkle()
            checkPetScaleSolved()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Select Brass Scale Pointer from your Backpack first!", "请先选中「黄铜天平指针」！"), happy: false)
        }
    }

    var currentPetGrams: Int {
        let vals = [2, 3, 5, 7]
        return state.petWeightsSelected.enumerated().reduce(0) { acc, pair in
            acc + (pair.element ? vals[pair.offset] : 0)
        }
    }

    func togglePetWeight(_ idx: Int) {
        guard !state.petScaleSolved else { return }
        var s = state
        s.petWeightsSelected[idx].toggle()
        state = s
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        checkPetScaleSolved()
    }

    private func checkPetScaleSolved() {
        var s = state
        guard !s.petScaleSolved, s.petPinInserted, currentPetGrams == 12 else { return }
        s.petScaleSolved = true
        state = s
        KidsHaptics.shared.cheer()
        MarimbaSoundEngine.shared.playMagicCraft()
        cheerToast(t("⚖️ Perfect 12 g Balance! The Yellow Park Dutch Door unlocked!", "⚖️ 完美配平 12 g！1号墙黄色公园花园门已松开！"), happy: true)
    }

    func tryEscapePetShop() {
        if !state.petScaleSolved {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Balance the 12 g Brass Scale on Wall 4 first!", "先去4号墙插入指针并配平 12 g 黄铜天平吧！"), happy: false)
            return
        }
        if selectedItem == .petKey {
            useUpItem(.petKey)
            completeCurrentRoom()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Park gate latch is open! Select your Golden Paw-Tag Key!", "公园大门已松开！快选中拼好的「完整金色爪印钥匙」吧！"), happy: false)
        }
    }

    // MARK: - Complete Room

    private func completeCurrentRoom() {
        var s = state
        s.escaped = true
        state = s
        activeModal = nil

        let stars = s.hintsUsed == 0 ? 3 : (s.hintsUsed <= 2 ? 2 : 1)
        var rec = records[activeRoom] ?? KidsRoomRecord()
        rec.completed = true
        rec.bestStars = max(rec.bestStars, stars)
        rec.bestSeconds = rec.bestSeconds.map { min($0, s.elapsedSeconds) } ?? s.elapsedSeconds
        records[activeRoom] = rec
        saveAll()

        KidsHaptics.shared.cheer()
        MarimbaSoundEngine.shared.playVictoryFanfare()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
            showVictory = true
        }
    }

    func recordHintUsed() {
        var s = state
        s.hintsUsed += 1
        state = s
    }

    // MARK: - Pip the Plush Squirrel's Friendly 3-Step Hints

    func pipHint() -> KidsHintStep {
        let s = state
        switch activeRoom {
        case .treehouse:
            if !s.magnetTaken {
                return KidsHintStep(
                    pipSay: KText("Check your Study Desk on Wall 2!", "去2号墙的阳光书桌上看看吧！"),
                    clue: KText("There's a bright red Toy Magnet sitting on your desk waiting for you.", "书桌上放着一块亮晶晶的「马蹄小磁铁」哦！"),
                    answer: KText("Go to Wall 2 and tap the Toy Magnet to put it in your Backpack.", "切到2号墙，点击「马蹄小磁铁」收进小书包。")
                )
            }
            if !s.knotHoleFished {
                return KidsHintStep(
                    pipSay: KText("Peek under your wooden bed on Wall 3!", "去3号墙的小木床床底看一眼吧！"),
                    clue: KText("Use your Toy Magnet to pull out the shiny metal half of your key hiding under the bed.", "用「马蹄小磁铁」把滚进床底的金属钥匙半截吸出来！"),
                    answer: KText("Wall 3 → Under the Bed → select Toy Magnet → pull out the Key Blade (Bottom).", "3号墙→床底亮光→选中马蹄小磁铁→点击吸出「钥匙齿（下半）」。")
                )
            }
            if !s.chestUnlocked || !s.chestLootTaken {
                return KidsHintStep(
                    pipSay: KText("Look out your bedroom window on Wall 1 and count the birds!", "去1号墙的阳光窗户数一数树梢鸟屋的小鸟吧！"),
                    clue: KText("Count Red, Blue, and Yellow birds, then put those 3 numbers on your Wall 2 Wooden Toy Chest.", "数出红、蓝、黄鸟屋的小鸟数量，填进2号墙木质玩具箱密码！"),
                    answer: KText("Wall 2 → Wooden Toy Chest → enter 3 - 5 - 2 → take Key Handle & AA Battery!", "2号墙→玩具宝箱→输入 3 - 5 - 2 → 拿取「钥匙柄（上半）」和「5号小电池」！")
                )
            }
            if !s.backpack.contains(.acornKey) {
                return KidsHintStep(
                    pipSay: KText("You found both halves of your Brass Bedroom Key!", "你集齐了卧室钥匙的两半啦！"),
                    clue: KText("Tap Combine in your Backpack to snap Key Handle and Key Blade together.", "点击小书包里的「拼合」，把钥匙柄和钥匙齿拼在一起！"),
                    answer: KText("Tap Combine → Key Handle → Key Blade → Brass Bedroom Key!", "点击「拼合」→ 钥匙柄 → 钥匙齿 → 得到「完整卧室钥匙」！")
                )
            }
            if !s.patternSolved || !s.plugTaken {
                return KidsHintStep(
                    pipSay: KText("Check your oak Bookshelf Puzzle Cubby on Wall 3!", "去3号墙玩一玩实木书架上的找规律暗格吧！"),
                    clue: KText("Pick the missing shape, fruit, and skip-counting number to finish all 3 rows.", "补全三排图形、水果和双数规律就能打开暗格哦！"),
                    answer: KText("Wall 3 → Bookshelf Puzzle → pick 🔺, 🍎, and 8 → take Night-Light Plug!", "3号墙→书架找规律→选 🔺、🍎、8 → 拿取「夜灯电源插头」！")
                )
            }
            if !s.rainbowSolved {
                return KidsHintStep(
                    pipSay: KText("Time for color mixing on Wall 4's Rainbow Night-Light Box!", "去4号墙衣柜旁的彩虹夜灯盒施展混色魔法吧！"),
                    clue: KText("Insert AA Battery + Night-Light Plug, then match Red+Yellow, Blue+Yellow, Red+Blue (check Wall 2's Color Poster!).", "装入5号电池和夜灯插头，再按2号墙混色海报把三盏灯调成 红+黄、蓝+黄、红+蓝 的混合色！"),
                    answer: KText("Insert Battery & Plug, then set bulbs to Orange, Green, Purple!", "装好电池与插头，把三盏灯调为：橙色、绿色、紫色！")
                )
            }
            return KidsHintStep(
                pipSay: KText("Your Blue Bedroom Door on Wall 1 is ready to unlock!", "1号墙的天蓝色卧室门准备好打开啦！"),
                clue: KText("Select your Brass Bedroom Key and unlock the bedroom door!", "选中「完整卧室钥匙」去打开卧室门吃早餐吧！"),
                answer: KText("Wall 1 → Bedroom Door → select Brass Bedroom Key → Unlock!", "1号墙→卧室门→选中「完整卧室钥匙」→ 点击开门！")
            )

        case .bakery:
            if !s.whiskTaken {
                return KidsHintStep(
                    pipSay: KText("Grab the Wooden Stir Spoon from the classroom cubbies on Wall 2!", "先去2号墙教室收纳格把「木质搅拌勺」拿上吧！"),
                    clue: KText("Look in the open wooden cubby shelf on the right side of Wall 2.", "就在2号墙右边的教室收纳格里！"),
                    answer: KText("Wall 2 → tap Wooden Stir Spoon.", "2号墙→点击拾取「木质搅拌勺」。")
                )
            }
            if !s.regUnlocked || !s.regLootTaken {
                return KidsHintStep(
                    pipSay: KText("Check the Green Chalkboard math riddle on Wall 1!", "去1号墙看看绿黑板上的趣味加法题吧！"),
                    clue: KText("Add Apple(4)+Pencil(3), Book(5)+Pencil(3), Apple(4)+Book(5) for the coral Supply Box on the Teacher's Desk.", "算一算 4+3、5+3、4+5，输入2号墙讲台上的粉色密码盒！"),
                    answer: KText("Wall 2 → Supply Lockbox → enter 7 - 8 - 9 → take Safety Gloves & Hall Pass (Left).", "2号墙→粉色密码盒→输入 7 - 8 - 9 → 拿取「科学隔热手套」和「星章（左半）」。")
                )
            }
            if !s.ovenOpened {
                return KidsHintStep(
                    pipSay: KText("Check the Warm Science Cabinet on Wall 4!", "4号墙暖呼呼的科学恒温箱里藏着宝物哦！"),
                    clue: KText("Select your Safety Gloves first so you can open the warm cabinet safely!", "先戴上「科学隔热手套」保护小手，再去开恒温箱！"),
                    answer: KText("Wall 4 → Warm Science Cabinet → select Safety Gloves → Take Hall Pass (Right).", "4号墙→科学恒温箱→选中隔热手套→拿取「星章（右半）」。")
                )
            }
            if !s.backpack.contains(.starBadge) {
                return KidsHintStep(
                    pipSay: KText("Snap both Hall Pass halves together in your Backpack!", "在小书包里把两半通行星章拼起来吧！"),
                    clue: KText("Tap Combine → Hall Pass (Left) → Hall Pass (Right).", "点「拼合」→ 星章左半 → 星章右半。"),
                    answer: KText("Combine both halves to assemble the Golden Hall Pass!", "拼合两半得到「完整金色通行星章」！")
                )
            }
            if !s.bellsSolved || !s.frostingTaken {
                return KidsHintStep(
                    pipSay: KText("Play the colorful melody on Wall 3's Rainbow Xylophone!", "去3号墙音乐角敲响彩虹木琴吧！"),
                    clue: KText("Tap the wooden bars matching the 4 colored music notes on the stand.", "按乐谱架上 4 个彩色音符的顺序敲响木琴！"),
                    answer: KText("Wall 3 → Rainbow Xylophone → tap Pink, Yellow, Green, Blue → take Blue Lab Solution!", "3号墙→彩虹木琴→依次敲 粉、黄、绿、蓝 → 拿「蓝色实验液」！")
                )
            }
            if !s.mixerSolved {
                return KidsHintStep(
                    pipSay: KText("Measure exactly 11 mL at Wall 4's Science Beaker Station!", "去4号墙科学桌精确量出 11 mL 溶液吧！"),
                    clue: KText("Place Stir Spoon & Blue Lab Solution, then pick droppers adding up to 11 mL (4+7 or 2+4+5!).", "放入木勺和蓝色实验液，再选相加等于 11 mL 的滴管（4+7 或 2+4+5 都行哦！）。"),
                    answer: KText("Wall 4 → Beaker Station → add Spoon & Solution → select +4 mL and +7 mL (= 11 mL)!", "4号墙→科学量杯→放好工具→点选 +4 mL 和 +7 mL（共 11 mL）！")
                )
            }
            return KidsHintStep(
                pipSay: KText("The Classroom Hallway Door on Wall 1 is unlocked and ready!", "1号墙的木质教室大门锁扣已经松开啦！"),
                clue: KText("Select your Golden Hall Pass and open the classroom door for recess!", "选中「完整金色通行星章」打开教室门去操场玩吧！"),
                answer: KText("Wall 1 → Hallway Door → select Golden Hall Pass → Open!", "1号墙→教室大门→选中金色通行星章→点击开门！")
            )

        case .dinoLab:
            if !s.brushTaken {
                return KidsHintStep(
                    pipSay: KText("Pick up the wooden Pastry Brush on the Kitchen Counter (Wall 2)!", "先去2号墙厨房台面上拿起「厨房小毛刷」吧！"),
                    clue: KText("Look right beside the flour-dusted cutting board on Wall 2.", "就在厨房撒满面粉的木案板旁边！"),
                    answer: KText("Wall 2 → tap Pastry Brush.", "2号墙→点击拾取「厨房小毛刷」。")
                )
            }
            if !s.sandBrushed {
                return KidsHintStep(
                    pipSay: KText("Sweep the white flour off the Kitchen Cutting Board on Wall 2!", "用小毛刷轻轻扫开2号墙木案板上的面粉吧！"),
                    clue: KText("Select your Pastry Brush and sweep the flour-covered cutting board.", "选中「厨房小毛刷」点击厨房木案板！"),
                    answer: KText("Wall 2 → Cutting Board → select Pastry Brush → Sweep Flour (reveals 3-5-4 cookie dots).", "2号墙→撒粉案板→选中毛刷扫粉，露出 3-5-4 颗饼干糖点。")
                )
            }
            if !s.lockerUnlocked || !s.lockerLootTaken {
                return KidsHintStep(
                    pipSay: KText("Unlock the Blue Kitchen Key Safe on Wall 2!", "用饼干糖点数字打开2号墙的蓝色厨房钥匙盒！"),
                    clue: KText("Enter the 3 cookie sugar dot counts from Left to Right.", "从左到右输入三块饼干压印里的糖点数。"),
                    answer: KText("Wall 2 → Kitchen Key Safe → enter 3 - 5 - 4 → take Patio Key Ring & RC Car Battery!", "2号墙→蓝色钥匙盒→输入 3 - 5 - 4 → 拿取「庭院钥匙环」和「遥控车电池组」！")
                )
            }
            if !s.planetsSolved || !s.crystalTaken {
                return KidsHintStep(
                    pipSay: KText("Check the Solar System Poster on Wall 1, then visit Wall 3's Living Room Cabinet!", "先看1号墙客厅太阳系海报，再去3号墙立体行星木板！"),
                    clue: KText("Press the 4 sculpted planets from closest to farthest from the Sun.", "按离太阳由近到远的顺序按下这 4 颗行星！"),
                    answer: KText("Wall 3 → 3D Planet Plaque → press Mercury, Earth, Mars, Saturn → take Key Star Charm!", "3号墙→行星木板→依次点 水星、地球、火星、土星 → 拿「钥匙星形挂饰」！")
                )
            }
            if !s.backpack.contains(.rocketKey) {
                return KidsHintStep(
                    pipSay: KText("Assemble the Backyard Patio Key in your Backpack!", "在小书包里拼好「完整后院门钥匙」吧！"),
                    clue: KText("Combine Patio Key Ring + Key Star Charm.", "点击「拼合」→ 庭院钥匙环 → 钥匙星形挂饰。"),
                    answer: KText("Tap Combine → Patio Key Ring → Key Star Charm → Backyard Patio Key!", "拼合得到「完整后院门钥匙」！")
                )
            }
            if !s.codingSolved {
                return KidsHintStep(
                    pipSay: KText("Power up your Red RC Toy Car on Wall 4's Living Room Play Rug!", "去4号墙客厅方格地毯启动红色遥控小车吧！"),
                    clue: KText("Insert the RC Car Battery, then steer around the ABC blocks to press the Gold Star switch!", "装上遥控车电池组，用方向键绕开 ABC 积木压下右上角星星开关！"),
                    answer: KText("Insert RC Car Battery → drive Right, Right, Right, Up, Up, Up (or Up×3, Right×3)!", "装好电池→沿边缘开 右右右上上上（或 上上上右右右）压下开关！")
                )
            }
            return KidsHintStep(
                pipSay: KText("The French Backyard Patio Door on Wall 1 is ready to unlock!", "1号墙的法式玻璃后院门已经解锁供电啦！"),
                clue: KText("Select your Backyard Patio Key and open the patio door to join the family picnic!", "选中「完整后院门钥匙」打开后院玻璃门去野餐吧！"),
                answer: KText("Wall 1 → Backyard Patio Door → select Backyard Patio Key → Unlock!", "1号墙→后院玻璃门→选中完整后院门钥匙→开门通关！")
            )

        case .library:
            if !s.magTaken {
                return KidsHintStep(
                    pipSay: KText("Check the oak Reading Table on Wall 2!", "去2号墙的橡木阅览桌上看看吧！"),
                    clue: KText("A bright brass Magnifying Glass is waiting right in the middle of the table.", "桌子中间放着一把亮晶晶的「黄铜放大镜」！"),
                    answer: KText("Wall 2 → tap Magnifying Glass.", "2号墙→点击拾取「黄铜放大镜」。")
                )
            }
            if !s.libBookInspected {
                return KidsHintStep(
                    pipSay: KText("Inspect the open Tiny-Print Storybook on Wall 2!", "去2号墙看看桌上摊开的微缩小字绘本！"),
                    clue: KText("Select your Magnifying Glass to zoom in on the alphabetical shelf order.", "选中「黄铜放大镜」放大看清绘本字母顺序！"),
                    answer: KText("Wall 2 → Tiny-Print Book → select Magnifying Glass → Zoom In!", "2号墙→微缩小字绘本→选中放大镜→点击放大！")
                )
            }
            if !s.libBoxUnlocked || !s.libBoxLootTaken {
                return KidsHintStep(
                    pipSay: KText("Read the 3 colorful wall clocks on Wall 1!", "看看1号墙上红、蓝、黄三面挂钟分别是几点！"),
                    clue: KText("Red = 2:00, Blue = 4:00, Yellow = 8:00 → enter on Wall 2's Purple Book Lockbox.", "红=2点、蓝=4点、黄=8点 → 填入2号墙紫色密码箱！"),
                    answer: KText("Wall 2 → Purple Lockbox → enter 2 - 4 - 8 → Collect Bookmark Top & Stamp Ink!", "2号墙→紫色密码箱→输入 2 - 4 - 8 → 收下书签钥匙头与印章墨盒！")
                )
            }
            if !s.libBookSolved || !s.libTasselTaken {
                return KidsHintStep(
                    pipSay: KText("Sort the 4 colorful storybooks on Wall 3!", "去3号墙把 4 本彩色绘本按字母顺序归架吧！"),
                    clue: KText("Tap A (Animals) → B (Boats) → C (Clouds) → D (Dinosaurs).", "依次点击 A(动物) → B(小船) → C(云朵) → D(恐龙)！"),
                    answer: KText("Wall 3 → Bookshelf Sorter → A, B, C, D → Collect Golden Tassel!", "3号墙→书柜→点 A、B、C、D → 拿取「金色书签穗」！")
                )
            }
            if !s.backpack.contains(.libKey) {
                return KidsHintStep(
                    pipSay: KText("Snap both parts of your Library Key together!", "在小书包里把书签钥匙的两半拼起来吧！"),
                    clue: KText("Combine Bookmark Top + Golden Tassel.", "点「拼合」→ 书签钥匙头 → 金色书签穗。"),
                    answer: KText("Tap Combine → Bookmark Top → Golden Tassel → Golden Bookmark Key!", "拼合得到「完整金色书签钥匙」！")
                )
            }
            if !s.libCheckoutSolved {
                return KidsHintStep(
                    pipSay: KText("Stamp your books at Wall 4's Return Stamp Machine!", "去4号墙的反义词还书印章机盖章吧！"),
                    clue: KText("Load Library Stamp Ink, then pick the opposite of Hot, Tall, and Day.", "装入印章墨盒，再选出 热、高、白天 的反义词！"),
                    answer: KText("Load Stamp Ink → pick Cold, Short, Night!", "装入墨盒→选 冷、矮、黑夜！")
                )
            }
            return KidsHintStep(
                pipSay: KText("The Arched Oak Courtyard Door on Wall 1 is ready!", "1号墙的拱形橡木花园门准备好打开啦！"),
                clue: KText("Select your Golden Bookmark Key and head out to garden storytime!", "选中「完整金色书签钥匙」出门听故事会吧！"),
                answer: KText("Wall 1 → Courtyard Door → select Golden Bookmark Key → Unlock!", "1号墙→花园门→选中完整金色书签钥匙→点击开门！")
            )

        case .greenhouse:
            if !s.waterCanTaken {
                return KidsHintStep(
                    pipSay: KText("Grab the mint-green Watering Can on Wall 2's potting bench!", "先去2号墙花艺台拿起「薄荷绿洒水壶」吧！"),
                    clue: KText("It is sitting right in the middle of the wooden potting bench.", "就在木质花艺台正中间！"),
                    answer: KText("Wall 2 → tap Watering Can.", "2号墙→点击拾取「薄荷绿洒水壶」。")
                )
            }
            if !s.grnSeedlingsWatered {
                return KidsHintStep(
                    pipSay: KText("Water the thirsty dry seedlings on Wall 2!", "用洒水壶给2号墙干巴巴的幼苗浇浇水吧！"),
                    clue: KText("Select Green Watering Can and water the 3 terracotta pots.", "选中「薄荷绿洒水壶」点击干土幼苗托盘！"),
                    answer: KText("Wall 2 → Dry Seedlings → select Watering Can → Water Seedlings to get Leaf Key Stem!", "2号墙→干土幼苗→选洒水壶浇水，获得「绿叶钥匙杆」！")
                )
            }
            if !s.grnBoxUnlocked || !s.grnBoxLootTaken {
                return KidsHintStep(
                    pipSay: KText("Count leaves & petals on the Wall 1 Windowsill Plants!", "数一数1号墙窗台三盆小植物的叶子与花瓣数！"),
                    clue: KText("Clover = 4, Daisy = 6, Sprout = 3 → enter on Wall 2's Teal Seed Lockbox.", "四叶草=4、雏菊=6、嫩芽=3 → 填入2号墙青绿种子密码盒！"),
                    answer: KText("Wall 2 → Teal Seed Lockbox → enter 4 - 6 - 3 → Collect Sunflower Ring & Solar Cell!", "2号墙→种子密码盒→输入 4 - 6 - 3 → 拿向日葵环与太阳能电池片！")
                )
            }
            if !s.backpack.contains(.sunKey) {
                return KidsHintStep(
                    pipSay: KText("Assemble the Sunflower Garden Key in your Backpack!", "在小书包里拼好「完整向日葵温室钥匙」吧！"),
                    clue: KText("Combine Sunflower Ring + Leaf Key Stem.", "点击「拼合」→ 向日葵钥匙环 → 绿叶钥匙杆。"),
                    answer: KText("Tap Combine → Sunflower Ring → Leaf Key Stem → Sunflower Garden Key!", "拼合得到「完整向日葵温室钥匙」！")
                )
            }
            if !s.grnCycleSolved || !s.grnValveTaken {
                return KidsHintStep(
                    pipSay: KText("Visit the Butterfly Life-Cycle Board on Wall 3!", "去3号墙看看蝴蝶成长四阶段科普板吧！"),
                    clue: KText("Tap the 4 real nature stages in order: Egg → Caterpillar → Chrysalis → Butterfly.", "按真实自然顺序点击：卵 → 毛毛虫 → 蝶蛹 → 蝴蝶！"),
                    answer: KText("Wall 3 → Butterfly Board → Egg, Caterpillar, Chrysalis, Butterfly → Take Water Valve!", "3号墙→依次点 卵、毛毛虫、蝶蛹、蝴蝶 → 拿「黄铜水管阀门」！")
                )
            }
            if !s.grnTankSolved {
                return KidsHintStep(
                    pipSay: KText("Fill the 15 L Solar Rainwater Tank on Wall 4!", "去4号墙太阳能蓄水箱精确凑齐 15 L 雨水吧！"),
                    clue: KText("Attach Solar Cell & Water Valve, then pick buckets totaling 15 L (5+10 or 2+5+8!).", "装上太阳能片和阀门，再点选相加等于 15 L 的水桶（5+10 或 2+5+8 都行！）。"),
                    answer: KText("Attach Solar Cell & Valve → select +5 L and +10 L (= 15 L)!", "装好配件→点选 +5 L 和 +10 L（共 15 L）！")
                )
            }
            return KidsHintStep(
                pipSay: KText("The Sliding Glass Greenhouse Door on Wall 1 is unlocked!", "1号墙玻璃温室大门已通电解锁啦！"),
                clue: KText("Select your Sunflower Garden Key and slide it open!", "选中「完整向日葵温室钥匙」拉开玻璃门吧！"),
                answer: KText("Wall 1 → Greenhouse Door → select Sunflower Garden Key → Open!", "1号墙→温室门→选中向日葵温室钥匙→开门通关！")
            )

        case .artStudio:
            if !s.scissorsTaken {
                return KidsHintStep(
                    pipSay: KText("Pick up the yellow Craft Scissors on Wall 2's craft table!", "先去2号墙手工桌拿起黄色「儿童手工剪刀」吧！"),
                    clue: KText("They're resting right in the front center of the craft table.", "就在手工桌正前方木桌面上！"),
                    answer: KText("Wall 2 → tap Craft Scissors.", "2号墙→点击拾取「儿童手工剪刀」。")
                )
            }
            if !s.artRibbonSnipped {
                return KidsHintStep(
                    pipSay: KText("Snip open the red ribbon on Wall 2's Art Poster Tube!", "用手工剪刀剪开2号墙绑着红丝带的画筒吧！"),
                    clue: KText("Select Craft Scissors and snip the bright red bow.", "选中「儿童手工剪刀」剪开红丝带画筒！"),
                    answer: KText("Wall 2 → Ribbon Art Tube → select Craft Scissors → Snip to get Brass Key Shaft!", "2号墙→红丝带画筒→选剪刀剪开，获得「黄铜钥匙杆」！")
                )
            }
            if !s.artBoxUnlocked || !s.artBoxLootTaken {
                return KidsHintStep(
                    pipSay: KText("Count the straight sides of the 3 painted shapes on Wall 1!", "数一数1号墙三幅几何画里每个图形各有几条边！"),
                    clue: KText("Triangle = 3, Pentagon = 5, Hexagon = 6 → enter on Wall 2's Blue Paint Lockbox.", "三角形=3、五边形=5、六边形=6 → 输入2号墙天蓝颜料箱！"),
                    answer: KText("Wall 2 → Blue Paint Lockbox → enter 3 - 5 - 6 → Collect Palette Head & Gold Mosaic Tile!", "2号墙→颜料箱→输入 3 - 5 - 6 → 收下调色盘钥匙头与金色马赛克砖！")
                )
            }
            if !s.backpack.contains(.artKey) {
                return KidsHintStep(
                    pipSay: KText("Assemble the Master Artist Key in your Backpack!", "在小书包里拼好「完整艺术画室钥匙」吧！"),
                    clue: KText("Combine Palette Key Head + Brass Key Shaft.", "点击「拼合」→ 调色盘钥匙头 → 黄铜钥匙杆。"),
                    answer: KText("Tap Combine → Palette Key Head → Brass Key Shaft → Master Artist Key!", "拼合得到「完整艺术画室钥匙」！")
                )
            }
            if !s.artPianoSolved || !s.artPlugTaken {
                return KidsHintStep(
                    pipSay: KText("Play the cheerful rising melody on Wall 3's Mini Piano!", "去3号墙迷你立式钢琴弹响乐谱上的琶音吧！"),
                    clue: KText("Tap Do (C) → Mi (E) → Sol (G) → High Do (C5).", "依次按下 Do(C) → Mi(E) → Sol(G) → 高音Do(C5)！"),
                    answer: KText("Wall 3 → Mini Piano → tap C, E, G, C5 → Take Studio Light Plug!", "3号墙→钢琴→依次弹 C、E、G、C5 → 拿「画室灯箱插头」！")
                )
            }
            if !s.artMosaicSolved {
                return KidsHintStep(
                    pipSay: KText("Complete the Mirror Symmetry Mosaic on Wall 4!", "去4号墙补全彩绘镜面对称马赛克墙吧！"),
                    clue: KText("Place Gold Mosaic Tile & Light Plug, then mirror each Left icon (⭐, 💎, 🌈) on the Right side!", "装上马赛克砖和灯箱插头，再点击右侧方格使其与左侧（⭐、💎、🌈）左右镜面对称！"),
                    answer: KText("Insert Tile & Plug → set Right tiles top-to-bottom to ⭐, 💎, 🌈!", "装好配件→右侧从上到下调为 ⭐、💎、🌈！")
                )
            }
            return KidsHintStep(
                pipSay: KText("The Mint Studio Balcony Door on Wall 1 is ready for the Art Show!", "1号墙薄荷绿画室阳台门已经亮灯解锁啦！"),
                clue: KText("Select your Master Artist Key and swing open the studio door!", "选中「完整艺术画室钥匙」打开画室门参加艺术展吧！"),
                answer: KText("Wall 1 → Studio Balcony Door → select Master Artist Key → Open!", "1号墙→画室门→选中完整艺术画室钥匙→开门通关！")
            )

        case .cornerBakery:
            if !s.pastryBrushTaken {
                return KidsHintStep(
                    pipSay: KText("Grab the Blue Pastry Brush on Wall 2's prep counter!", "先去2号墙烘焙台拿上「蓝色硅胶烘焙刷」吧！"),
                    clue: KText("It is resting right on the flour-dusted cutting board on the left.", "就在左边撒满面粉的木案板上！"),
                    answer: KText("Wall 2 → tap Blue Pastry Brush.", "2号墙→点击拾取「蓝色硅胶烘焙刷」。")
                )
            }
            if !s.bakBoardBrushed {
                return KidsHintStep(
                    pipSay: KText("Dust off the flour-covered Prep Board on Wall 2!", "用烘焙刷扫开2号墙案板上的白面粉吧！"),
                    clue: KText("Select Blue Pastry Brush to reveal the baker's 8/8 & 45¢ note.", "选中「蓝色硅胶烘焙刷」刷开面粉，露出 8/8 与 45¢ 秘密笔记！"),
                    answer: KText("Wall 2 → Flour Prep Board → select Blue Pastry Brush → Dust Off Flour!", "2号墙→撒粉木案板→选中烘焙刷→刷开面粉！")
                )
            }
            if !s.bakBoxUnlocked || !s.bakBoxLootTaken {
                return KidsHintStep(
                    pipSay: KText("Count the treats in Wall 1's Glass Pastry Display Case!", "数一数1号墙玻璃橱窗三层甜品各有几个！"),
                    clue: KText("5 Donuts · 3 Cherry Cupcakes · 6 Croissants → enter on Wall 2's Pink Recipe Lockbox.", "5个粉甜甜圈 · 3个樱桃蛋糕 · 6个可颂 → 填入2号墙粉色配方箱！"),
                    answer: KText("Wall 2 → Pink Recipe Lockbox → enter 5 - 3 - 6 → Collect Pretzel Bow & Receipt Roll!", "2号墙→粉色配方箱→输入 5 - 3 - 6 → 拿取椒盐钥匙头与收银纸卷！")
                )
            }
            if !s.bakCakeSolved || !s.bakStemTaken {
                return KidsHintStep(
                    pipSay: KText("Complete 1 Whole Cake (8/8) on Wall 3's Cake Stand!", "去3号墙把蛋糕分数盘拼满 8/8（1 整个蛋糕）吧！"),
                    clue: KText("The stand already has 2/8 — add slices totaling 6/8 (like +1/8, +2/8, +3/8 or +1/8, +5/8)!", "蛋糕盘已有 2/8，再补上 6/8（比如 1/8+2/8+3/8 或 1/8+5/8）就满 8/8 啦！"),
                    answer: KText("Wall 3 → Cake Stand → pick +1/8 & +5/8 (or +1/8, +2/8, +3/8) → Collect Brass Key Blade!", "3号墙→蛋糕盘→点选 +1/8 与 +5/8 → 拿「黄铜钥匙齿」！")
                )
            }
            if !s.backpack.contains(.bakeryKey) {
                return KidsHintStep(
                    pipSay: KText("Assemble the Golden Pretzel Key in your Backpack!", "在小书包里拼好「完整面包店金钥匙」吧！"),
                    clue: KText("Combine Golden Pretzel Bow + Brass Key Blade.", "点「拼合」→ 金色椒盐钥匙头 → 黄铜钥匙齿。"),
                    answer: KText("Tap Combine → Golden Pretzel Bow → Brass Key Blade → Golden Pretzel Key!", "拼合得到「完整面包店金钥匙」！")
                )
            }
            if !s.bakRegisterSolved {
                return KidsHintStep(
                    pipSay: KText("Ring up 45¢ at the Vintage Cash Register on Wall 4!", "去4号墙薄荷绿复古收银机凑出 45¢ 吧！"),
                    clue: KText("Load Pink Receipt Roll, then tap coins adding up to 45¢ (e.g., 25¢ + 10¢ + 10¢)!", "先装入粉色收银纸卷，再点击硬币凑齐 45¢（例如 25¢ + 10¢ + 10¢）！"),
                    answer: KText("Load Receipt Roll → tap +25¢, +10¢, +10¢ (= 45¢)!", "装入纸卷→点 +25¢、+10¢、+10¢（共 45¢）！")
                )
            }
            return KidsHintStep(
                pipSay: KText("The Mint Bakery Door on Wall 1 is ready to open!", "1号墙薄荷绿面包店大门门栓已经松开啦！"),
                clue: KText("Select your Golden Pretzel Key and open the shop!", "选中「完整面包店金钥匙」开门迎客吧！"),
                answer: KText("Wall 1 → Bakery Door → select Golden Pretzel Key → Open!", "1号墙→面包店门→选中完整面包店金钥匙→开门通关！")
            )

        case .scienceMuseum:
            if !s.uvFlashlightTaken {
                return KidsHintStep(
                    pipSay: KText("Grab the Purple UV Flashlight on Wall 2's Discovery Bench!", "先去2号墙探索工作台拿起「紫色紫外线手电」吧！"),
                    clue: KText("It is right behind the open spiral Field Notebook on the left.", "就在左边摊开的科学观察笔记后面！"),
                    answer: KText("Wall 2 → tap Purple UV Flashlight.", "2号墙→点击拾取「紫色紫外线手电」。")
                )
            }
            if !s.musNotebookRevealed {
                return KidsHintStep(
                    pipSay: KText("Shine your UV Flashlight on the Field Notebook on Wall 2!", "用紫外线手电照一照2号墙的科学观察笔记吧！"),
                    clue: KText("Select Purple UV Flashlight to reveal the invisible Circuit Switch Code.", "选中「紫色紫外线手电」照亮隐形电路开关图纸！"),
                    answer: KText("Wall 2 → Field Notebook → select UV Flashlight → Shine UV Light!", "2号墙→观察笔记→选紫外线手电→照出开关密码！")
                )
            }
            if !s.musBoxUnlocked || !s.musBoxLootTaken {
                return KidsHintStep(
                    pipSay: KText("Count the fossils & gems in Wall 1's Display Case!", "数一数1号墙恐龙化石展柜三层各有几件展品！"),
                    clue: KText("4 Dino Eggs · 5 Purple Geodes · 2 Golden Ambers → enter on Wall 2's Navy Specimen Box.", "4颗恐龙蛋 · 5块紫晶洞 · 2块金琥珀 → 输入2号墙蓝金标本箱！"),
                    answer: KText("Wall 2 → Navy Specimen Box → enter 4 - 5 - 2 → Collect Dino Head & 9V Battery!", "2号墙→标本箱→输入 4 - 5 - 2 → 收下恐龙钥匙头与 9V 电池！")
                )
            }
            if !s.musMagnetSolved || !s.musShaftTaken {
                return KidsHintStep(
                    pipSay: KText("Run the Magnetism Experiment on Wall 3!", "去3号墙做一做磁铁吸物科学实验吧！"),
                    clue: KText("Tap ONLY the 3 iron & steel items (Paperclip, Steel Bolt, Iron Key) — skip wood and rubber!", "只点能被磁铁吸住的 3 件铁钢物品（回形针、钢螺栓、铁钥匙），别点木块和橡皮！"),
                    answer: KText("Wall 3 → Magnetism Lab → tap Paperclip, Steel Bolt, Iron Key → Collect Steel Key Shaft!", "3号墙→依次点 回形针、钢螺栓、铁钥匙 → 拿「精钢钥匙杆」！")
                )
            }
            if !s.backpack.contains(.museumKey) {
                return KidsHintStep(
                    pipSay: KText("Snap your Museum Key halves together in your Backpack!", "在小书包里拼好「完整恐龙博物馆钥匙」吧！"),
                    clue: KText("Combine Brass Dino Key Head + Steel Key Shaft.", "点「拼合」→ 黄铜恐龙钥匙头 → 精钢钥匙杆。"),
                    answer: KText("Tap Combine → Brass Dino Key Head → Steel Key Shaft → Golden Dino Key!", "拼合得到「完整恐龙博物馆钥匙」！")
                )
            }
            if !s.musCircuitSolved {
                return KidsHintStep(
                    pipSay: KText("Power up the Electric Circuit Wall on Wall 4!", "去4号墙点亮三开关电路实验墙吧！"),
                    clue: KText("Insert 9V Museum Battery, then match the UV Blueprint: Red ON · Yellow OFF · Blue ON!", "装上 9V 电池，再按紫外线图纸拨好开关：红开 · 黄关 · 蓝开！"),
                    answer: KText("Insert 9V Battery → flip 🔴 Red ON and 🔵 Blue ON (leave 🟡 Yellow OFF)!", "装入电池→打开🔴红开关和🔵蓝开关（🟡黄保持关）！")
                )
            }
            return KidsHintStep(
                pipSay: KText("The Oak Museum Exit Door on Wall 1 is powered and ready!", "1号墙展厅大门已通电解锁啦！"),
                clue: KText("Select your Golden Dino Key and join the courtyard parade!", "选中「完整恐龙博物馆钥匙」出门看庭院恐龙巡游吧！"),
                answer: KText("Wall 1 → Museum Exit Door → select Golden Dino Key → Open!", "1号墙→展厅大门→选中恐龙博物馆钥匙→开门通关！")
            )

        case .petShop:
            if !s.petBrushTaken {
                return KidsHintStep(
                    pipSay: KText("Pick up the yellow Soft Pet Brush on Wall 2's grooming counter!", "先去2号墙宠物美容台拿起黄色「柔软宠物梳」吧！"),
                    clue: KText("It is right next to the woven Paw Mat on the wooden counter.", "就在木桌上爪印编织草垫旁边！"),
                    answer: KText("Wall 2 → tap Soft Pet Brush.", "2号墙→点击拾取「柔软宠物梳」。")
                )
            }
            if !s.petMatBrushed {
                return KidsHintStep(
                    pipSay: KText("Brush the sand & fur off Wall 2's Sandy Paw Mat!", "用宠物软梳把2号墙爪印草垫刷干净吧！"),
                    clue: KText("Select Soft Pet Brush to uncover the 12 g Pet Treat weight tag.", "选中「柔软宠物梳」刷净草垫，露出 12 g 零食袋重量签！"),
                    answer: KText("Wall 2 → Sandy Paw Mat → select Soft Pet Brush → Brush Clean!", "2号墙→沙尘草垫→选宠物软梳→刷干净！")
                )
            }
            if !s.petBoxUnlocked || !s.petBoxLootTaken {
                return KidsHintStep(
                    pipSay: KText("Count the pet toys on Wall 1's wooden shelf!", "数一数1号墙萌宠玩具架三层各有几个玩具！"),
                    clue: KText("6 Tennis Balls · 2 Red Dog Bones · 5 Blue Fish → enter on Wall 2's Coral Paw Lockbox.", "6颗网球 · 2根红骨头 · 5条蓝鱼 → 填入2号墙珊瑚橘爪印箱！"),
                    answer: KText("Wall 2 → Coral Paw Lockbox → enter 6 - 2 - 5 → Collect Paw Head & Scale Pointer!", "2号墙→爪印箱→输入 6 - 2 - 5 → 拿取爪印钥匙头与天平指针！")
                )
            }
            if !s.petSnackSolved || !s.petShaftTaken {
                return KidsHintStep(
                    pipSay: KText("Feed every pet their healthy snack at Wall 3's Pet Snack Bar!", "去3号墙萌宠健康零食台给 4 只小动物配好食物吧！"),
                    clue: KText("Puppy → Bone, Kitty → Fish, Bunny → Carrot, Parrot → Seeds!", "小狗配骨头、小猫配小鱼、小兔配胡萝卜、鹦鹉配瓜子！"),
                    answer: KText("Wall 3 → Pet Snack Bar → 🦴, 🐟, 🥕, 🌻 → Collect Silver Key Blade!", "3号墙→依次选 🦴、🐟、🥕、🌻 → 拿「银色项圈钥匙齿」！")
                )
            }
            if !s.backpack.contains(.petKey) {
                return KidsHintStep(
                    pipSay: KText("Assemble the Golden Paw-Tag Key in your Backpack!", "在小书包里拼好「完整金色爪印钥匙」吧！"),
                    clue: KText("Combine Golden Paw Head + Silver Key Blade.", "点「拼合」→ 金色爪印钥匙头 → 银色项圈钥匙齿。"),
                    answer: KText("Tap Combine → Golden Paw Head → Silver Key Blade → Golden Paw-Tag Key!", "拼合得到「完整金色爪印钥匙」！")
                )
            }
            if !s.petScaleSolved {
                return KidsHintStep(
                    pipSay: KText("Balance the 12 g Brass Scale on Wall 4!", "去4号墙配平 12 g 黄铜双盘天平吧！"),
                    clue: KText("Insert Brass Scale Pointer, then pick weights adding to 12 g (5+7 or 2+3+7)!", "插上天平指针，再点选相加等于 12 g 的黄铜砝码（5+7 或 2+3+7）！"),
                    answer: KText("Insert Scale Pointer → pick 5 g + 7 g (= 12 g)!", "插上指针→点选 5 g 与 7 g（共 12 g）！")
                )
            }
            return KidsHintStep(
                pipSay: KText("The Sunny Yellow Park Door on Wall 1 is unlocked and waiting!", "1号墙黄色公园荷兰门已经松开锁扣啦！"),
                clue: KText("Select your Golden Paw-Tag Key and head out to the park!", "选中「完整金色爪印钥匙」推开公园门吧！"),
                answer: KText("Wall 1 → Yellow Park Door → select Golden Paw-Tag Key → Open!", "1号墙→公园门→选中金色爪印钥匙→开门通关！")
            )
        }
    }

    // MARK: - Persistence

    private static let sessKey = "TreehouseEscape.sessions.v3"
    private static let recKey  = "TreehouseEscape.records.v1"

    private func saveAll() {
        guard !suppressSave else { return }
        if let d = try? JSONEncoder().encode(sessions) { UserDefaults.standard.set(d, forKey: Self.sessKey) }
        if let d = try? JSONEncoder().encode(records) { UserDefaults.standard.set(d, forKey: Self.recKey) }
    }

    private static func loadSessions() -> [KidsRoomID: KidsRoomState] {
        var res: [KidsRoomID: KidsRoomState] = [:]
        if let d = UserDefaults.standard.data(forKey: sessKey),
           let dec = try? JSONDecoder().decode([KidsRoomID: KidsRoomState].self, from: d) {
            res = dec
        }
        for rm in KidsRoomID.allCases where res[rm] == nil {
            res[rm] = KidsRoomState()
        }
        return res
    }

    private static func loadRecords() -> [KidsRoomID: KidsRoomRecord] {
        if let d = UserDefaults.standard.data(forKey: recKey),
           let dec = try? JSONDecoder().decode([KidsRoomID: KidsRoomRecord].self, from: d) {
            return dec
        }
        return [:]
    }

    #if DEBUG
    func configureDemoScreenshotScene(_ name: String) {
        suppressSave = true
        lang = .en
        switch name {
        case "title": route = .title
        case "map":
            records[.treehouse] = KidsRoomRecord(completed: true, bestStars: 3, bestSeconds: 185)
            route = .map
        case "treehouse":
            activeRoom = .treehouse
            var s = KidsRoomState()
            s.backpack = [.magnetWand, .acornTop, .toyBattery]
            s.magnetTaken = true
            sessions[.treehouse] = s
            route = .playing(.treehouse)
        case "dino_coding":
            activeRoom = .dinoLab
            var s = KidsRoomState()
            s.wall = .left
            s.chipInserted = true
            s.dinoRow = 2
            s.dinoCol = 2
            sessions[.dinoLab] = s
            route = .playing(.dinoLab)
            activeModal = .dinoCodingGrid
        default:
            route = .title
        }
    }
    #endif
}
