import Foundation
import SwiftUI

enum DoorsModalKind: String, Identifiable {
    case clueSpot
    case safePuzzle
    case exitDoor
    case hintSheet
    var id: String { rawValue }
}

enum DoorsPocketItem: String, Identifiable, Equatable {
    case tool
    case keyHalfA
    case keyHalfB
    case doorKey
    var id: String { rawValue }
}

@MainActor
final class HundredDoorsStore: ObservableObject {
    @Published var clearedRooms: Set<Int> = []
    @Published var starsByRoom: [Int: Int] = [:]
    @Published var highestUnlocked: Int = 1
    @Published var freePlayUnlockAll: Bool = false
    @Published var selectedChapter: Int = 0

    // Active single-room session state
    @Published var currentRoomID: Int = 1
    @Published var toolTaken: Bool = false
    @Published var clueRevealed: Bool = false
    @Published var puzzleSolved: Bool = false
    @Published var keyCollected: Bool = false
    @Published var keyHalfATaken: Bool = false
    @Published var keyHalfBTaken: Bool = false
    @Published var bossKeyCrafted: Bool = false
    @Published var doorCleared: Bool = false
    @Published var hintsUsed: Int = 0
    @Published var hintStep: Int = 1

    @Published var activeModal: DoorsModalKind? = nil
    @Published var selectedPocket: DoorsPocketItem? = nil
    @Published var combineMode: Bool = false
    @Published var sparkleScan: Bool = false
    @Published var toastMsg: String? = nil
    @Published var toastHappy: Bool = false

    // Puzzle interactive buffers (reset on room load)
    @Published var dialDigits: [Int] = [0, 0, 0]
    @Published var colorProgress: [Int] = []
    @Published var switchValues: [Bool] = [false, false, false, false]
    @Published var sumSelected: [Bool] = [false, false, false, false]
    @Published var noteProgress: [Int] = []
    @Published var symbolValues: [Int] = [0, 0, 0]
    @Published var arrowProgress: [Int] = []
    @Published var logicPicked: [Bool] = [false, false, false, false, false]
    @Published var mirrorValues: [Int] = [0, 0, 0]

    private var toastTask: Task<Void, Never>?

    private static let clearedKey = "TreehouseEscape.doors100.cleared.v1"
    private static let starsKey = "TreehouseEscape.doors100.stars.v1"
    private static let highestKey = "TreehouseEscape.doors100.highest.v1"
    private static let freePlayKey = "TreehouseEscape.doors100.freePlay.v1"

    init() {
        if let arr = UserDefaults.standard.array(forKey: Self.clearedKey) as? [Int] {
            clearedRooms = Set(arr)
        }
        if let data = UserDefaults.standard.data(forKey: Self.starsKey),
           let dec = try? JSONDecoder().decode([Int: Int].self, from: data) {
            starsByRoom = dec
        }
        let savedHi = UserDefaults.standard.integer(forKey: Self.highestKey)
        highestUnlocked = max(1, min(100, savedHi == 0 ? 1 : savedHi))
        freePlayUnlockAll = UserDefaults.standard.bool(forKey: Self.freePlayKey)
        selectedChapter = max(0, min(9, (highestUnlocked - 1) / 10))
    }

    var level: DoorsLevelDef { HundredDoorsCatalog.level(currentRoomID) }

    func isRoomUnlocked(_ id: Int) -> Bool {
        freePlayUnlockAll || id <= highestUnlocked || clearedRooms.contains(id)
    }

    func toggleFreePlay() {
        freePlayUnlockAll.toggle()
        UserDefaults.standard.set(freePlayUnlockAll, forKey: Self.freePlayKey)
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playWoodPop()
    }

    var pocketItems: [DoorsPocketItem] {
        var arr: [DoorsPocketItem] = []
        if toolTaken && !clueRevealed { arr.append(.tool) }
        if level.isBoss {
            if keyHalfATaken && !bossKeyCrafted { arr.append(.keyHalfA) }
            if keyHalfBTaken && !bossKeyCrafted { arr.append(.keyHalfB) }
            if bossKeyCrafted && !doorCleared { arr.append(.doorKey) }
        } else {
            if keyCollected && !doorCleared { arr.append(.doorKey) }
        }
        return arr
    }

    var hasReadyDoorKey: Bool {
        level.isBoss ? bossKeyCrafted : keyCollected
    }

    func startRoom(_ id: Int) {
        let clamped = max(1, min(100, id))
        currentRoomID = clamped
        selectedChapter = (clamped - 1) / 10
        let lvl = HundredDoorsCatalog.level(clamped)

        toolTaken = false
        clueRevealed = false
        puzzleSolved = false
        keyCollected = false
        keyHalfATaken = false
        keyHalfBTaken = false
        bossKeyCrafted = false
        doorCleared = false
        hintsUsed = 0
        hintStep = 1
        activeModal = nil
        selectedPocket = nil
        combineMode = false
        sparkleScan = false

        dialDigits = Array(repeating: 0, count: max(3, lvl.digitCode.count))
        colorProgress = []
        switchValues = [false, false, false, false]
        sumSelected = [false, false, false, false]
        noteProgress = []
        symbolValues = Array(repeating: 0, count: max(3, lvl.symbolTarget.count))
        arrowProgress = []
        logicPicked = [false, false, false, false, false]
        mirrorValues = [0, 0, 0]

        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playPickupSparkle()
    }

    func toast(_ msg: String, happy: Bool) {
        toastTask?.cancel()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            toastMsg = msg
            toastHappy = happy
        }
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 3_200_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.25)) { toastMsg = nil }
        }
    }

    func triggerScan() {
        sparkleScan = true
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playPickupSparkle()
        Task {
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            sparkleScan = false
        }
    }

    func openModal(_ m: DoorsModalKind) {
        activeModal = m
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playWoodPop()
    }

    func closeModal() {
        activeModal = nil
        KidsHaptics.shared.pop()
    }

    func pickupTool(lang: KidsLang) {
        guard !toolTaken else { return }
        toolTaken = true
        selectedPocket = .tool
        KidsHaptics.shared.cheer()
        MarimbaSoundEngine.shared.playPickupSparkle()
        let msg = lang == .en
            ? "Picked up \(level.toolName.en)! Use it on \(level.template.clueSpotLabel.en)."
            : "拿到「\(level.toolName.zh)」！快去查看「\(level.template.clueSpotLabel.zh)」吧！"
        toast(msg, happy: true)
    }

    func tapPocket(_ item: DoorsPocketItem, lang: KidsLang) {
        if combineMode {
            if let first = selectedPocket {
                if first == item {
                    selectedPocket = nil
                    combineMode = false
                    return
                }
                let pair = Set([first, item])
                if pair == Set([.keyHalfA, .keyHalfB]) {
                    bossKeyCrafted = true
                    selectedPocket = .doorKey
                    combineMode = false
                    KidsHaptics.shared.cheer()
                    MarimbaSoundEngine.shared.playMagicCraft()
                    toast(lang == .en ? "👑 Golden Master Boss Key forged!" : "👑 拼合成功！得到「黄金 Boss 主钥匙」！", happy: true)
                } else {
                    combineMode = false
                    KidsHaptics.shared.boing()
                    MarimbaSoundEngine.shared.playBoing()
                    toast(lang == .en ? "Tap Boss Key Half A + Half B together!" : "请把 Boss 钥匙的上半与下半拼合！", happy: false)
                }
            } else {
                selectedPocket = item
                KidsHaptics.shared.pop()
            }
            return
        }
        selectedPocket = (selectedPocket == item) ? nil : item
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playWoodPop()
    }

    func toggleCombine(lang: KidsLang) {
        combineMode.toggle()
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playWoodPop()
        if combineMode {
            toast(lang == .en ? "Tap Key Half A & Key Half B in your Pocket!" : "点选口袋里的两半 Boss 钥匙拼合！", happy: false)
        }
    }

    func useToolOnClueSpot(lang: KidsLang) {
        guard !clueRevealed else { return }
        if selectedPocket == .tool || (toolTaken && pocketItems == [.tool]) {
            clueRevealed = true
            if selectedPocket == .tool { selectedPocket = nil }
            if level.isBoss {
                keyHalfATaken = true
                selectedPocket = .keyHalfA
            }
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            let msg = level.isBoss
                ? (lang == .en ? "Clue uncovered + Found Boss Key Half A!" : "发现隐藏线索，并获得「Boss 钥匙（上半）」！")
                : (lang == .en ? "Secret clue uncovered! Use it on \(level.template.safeSpotLabel.en)." : "发现隐藏线索！快去解开「\(level.template.safeSpotLabel.zh)」吧！")
            toast(msg, happy: true)
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            let msg = toolTaken
                ? (lang == .en ? "Tap \(level.toolName.en) in the Pocket bar below first!" : "先点选下方口袋里的「\(level.toolName.zh)」！")
                : (lang == .en ? "Find \(level.toolName.en) in the room first!" : "先在房间里找到「\(level.toolName.zh)」哦！")
            toast(msg, happy: false)
        }
    }

    // MARK: - 10 Puzzle Actions

    func stepDial(at idx: Int, delta: Int, lang: KidsLang) {
        guard !puzzleSolved, idx < dialDigits.count else { return }
        dialDigits[idx] = (dialDigits[idx] + delta + 10) % 10
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if dialDigits == level.digitCode {
            markPuzzleSolved(lang: lang)
        }
    }

    func tapColor(_ c: Int, lang: KidsLang) {
        guard !puzzleSolved else { return }
        MarimbaSoundEngine.shared.playCandyBell(index: c % 5)
        let target = level.colorSeq
        if c == target[colorProgress.count] {
            colorProgress.append(c)
            KidsHaptics.shared.pop()
            if colorProgress == target { markPuzzleSolved(lang: lang) }
        } else {
            colorProgress = []
            KidsHaptics.shared.boing()
            toast(lang == .en ? "Oops! Check the clue card color order and try again." : "顺序不对哦，看一眼线索卡重新点吧！", happy: false)
        }
    }

    func toggleSwitch(_ idx: Int, lang: KidsLang) {
        guard !puzzleSolved, idx < switchValues.count else { return }
        switchValues[idx].toggle()
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if switchValues == level.switchTarget { markPuzzleSolved(lang: lang) }
    }

    var currentSumTotal: Int {
        sumSelected.enumerated().reduce(0) { acc, pair in
            acc + (pair.element && pair.offset < level.sumValues.count ? level.sumValues[pair.offset] : 0)
        }
    }

    func toggleSumPiece(_ idx: Int, lang: KidsLang) {
        guard !puzzleSolved, idx < sumSelected.count else { return }
        sumSelected[idx].toggle()
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if currentSumTotal == level.sumTarget { markPuzzleSolved(lang: lang) }
    }

    func tapNote(_ n: Int, lang: KidsLang) {
        MarimbaSoundEngine.shared.playCandyBell(index: n % 5)
        guard !puzzleSolved else { return }
        let target = level.noteSeq
        if n == target[noteProgress.count] {
            noteProgress.append(n)
            KidsHaptics.shared.pop()
            if noteProgress == target { markPuzzleSolved(lang: lang) }
        } else {
            noteProgress = []
            KidsHaptics.shared.boing()
            toast(lang == .en ? "Try playing the melody from the Clue Card again!" : "旋律不太对哦，对照线索卡再弹一次！", happy: false)
        }
    }

    func cycleSymbol(_ idx: Int, lang: KidsLang) {
        guard !puzzleSolved, idx < symbolValues.count else { return }
        symbolValues[idx] = (symbolValues[idx] + 1) % 4
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playCandyBell(index: symbolValues[idx])
        if symbolValues == level.symbolTarget { markPuzzleSolved(lang: lang) }
    }

    func tapArrow(_ dir: Int, lang: KidsLang) {
        guard !puzzleSolved else { return }
        let target = level.arrowSeq
        if dir == target[arrowProgress.count] {
            arrowProgress.append(dir)
            KidsHaptics.shared.pop()
            MarimbaSoundEngine.shared.playMarimbaTick()
            if arrowProgress == target { markPuzzleSolved(lang: lang) }
        } else {
            arrowProgress = []
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            toast(lang == .en ? "Wrong turn! Follow the arrow path on your Clue Card." : "方向按错啦！对照线索卡上的箭头路线再按一次。", happy: false)
        }
    }

    func tapLogicOption(_ idx: Int, lang: KidsLang) {
        guard !puzzleSolved, idx < level.logicOptions.count else { return }
        if !level.logicOptions[idx].isCorrect {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            toast(lang == .en ? "That one doesn't match the rule — try another!" : "这个不符合规律哦，换一个试试！", happy: false)
            return
        }
        guard !logicPicked[idx] else { return }
        logicPicked[idx] = true
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playCandyBell(index: idx % 5)
        let allCorrectPicked = level.logicOptions.enumerated().allSatisfy { !$0.element.isCorrect || logicPicked[$0.offset] }
        if allCorrectPicked { markPuzzleSolved(lang: lang) }
    }

    func cycleMirror(_ row: Int, lang: KidsLang) {
        guard !puzzleSolved, row < mirrorValues.count else { return }
        mirrorValues[row] = (mirrorValues[row] + 1) % 4
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playCandyBell(index: mirrorValues[row])
        if mirrorValues == level.mirrorTarget { markPuzzleSolved(lang: lang) }
    }

    private func markPuzzleSolved(lang: KidsLang) {
        puzzleSolved = true
        KidsHaptics.shared.cheer()
        MarimbaSoundEngine.shared.playMagicCraft()
        toast(lang == .en ? "🎉 Lockbox clicked open! Collect your Key!" : "🎉 机关弹开啦！快收下钥匙开门！", happy: true)
    }

    func collectSafeReward(lang: KidsLang) {
        guard puzzleSolved else { return }
        if level.isBoss {
            guard !keyHalfBTaken else { return }
            keyHalfBTaken = true
            selectedPocket = .keyHalfB
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playPickupSparkle()
            toast(lang == .en ? "Got Boss Key Half B! Tap Combine in your Pocket!" : "拿到「Boss 钥匙（下半）」！点口袋「拼合」合成主钥匙！", happy: true)
        } else {
            guard !keyCollected else { return }
            keyCollected = true
            selectedPocket = .doorKey
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playPickupSparkle()
            toast(lang == .en ? "🔑 Got Room \(currentRoomID) Key! Unlock the Exit Door!" : "🔑 拿到第 \(currentRoomID) 关钥匙！快去开出口门吧！", happy: true)
        }
    }

    func tryUnlockExitDoor(lang: KidsLang) {
        guard !doorCleared else { return }
        if !hasReadyDoorKey {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            let msg = level.isBoss
                ? (lang == .en ? "Combine Boss Key Half A + Half B first!" : "先把 Boss 钥匙上下两半拼合成完整主钥匙吧！")
                : (lang == .en ? "Locked! Solve \(level.template.safeSpotLabel.en) to get the Room Key." : "门锁着呢！先解开「\(level.template.safeSpotLabel.zh)」拿到钥匙吧。")
            toast(msg, happy: false)
            return
        }
        doorCleared = true
        activeModal = nil
        selectedPocket = nil
        clearedRooms.insert(currentRoomID)
        let stars = hintsUsed == 0 ? 3 : (hintsUsed <= 2 ? 2 : 1)
        starsByRoom[currentRoomID] = max(starsByRoom[currentRoomID] ?? 0, stars)
        if currentRoomID < 100 && highestUnlocked < currentRoomID + 1 {
            highestUnlocked = currentRoomID + 1
        }
        saveProgress()
        KidsHaptics.shared.cheer()
        MarimbaSoundEngine.shared.playVictoryFanfare()
    }

    func currentHint() -> KidsHintStep {
        let lvl = level
        if !toolTaken {
            return KidsHintStep(
                pipSay: KText("Look around the room for a glowing tool!", "先在房间里找找闪闪发光的小工具！"),
                clue: KText("Tap \(lvl.toolEmoji) \(lvl.toolName.en) to put it in your Pocket.", "点击「\(lvl.toolEmoji) \(lvl.toolName.zh)」收进口袋里！"),
                answer: KText("Tap the glowing \(lvl.toolName.en) pin right on the room scene.", "直接点击画面里发光的「\(lvl.toolName.zh)」圆标即可拾取。")
            )
        }
        if !clueRevealed {
            return KidsHintStep(
                pipSay: KText("Use your \(lvl.toolName.en) on \(lvl.template.clueSpotLabel.en)!", "用「\(lvl.toolName.zh)」去查看「\(lvl.template.clueSpotLabel.zh)」吧！"),
                clue: KText("Open \(lvl.template.clueSpotLabel.en) and tap Use \(lvl.toolName.en) to reveal the hidden clue.", "点开「\(lvl.template.clueSpotLabel.zh)」，点击使用「\(lvl.toolName.zh)」就能发现秘密线索！"),
                answer: KText("Tap \(lvl.template.clueSpotLabel.en) → tap Use \(lvl.toolName.en)!", "点击「\(lvl.template.clueSpotLabel.zh)」→ 点击使用「\(lvl.toolName.zh)」！")
            )
        }
        if !puzzleSolved {
            return KidsHintStep(
                pipSay: KText("Take your clue to \(lvl.template.safeSpotLabel.en)!", "带着线索去解开「\(lvl.template.safeSpotLabel.zh)」吧！"),
                clue: lvl.clueSummary,
                answer: lvl.answerCheat
            )
        }
        if !hasReadyDoorKey {
            if lvl.isBoss {
                return KidsHintStep(
                    pipSay: KText("Collect Boss Key Half B and snap both halves together!", "收下 Boss 钥匙下半并拼合成完整主钥匙！"),
                    clue: KText("Tap ✨ Combine in your Pocket, then tap Half A + Half B.", "点击口袋里的「✨ 拼合」，再依次点上半和下半！"),
                    answer: KText("Collect Half B → ✨ Combine → Half A + Half B → Golden Master Boss Key!", "收下下半 → 点✨拼合 → 上半+下半 → 得到黄金主钥匙！")
                )
            }
            return KidsHintStep(
                pipSay: KText("Don't forget to grab the key from the open lockbox!", "别忘了从打开的密码盒里拿走钥匙哦！"),
                clue: KText("Open \(lvl.template.safeSpotLabel.en) and tap Collect Key.", "打开「\(lvl.template.safeSpotLabel.zh)」点击拿取钥匙！"),
                answer: KText("Tap \(lvl.template.safeSpotLabel.en) → Collect Room Key!", "点开「\(lvl.template.safeSpotLabel.zh)」→ 拿取房间钥匙！")
            )
        }
        return KidsHintStep(
            pipSay: KText("You have the key — time to unlock \(lvl.template.doorLabel.en)!", "钥匙到手啦，快去打开「\(lvl.template.doorLabel.zh)」逃出这一关！"),
            clue: KText("Tap \(lvl.template.doorLabel.en) and press Unlock Door!", "点击房间里的「\(lvl.template.doorLabel.zh)」，再点开门！"),
            answer: KText("Tap \(lvl.template.doorLabel.en) → Unlock Door & Advance to Room \(min(100, currentRoomID + 1))!", "点击「\(lvl.template.doorLabel.zh)」→ 开门进入下一关！")
        )
    }

    func recordHint() {
        hintsUsed += 1
    }

    private func saveProgress() {
        UserDefaults.standard.set(Array(clearedRooms).sorted(), forKey: Self.clearedKey)
        if let d = try? JSONEncoder().encode(starsByRoom) {
            UserDefaults.standard.set(d, forKey: Self.starsKey)
        }
        UserDefaults.standard.set(highestUnlocked, forKey: Self.highestKey)
    }
}
