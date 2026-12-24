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
                title: KText("Birdhouse Count", "小鸟数量线索"),
                note: KText("Red house = 3 birds, Blue house = 5 birds, Yellow house = 2 birds.", "红鸟屋 = 3只，蓝鸟屋 = 5只，黄鸟屋 = 2只。")
            ))
        case .treeEasel:
            addSticker(KidsClueSticker(
                id: "colors", emoji: "🎨",
                title: KText("Color Mixing Recipe", "混色小魔法"),
                note: KText("Red + Yellow = Orange · Blue + Yellow = Green · Red + Blue = Purple.", "红+黄 = 橙色 · 蓝+黄 = 绿色 · 红+蓝 = 紫色。")
            ))
        case .bakeMenuBoard:
            addSticker(KidsClueSticker(
                id: "menu", emoji: "🧁",
                title: KText("Bakery Prices", "甜品价目表"),
                note: KText("Cupcake = 4, Donut = 3, Cookie = 5. Register = (4+3), (5+3), (4+5)!", "纸杯蛋糕=4，甜甜圈=3，饼干=5。收银机密码 = (4+3), (5+3), (4+5)！")
            ))
        case .dinoPlanetBanner:
            addSticker(KidsClueSticker(
                id: "planets", emoji: "🪐",
                title: KText("Solar System Order", "太阳系行星顺序"),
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
                    cheerToast(t("Magic Craft! You made \(crafted.name.en)!", "魔法合成成功！得到「\(crafted.name.zh)」！"), happy: true)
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
            cheerToast(t("Tap two matching halves in your Backpack to snap them together!", "点击背包里两半匹配的道具把它们拼成完整宝物吧！"), happy: false)
        }
    }

    // MARK: - ROOM 1: THE SUNNY TREEHOUSE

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
            cheerToast(t("Awesome counting! The Toy Chest popped open!", "数得真准！玩具宝箱弹开啦！"), happy: true)
        } else {
            state = s
        }
    }

    func collectChestLoot() {
        guard state.chestUnlocked && !state.chestLootTaken else { return }
        var s = state; s.chestLootTaken = true; state = s
        addItem(.acornTop)
        addItem(.toyBattery)
        cheerToast(t("Found Acorn Cap & Sunny Battery!", "获得「橡果帽」和「阳光小电池」！"), happy: true)
    }

    func fishKnotHole() {
        guard !state.knotHoleFished else { return }
        if selectedItem == .magnetWand {
            useUpItem(.magnetWand)
            var s = state; s.knotHoleFished = true; state = s
            addItem(.acornBottom)
            cheerToast(t("Click! Magnet pulled out the Acorn Nut (Bottom)!", "咔哒！磁铁吸出了「橡果仁（下半）」！"), happy: true)
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Too deep for little paws! Equip the Magnet Wand first.", "树洞太深伸不进去啦！先选中「磁铁小魔棒」吧。"), happy: false)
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
            cheerToast(t("Pattern Genius! Secret toy cubby opened!", "找规律小天才！隐藏暗格打开啦！"), happy: true)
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
            cheerToast(t("Battery clicked in!", "阳光小电池装好啦！"), happy: true)
            checkRainbowSolved()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Equip the Sunny Battery from your Backpack first!", "请先从背包选中「阳光小电池」！"), happy: false)
        }
    }

    func insertRainbowPlug() {
        guard !state.plugInserted else { return }
        if selectedItem == .rainbowPlug {
            useUpItem(.rainbowPlug)
            var s = state; s.plugInserted = true; state = s
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playPickupSparkle()
            cheerToast(t("Rainbow Plug connected!", "彩虹插头插好啦！"), happy: true)
            checkRainbowSolved()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Equip the Rainbow Plug from your Backpack first!", "请先从背包选中「彩虹插头」！"), happy: false)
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
        cheerToast(t("Rainbow lights glowing! The Trapdoor latch unlocked!", "彩虹彩灯点亮啦！活板门锁扣已经松开！"), happy: true)
    }

    func tryEscapeTreehouse() {
        if !state.rainbowSolved {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Light up the Rainbow Box on Wall 4 first!", "先去4号墙点亮彩虹灯盒松开锁扣吧！"), happy: false)
            return
        }
        if selectedItem == .acornKey {
            useUpItem(.acornKey)
            completeCurrentRoom()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Latch is open! Equip your crafted Golden Acorn Key!", "锁扣已开！快选中拼好的「金橡果钥匙」吧！"), happy: false)
        }
    }

    // MARK: - ROOM 2: THE CANDY BAKERY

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
            cheerToast(t("Ding-a-ling! Super math! Cash drawer popped open!", "叮铃铃！算术太棒啦！收银机抽屉弹开了！"), happy: true)
        } else {
            state = s
        }
    }

    func collectRegisterLoot() {
        guard state.regUnlocked && !state.regLootTaken else { return }
        var s = state; s.regLootTaken = true; state = s
        addItem(.ovenMitt)
        addItem(.starLeft)
        cheerToast(t("Got Oven Mitt & Star Cookie (Left)!", "获得「隔热小手套」和「星星饼干（左半）」！"), happy: true)
    }

    func tapCandyBell(_ index: Int) {
        MarimbaSoundEngine.shared.playCandyBell(index: index)
        guard !state.bellsSolved else { return }
        let target = [0, 2, 3, 1] // Pink, Yellow, Mint, Blue
        var s = state
        if index == target[s.bellProgress.count] {
            s.bellProgress.append(index)
            KidsHaptics.shared.pop()
            if s.bellProgress == target {
                s.bellsSolved = true
                state = s
                KidsHaptics.shared.cheer()
                MarimbaSoundEngine.shared.playMagicCraft()
                cheerToast(t("Sweet melody! The Cupcake Glass Dome lifted!", "旋律真好听！蛋糕玻璃罩打开啦！"), happy: true)
            } else {
                state = s
            }
        } else {
            s.bellProgress = []
            state = s
            KidsHaptics.shared.boing()
            cheerToast(t("Oops, try following the colorful cupcake song card again!", "哎呀，再对照彩色曲谱卡试试吧！"), happy: false)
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
            cheerToast(t("Safe & warm! You got Star Cookie (Right)!", "戴手套安全取出「星星饼干（右半）」！"), happy: true)
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Whoa, hot tray! Equip the Oven Mitt to stay safe!", "烤盘好烫！先戴上背包里的「隔热小手套」哦！"), happy: false)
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
            cheerToast(t("Equip the Bakery Whisk from your Backpack first!", "请先选中「打蛋搅拌棒」！"), happy: false)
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
            cheerToast(t("Equip the Frosting Bag from your Backpack first!", "请先选中「彩色糖霜袋」！"), happy: false)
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
        cheerToast(t("Exactly 11 scoops! Frosting melted off the Gingerbread Door!", "正好 11 勺！姜饼大门的糖霜锁融化啦！"), happy: true)
    }

    func tryEscapeBakery() {
        if !state.mixerSolved {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Finish the 11-Scoop Mixer on Wall 4 first!", "先去4号墙完成 11 勺搅拌机任务吧！"), happy: false)
            return
        }
        if selectedItem == .starBadge {
            useUpItem(.starBadge)
            completeCurrentRoom()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Frosting cleared! Equip your Golden Star Cookie!", "糖霜已融化！快选中拼好的「完整星星金饼干」吧！"), happy: false)
        }
    }

    // MARK: - ROOM 3: THE DINO SPACE LAB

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
                id: "toes", emoji: "🐾",
                title: KText("Dino Footprint Toes", "恐龙脚趾数量"),
                note: KText("Left → Right dino footprints: 3 toes, 5 toes, 4 toes!", "从左到右的恐龙脚趾数：3趾、5趾、4趾！")
            ))
            cheerToast(t("Whoa! Sand brushed away—count the dino toes (3 - 5 - 4)!", "哇！细沙扫开啦——数数恐龙脚趾（3 - 5 - 4）！"), happy: true)
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("It's covered in sand! Equip the Fossil Brush first!", "沙子把化石盖住啦！先选中「化石小毛刷」吧！"), happy: false)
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
            cheerToast(t("Space Locker unlocked!", "太空密码柜打开啦！"), happy: true)
        } else {
            state = s
        }
    }

    func collectLockerLoot() {
        guard state.lockerUnlocked && !state.lockerLootTaken else { return }
        var s = state; s.lockerLootTaken = true; state = s
        addItem(.rocketRing)
        addItem(.powerChip)
        cheerToast(t("Got Rocket Key Ring & Dino Power Chip!", "获得「火箭钥匙环」和「恐龙能量芯片」！"), happy: true)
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
                cheerToast(t("Space Scientist! The Star Capsule opened!", "小小航天科学家！星光胶囊打开啦！"), happy: true)
            } else {
                state = s
            }
        } else {
            s.planetProgress = []
            state = s
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Try starting with the planet closest to the Sun (check Wall 1 poster)!", "再试试从离太阳最近的行星开始点（看看1号墙海报）！"), happy: false)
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
            cheerToast(t("Robo-Dino powered on! Guide it to the Gold Star!", "机械恐龙开机啦！用方向键带它走到金色星星吧！"), happy: true)
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Robo-Dino is sleepy! Equip the Dino Power Chip first.", "机械恐龙没电啦！先装备「恐龙能量芯片」。"), happy: false)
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
            cheerToast(t("Bump! Steer around the Moon Rocks!", "哎呀撞到月球石头啦！绕开走吧！"), happy: false)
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
            cheerToast(t("Coding Hero! Rocket Launch Hatch is fully powered!", "编程小英雄！火箭发射舱门能量满格！"), happy: true)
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
            cheerToast(t("Guide Robo-Dino to the Gold Star on Wall 4 first!", "先去4号墙指挥机械恐龙吃到金色星星吧！"), happy: false)
            return
        }
        if selectedItem == .rocketKey {
            useUpItem(.rocketKey)
            completeCurrentRoom()
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            cheerToast(t("Rocket powered! Equip your crafted Rocket Launch Key!", "火箭已通电！快选中拼好的「火箭发射总钥匙」吧！"), happy: false)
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

    // MARK: - Pip the Squirrel's Friendly 3-Step Hints

    func pipHint() -> KidsHintStep {
        let s = state
        switch activeRoom {
        case .treehouse:
            if !s.magnetTaken {
                return KidsHintStep(
                    pipSay: KText("Check Wall 2 by the colorful painting easel!", "去2号墙的彩色画架旁边看看吧！"),
                    clue: KText("There's a shiny Magnet Wand waiting for you to pick up.", "画架旁边放着一根亮晶晶的「磁铁小魔棒」！"),
                    answer: KText("Go to Wall 2 and tap the Magnet Wand to put it in your Backpack.", "切到2号墙，点击「磁铁小魔棒」收进小书包。")
                )
            }
            if !s.knotHoleFished {
                return KidsHintStep(
                    pipSay: KText("Peek inside the tree knot-hole on Wall 4!", "去4号墙的神秘小树洞里探探险吧！"),
                    clue: KText("Use your Magnet Wand to pull out what's hiding inside the hole.", "用「磁铁小魔棒」把树洞里藏着的宝物吸出来！"),
                    answer: KText("Wall 4 → Knot-Hole → select Magnet Wand → tap Fish Out to get Acorn Nut.", "4号墙→小树洞→选中磁铁小魔棒→点击吸出「橡果仁」。")
                )
            }
            if !s.chestUnlocked || !s.chestLootTaken {
                return KidsHintStep(
                    pipSay: KText("Look out the sunny window on Wall 1 and count the friendly birds!", "去1号墙的阳光窗户数一数彩色鸟屋上的小鸟吧！"),
                    clue: KText("Count Red, Blue, and Yellow birds, then put those 3 numbers on the Wall 2 Toy Chest.", "数出红、蓝、黄鸟屋的小鸟数量，填进2号墙玩具宝箱密码！"),
                    answer: KText("Wall 2 → Toy Chest → enter 3 - 5 - 2 → take Acorn Cap & Sunny Battery!", "2号墙→玩具箱→输入 3 - 5 - 2 → 拿取「橡果帽」和「阳光小电池」！")
                )
            }
            if !s.backpack.contains(.acornKey) {
                return KidsHintStep(
                    pipSay: KText("You found both halves of the Acorn Key!", "你集齐了橡果钥匙的两半啦！"),
                    clue: KText("Tap Combine in your Backpack to snap Acorn Cap and Acorn Nut together.", "点击小书包里的「拼合」，把橡果帽和橡果仁拼在一起！"),
                    answer: KText("Tap Combine → Acorn Cap → Acorn Nut → Golden Acorn Key!", "点击「拼合」→ 橡果帽 → 橡果仁 → 得到「金橡果钥匙」！")
                )
            }
            if !s.patternSolved || !s.plugTaken {
                return KidsHintStep(
                    pipSay: KText("Visit the playful Pattern Toy Shelf on Wall 3!", "去3号墙玩一玩找规律玩具架吧！"),
                    clue: KText("Pick the missing shape, fruit, and skip-counting number to finish all 3 rows.", "补全三排图形、水果和双数规律就能打开暗格哦！"),
                    answer: KText("Wall 3 → Pattern Shelf → pick ▲, 🍎, and 8 → collect Rainbow Plug!", "3号墙→规律架→选 ▲、🍎、8 → 拿取「彩虹插头」！")
                )
            }
            if !s.rainbowSolved {
                return KidsHintStep(
                    pipSay: KText("Time for color mixing magic on Wall 4's Rainbow Lantern Box!", "去4号墙彩虹灯盒施展混色魔法吧！"),
                    clue: KText("Put in Sunny Battery + Rainbow Plug, then match Red+Yellow, Blue+Yellow, Red+Blue (check the Easel!).", "装入电池和彩虹插头，再按画架把三盏灯调成 红+黄、蓝+黄、红+蓝 的混合色！"),
                    answer: KText("Insert Battery & Plug, then set lights to Orange, Green, Purple!", "装好电池与插头，把三盏灯调为：橙色、绿色、紫色！")
                )
            }
            return KidsHintStep(
                pipSay: KText("The Treehouse Trapdoor on Wall 1 is ready to open!", "1号墙的树屋活板门准备好打开啦！"),
                clue: KText("Equip your Golden Acorn Key and unlock the Trapdoor!", "选中「金橡果钥匙」去打开活板门吧！"),
                answer: KText("Wall 1 → Trapdoor → select Golden Acorn Key → Open!", "1号墙→活板门→选中「金橡果钥匙」→ 点击开门！")
            )

        case .bakery:
            if !s.whiskTaken {
                return KidsHintStep(
                    pipSay: KText("Grab the shiny Bakery Whisk on Wall 2!", "先去2号墙把亮晶晶的打蛋搅拌棒拿上吧！"),
                    clue: KText("Look on the right pantry shelf on Wall 2.", "就在2号墙右边的食材架子上！"),
                    answer: KText("Wall 2 → tap Bakery Whisk.", "2号墙→点击拾取「打蛋搅拌棒」。")
                )
            }
            if !s.regUnlocked || !s.regLootTaken {
                return KidsHintStep(
                    pipSay: KText("Check the Bakery Math Menu on Wall 1!", "去1号墙看看甜品店加法价目板吧！"),
                    clue: KText("Add Cupcake(4)+Donut(3), Cookie(5)+Donut(3), Cupcake(4)+Cookie(5) for the Cash Register.", "算一算 4+3、5+3、4+5，输入2号墙小收银机！"),
                    answer: KText("Wall 2 → Cash Register → enter 7 - 8 - 9 → take Oven Mitt & Star Cookie (Left).", "2号墙→收银机→输入 7 - 8 - 9 → 拿取「隔热小手套」和「星星饼干（左半）」。")
                )
            }
            if !s.ovenOpened {
                return KidsHintStep(
                    pipSay: KText("Something yummy is baking in the Wall 4 Cookie Oven!", "4号墙暖呼呼的烤箱里有香喷喷的宝物哦！"),
                    clue: KText("Wear your Oven Mitt first so your hands stay safe!", "先戴上「隔热小手套」保护小手，再去开烤箱！"),
                    answer: KText("Wall 4 → Cookie Oven → select Oven Mitt → Take Star Cookie (Right).", "4号墙→烤箱→选中隔热手套→拿取「星星饼干（右半）」。")
                )
            }
            if !s.backpack.contains(.starBadge) {
                return KidsHintStep(
                    pipSay: KText("Snap both Star Cookie halves together in your Backpack!", "在小书包里把两半星星饼干拼起来吧！"),
                    clue: KText("Tap Combine → Star Cookie (Left) → Star Cookie (Right).", "点「拼合」→ 星星饼干左半 → 星星饼干右半。"),
                    answer: KText("Combine both cookie halves to craft Golden Star Cookie!", "拼合两半得到「完整星星金饼干」！")
                )
            }
            if !s.bellsSolved || !s.frostingTaken {
                return KidsHintStep(
                    pipSay: KText("Play a sweet song on Wall 3's Rainbow Candy Bells!", "去3号墙敲响彩虹糖果音乐铃吧！"),
                    clue: KText("Tap the bells matching the 4 colorful cupcakes on the song card.", "按彩色曲谱卡上 4 颗纸杯蛋糕的颜色顺序敲铃！"),
                    answer: KText("Wall 3 → Candy Bells → tap Pink, Yellow, Mint, Blue → take Frosting Bag!", "3号墙→音乐铃→依次敲 粉、黄、薄荷绿、蓝 → 拿「彩色糖霜袋」！")
                )
            }
            if !s.mixerSolved {
                return KidsHintStep(
                    pipSay: KText("Time to mix 11 sprinkle scoops on Wall 4!", "去4号墙搅拌机凑齐 11 勺彩糖吧！"),
                    clue: KText("Attach Whisk & Frosting Bag, then pick scoops that add up to 11 (like 4+7 or 2+4+5!).", "装上搅拌棒和糖霜袋，再选相加等于 11 的勺子（4+7 或 2+4+5 都行哦！）。"),
                    answer: KText("Wall 4 → Mixer → attach Whisk & Frosting → select +4 and +7 (= 11)!", "4号墙→搅拌机→装好工具→点选 +4 和 +7（共11勺）！")
                )
            }
            return KidsHintStep(
                pipSay: KText("The Gingerbread Door on Wall 1 is ready!", "1号墙的姜饼大门糖霜化开啦！"),
                clue: KText("Equip your Golden Star Cookie and open the bakery door!", "装备「完整星星金饼干」打开大门吧！"),
                answer: KText("Wall 1 → Gingerbread Door → select Golden Star Cookie → Open!", "1号墙→姜饼大门→选中完整星星金饼干→点击开门！")
            )

        case .dinoLab:
            if !s.brushTaken {
                return KidsHintStep(
                    pipSay: KText("Pick up the Fossil Brush on Wall 2!", "先去2号墙拿起「化石小毛刷」吧！"),
                    clue: KText("Look right beside the Dino Fossil Sandbox.", "就在恐龙化石沙盘旁边！"),
                    answer: KText("Wall 2 → tap Fossil Brush.", "2号墙→点击拾取「化石小毛刷」。")
                )
            }
            if !s.sandBrushed {
                return KidsHintStep(
                    pipSay: KText("Brush away the sand in Wall 2's Dino Sandbox!", "用毛刷轻轻扫开2号墙沙盘里的细沙吧！"),
                    clue: KText("Equip your Fossil Brush and tap the sandy fossil box.", "选中「化石小毛刷」点击化石沙盘！"),
                    answer: KText("Wall 2 → Sandbox → select Fossil Brush → Brush Sand (reveals 3-5-4 toes).", "2号墙→化石沙盘→选中毛刷扫沙，露出 3-5-4 个脚趾。")
                )
            }
            if !s.lockerUnlocked || !s.lockerLootTaken {
                return KidsHintStep(
                    pipSay: KText("Unlock the Space Gear Locker on Wall 2!", "用恐龙脚趾数字打开2号墙太空密码柜！"),
                    clue: KText("Enter the 3 dino footprint toe counts from Left to Right.", "从左到右输入三枚恐龙脚印的脚趾数。"),
                    answer: KText("Wall 2 → Space Locker → enter 3 - 5 - 4 → take Rocket Key Ring & Dino Power Chip!", "2号墙→密码柜→输入 3 - 5 - 4 → 拿取「火箭钥匙环」和「恐龙能量芯片」！")
                )
            }
            if !s.planetsSolved || !s.crystalTaken {
                return KidsHintStep(
                    pipSay: KText("Check the Solar System Poster on Wall 1, then visit Wall 3!", "先看1号墙的太阳系科普图，再去3号墙排序台！"),
                    clue: KText("Tap the 4 planets in order from closest to farthest from the Sun.", "按离太阳由近到远的顺序点击4颗行星！"),
                    answer: KText("Wall 3 → Planet Console → tap Mercury, Earth, Mars, Saturn → take Star Crystal!", "3号墙→行星台→依次点 水星、地球、火星、土星 → 拿「星光能量晶石」！")
                )
            }
            if !s.backpack.contains(.rocketKey) {
                return KidsHintStep(
                    pipSay: KText("Craft the Rocket Launch Key in your Backpack!", "在小书包里合成「火箭发射总钥匙」吧！"),
                    clue: KText("Combine Rocket Key Ring + Star Crystal.", "点击「拼合」→ 火箭钥匙环 → 星光能量晶石。"),
                    answer: KText("Tap Combine → Rocket Key Ring → Star Crystal → Rocket Launch Key!", "拼合得到「火箭发射总钥匙」！")
                )
            }
            if !s.codingSolved {
                return KidsHintStep(
                    pipSay: KText("Power up Robo-Dino on Wall 4's Coding Grid!", "去4号墙启动机械恐龙编程格吧！"),
                    clue: KText("Insert the Dino Power Chip, then tap arrow buttons to walk around rocks to the Gold Star!", "插上能量芯片，用方向按钮带恐龙绕开石头走到右上角星星！"),
                    answer: KText("Insert Power Chip → go Right, Right, Right, Up, Up, Up (or Up, Up, Up, Right, Right, Right)!", "插上芯片→沿边缘走 右右右上上上（或 上上上右右右）吃到星星！")
                )
            }
            return KidsHintStep(
                pipSay: KText("Countdown ready on Wall 1's Rocket Hatch!", "1号墙火箭发射门已经满电倒计时啦！"),
                clue: KText("Equip your Rocket Launch Key and launch the Rocket Hatch!", "装备「火箭发射总钥匙」开启火箭发射门吧！"),
                answer: KText("Wall 1 → Rocket Hatch → select Rocket Launch Key → BLAST OFF!", "1号墙→火箭门→选中火箭发射总钥匙→发射通关！")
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
