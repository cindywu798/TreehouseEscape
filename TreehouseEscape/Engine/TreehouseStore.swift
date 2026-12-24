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
    var codingSolved: Bool = false // powers Rocket Launch Hatch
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
        }
    }

    // MARK: - Persistence

    private static let sessKey = "TreehouseEscape.sessions.v1"
    private static let recKey  = "TreehouseEscape.records.v1"

    private func saveAll() {
        guard !suppressSave else { return }
        if let d = try? JSONEncoder().encode(sessions) { UserDefaults.standard.set(d, forKey: Self.sessKey) }
        if let d = try? JSONEncoder().encode(records) { UserDefaults.standard.set(d, forKey: Self.recKey) }
    }

    private static func loadSessions() -> [KidsRoomID: KidsRoomState] {
        if let d = UserDefaults.standard.data(forKey: sessKey),
           let dec = try? JSONDecoder().decode([KidsRoomID: KidsRoomState].self, from: d) {
            return dec
        }
        var res: [KidsRoomID: KidsRoomState] = [:]
        for rm in KidsRoomID.allCases { res[rm] = KidsRoomState() }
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
