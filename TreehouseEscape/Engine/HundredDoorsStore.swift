import Foundation
import SwiftUI

enum DoorsModalKind: String, Identifiable {
    case clueSpot    // Clue inspection OR Mechanism A in dualLockCraft rooms
    case safePuzzle  // Primary puzzle lockbox (Mechanism B in dualLockCraft rooms)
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
    @Published var primarySolved: Bool = false
    @Published var secondarySolved: Bool = false
    @Published var keyCollected: Bool = false
    @Published var keyHalfATaken: Bool = false
    @Published var keyHalfBTaken: Bool = false
    @Published var masterKeyCrafted: Bool = false
    @Published var doorCleared: Bool = false
    @Published var hintsUsed: Int = 0
    @Published var hintStep: Int = 1

    @Published var activeModal: DoorsModalKind? = nil
    @Published var selectedPocket: DoorsPocketItem? = nil
    @Published var combineMode: Bool = false
    @Published var sparkleScan: Bool = false
    @Published var toastMsg: String? = nil
    @Published var toastHappy: Bool = false

    // Interactive puzzle buffers (disjoint between Mechanism A and Mechanism B!)
    @Published var dialDigits: [Int] = [0, 0, 0]
    @Published var wordIndices: [Int] = [0, 0, 0, 0]
    @Published var pipeRots: [Int] = []
    @Published var pipePowered: Set<Int> = []
    @Published var gearPos: [Int] = []
    @Published var mazeRow: Int = 0
    @Published var mazeCol: Int = 0
    @Published var mazeGotStar: Bool = false
    @Published var switchValues: [Bool] = [false, false, false, false]
    @Published var colorProgress: [Int] = []
    @Published var sumSelected: [Bool] = [false, false, false, false]
    @Published var noteProgress: [Int] = []
    @Published var logicPicked: [Bool] = []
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

    var isDualLockRoom: Bool { level.flow == .dualLockCraft }

    var needsRoomTool: Bool {
        level.flow == .toolClueSafe || level.flow == .clueSynthesis
    }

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
        if needsRoomTool && toolTaken && !clueRevealed { arr.append(.tool) }
        if isDualLockRoom {
            if keyHalfATaken && !masterKeyCrafted { arr.append(.keyHalfA) }
            if keyHalfBTaken && !masterKeyCrafted { arr.append(.keyHalfB) }
            if masterKeyCrafted && !doorCleared { arr.append(.doorKey) }
        } else {
            if keyCollected && !doorCleared { arr.append(.doorKey) }
        }
        return arr
    }

    var hasReadyDoorKey: Bool {
        isDualLockRoom ? masterKeyCrafted : keyCollected
    }

    func startRoom(_ id: Int) {
        let clamped = max(1, min(100, id))
        currentRoomID = clamped
        selectedChapter = (clamped - 1) / 10
        let lvl = HundredDoorsCatalog.level(clamped)

        toolTaken = !needsRoomTool
        clueRevealed = (lvl.flow == .directMechanism)
        primarySolved = false
        secondarySolved = false
        keyCollected = false
        keyHalfATaken = false
        keyHalfBTaken = false
        masterKeyCrafted = false
        doorCleared = false
        hintsUsed = 0
        hintStep = 1
        activeModal = nil
        selectedPocket = nil
        combineMode = false
        sparkleScan = false

        // Initialize interactive buffers for BOTH primary & optional secondary puzzle
        resetBuffers(for: lvl.primaryPuzzle)
        if let sec = lvl.secondaryPuzzle {
            resetBuffers(for: sec)
        }

        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playPickupSparkle()
    }

    private func resetBuffers(for spec: DoorsPuzzleSpec) {
        switch spec.kind {
        case .digitLock, .algebraLock, .sequenceLock:
            dialDigits = Array(repeating: 0, count: max(2, spec.digitCode.count))
        case .wordLock:
            wordIndices = Array(repeating: 0, count: max(4, spec.wordWheels.count))
        case .pipeConnect:
            if let ps = spec.pipeSpec {
                pipeRots = ps.initialRots
                pipePowered = Self.computePoweredPipes(spec: ps, rots: pipeRots).powered
            }
        case .gearSync:
            if let gs = spec.gearSpec { gearPos = gs.initial }
        case .mazeGrid:
            if let ms = spec.mazeSpec {
                mazeRow = ms.startRow
                mazeCol = ms.startCol
                mazeGotStar = (ms.starRow < 0)
            }
        case .lightsOut:
            switchValues = spec.switchInitial
        case .colorSequence:
            colorProgress = []
        case .targetSum:
            sumSelected = Array(repeating: false, count: spec.sumValues.count)
        case .musicNotes:
            noteProgress = []
        case .logicPick:
            logicPicked = Array(repeating: false, count: spec.logicOptions.count)
        case .mirrorGrid:
            mirrorValues = Array(repeating: 0, count: max(3, spec.mirrorTarget.count))
        }
    }

    // MARK: - PIPE BFS FLOW SIMULATOR

    static func pipeOpenMask(type: PipeTileKind, rot: Int) -> Int {
        let r = ((rot % 4) + 4) % 4
        // Bits: N=1, E=2, S=4, W=8
        switch type {
        case .empty: return 0
        case .straight: return (r % 2 == 0) ? (8 | 2) : (1 | 4)
        case .corner:
            switch r {
            case 0: return 1 | 2  // N-E
            case 1: return 2 | 4  // E-S
            case 2: return 4 | 8  // S-W
            default: return 8 | 1 // W-N
            }
        case .tee:
            switch r {
            case 0: return 8 | 1 | 2
            case 1: return 1 | 2 | 4
            case 2: return 2 | 4 | 8
            default: return 4 | 8 | 1
            }
        }
    }

    static func computePoweredPipes(spec: PipeSpec, rots: [Int]) -> (powered: Set<Int>, reachedExit: Bool) {
        let n = spec.gridSize
        guard rots.count == n * n else { return ([], false) }
        // Power enters cell (0,0) from West (bit 8)
        guard (pipeOpenMask(type: spec.types[0], rot: rots[0]) & 8) != 0 else {
            return ([], false)
        }
        var visited: Set<Int> = [0]
        var queue: [Int] = [0]
        let dirs: [(dr: Int, dc: Int, outBit: Int, inBit: Int)] = [
            (-1, 0, 1, 4), // N -> neighbor's S
            (0, 1, 2, 8),  // E -> neighbor's W
            (1, 0, 4, 1),  // S -> neighbor's N
            (0, -1, 8, 2)  // W -> neighbor's E
        ]
        while !queue.isEmpty {
            let cur = queue.removeFirst()
            let r = cur / n, c = cur % n
            let mask = pipeOpenMask(type: spec.types[cur], rot: rots[cur])
            for d in dirs {
                if (mask & d.outBit) == 0 { continue }
                let nr = r + d.dr, nc = c + d.dc
                guard nr >= 0, nr < n, nc >= 0, nc < n else { continue }
                let nIdx = nr * n + nc
                if visited.contains(nIdx) { continue }
                let nMask = pipeOpenMask(type: spec.types[nIdx], rot: rots[nIdx])
                if (nMask & d.inBit) != 0 {
                    visited.insert(nIdx)
                    queue.append(nIdx)
                }
            }
        }
        let endIdx = n * n - 1
        let reachedExit = visited.contains(endIdx) && ((pipeOpenMask(type: spec.types[endIdx], rot: rots[endIdx]) & 2) != 0)
        return (visited, reachedExit)
    }

    // MARK: - TOAST, SCAN, MODALS, POCKET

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
        guard needsRoomTool && !toolTaken else { return }
        toolTaken = true
        selectedPocket = .tool
        KidsHaptics.shared.cheer()
        MarimbaSoundEngine.shared.playPickupSparkle()
        toast(lang == .en
              ? "Picked up \(level.toolName.en)! Use it on \(level.template.clueSpotLabel.en)."
              : "拿到「\(level.toolName.zh)」！快去查看「\(level.template.clueSpotLabel.zh)」吧！", happy: true)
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
                    masterKeyCrafted = true
                    selectedPocket = .doorKey
                    combineMode = false
                    KidsHaptics.shared.cheer()
                    MarimbaSoundEngine.shared.playMagicCraft()
                    toast(lang == .en ? "👑 Master Key forged! Unlock the Exit Door!" : "👑 拼合成功！得到「完整主钥匙」，快去开门吧！", happy: true)
                } else {
                    combineMode = false
                    KidsHaptics.shared.boing()
                    MarimbaSoundEngine.shared.playBoing()
                    toast(lang == .en ? "Tap Key Half A + Key Half B together!" : "请把钥匙的上半与下半拼合！", happy: false)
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
            toast(lang == .en ? "Tap Key Half A & Key Half B in your Pocket!" : "点选口袋里的两半钥匙拼合！", happy: false)
        }
    }

    func useToolOnClueSpot(lang: KidsLang) {
        guard needsRoomTool && !clueRevealed else { return }
        if selectedPocket == .tool || (toolTaken && pocketItems == [.tool]) {
            clueRevealed = true
            if selectedPocket == .tool { selectedPocket = nil }
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playMagicCraft()
            toast(lang == .en
                  ? "Clue uncovered! Take it to \(level.template.safeSpotLabel.en)."
                  : "发现秘密线索！快去破解「\(level.template.safeSpotLabel.zh)」吧！", happy: true)
        } else {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            toast(toolTaken
                  ? (lang == .en ? "Tap \(level.toolName.en) in the Pocket bar below first!" : "先点选下方口袋里的「\(level.toolName.zh)」！")
                  : (lang == .en ? "Find \(level.toolName.en) in the room first!" : "先在房间里找到「\(level.toolName.zh)」哦！"), happy: false)
        }
    }

    // MARK: - UNIFIED PUZZLE ACTIONS (Work for BOTH Primary & Secondary Mechanisms!)

    private func isSolved(isSecondary: Bool) -> Bool {
        isSecondary ? secondarySolved : primarySolved
    }

    private func activeSpec(isSecondary: Bool) -> DoorsPuzzleSpec {
        if isSecondary, let sec = level.secondaryPuzzle { return sec }
        return level.primaryPuzzle
    }

    private func markSolved(isSecondary: Bool, lang: KidsLang) {
        if isSecondary {
            secondarySolved = true
        } else {
            primarySolved = true
        }
        KidsHaptics.shared.cheer()
        MarimbaSoundEngine.shared.playMagicCraft()
        toast(isDualLockRoom
              ? (lang == .en ? "🎉 Mechanism unlocked! Collect your Key Half!" : "🎉 机关解开啦！快收下这半把钥匙！")
              : (lang == .en ? "🎉 Lockbox clicked open! Collect your Room Key!" : "🎉 机关弹开啦！快收下房间钥匙！"), happy: true)
    }

    func stepDial(at idx: Int, delta: Int, isSecondary: Bool, lang: KidsLang) {
        guard !isSolved(isSecondary: isSecondary), idx < dialDigits.count else { return }
        let spec = activeSpec(isSecondary: isSecondary)
        dialDigits[idx] = (dialDigits[idx] + delta + 10) % 10
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if dialDigits == spec.digitCode { markSolved(isSecondary: isSecondary, lang: lang) }
    }

    func stepWordWheel(at idx: Int, delta: Int, isSecondary: Bool, lang: KidsLang) {
        guard !isSolved(isSecondary: isSecondary), idx < wordIndices.count else { return }
        let spec = activeSpec(isSecondary: isSecondary)
        let ringCount = max(1, spec.wordWheels[idx].count)
        wordIndices[idx] = (wordIndices[idx] + delta + ringCount) % ringCount
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if wordIndices == spec.wordTarget { markSolved(isSecondary: isSecondary, lang: lang) }
    }

    func rotatePipe(at idx: Int, isSecondary: Bool, lang: KidsLang) {
        guard !isSolved(isSecondary: isSecondary),
              let ps = activeSpec(isSecondary: isSecondary).pipeSpec,
              idx < pipeRots.count,
              ps.types[idx] != .empty else { return }
        pipeRots[idx] = (pipeRots[idx] + 1) % 4
        let sim = Self.computePoweredPipes(spec: ps, rots: pipeRots)
        pipePowered = sim.powered
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if sim.reachedExit { markSolved(isSecondary: isSecondary, lang: lang) }
    }

    func turnGear(at idx: Int, isSecondary: Bool, lang: KidsLang) {
        guard !isSolved(isSecondary: isSecondary),
              let gs = activeSpec(isSecondary: isSecondary).gearSpec,
              idx < gs.couplings.count else { return }
        for target in gs.couplings[idx] where target < gearPos.count {
            gearPos[target] = (gearPos[target] + 1) % 4
        }
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playCandyBell(index: idx % 5)
        if gearPos.allSatisfy({ $0 == 0 }) { markSolved(isSecondary: isSecondary, lang: lang) }
    }

    func resetGears(isSecondary: Bool) {
        guard !isSolved(isSecondary: isSecondary),
              let gs = activeSpec(isSecondary: isSecondary).gearSpec else { return }
        gearPos = gs.initial
        KidsHaptics.shared.pop()
    }

    func moveMaze(dr: Int, dc: Int, isSecondary: Bool, lang: KidsLang) {
        guard !isSolved(isSecondary: isSecondary),
              let ms = activeSpec(isSecondary: isSecondary).mazeSpec else { return }
        let nr = mazeRow + dr, nc = mazeCol + dc
        guard nr >= 0, nr < ms.size, nc >= 0, nc < ms.size else {
            KidsHaptics.shared.boing(); return
        }
        let flat = nr * ms.size + nc
        if ms.walls.contains(flat) {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            return
        }
        mazeRow = nr
        mazeCol = nc
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playWoodPop()
        if ms.starRow >= 0 && nr == ms.starRow && nc == ms.starCol && !mazeGotStar {
            mazeGotStar = true
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playPickupSparkle()
            toast(lang == .en ? "⭐ Key Star collected! Now reach the 🏁 Exit!" : "⭐ 吃到星星啦！快冲向 🏁 终点！", happy: true)
        }
        if nr == ms.goalRow && nc == ms.goalCol {
            if mazeGotStar {
                markSolved(isSecondary: isSecondary, lang: lang)
            } else {
                KidsHaptics.shared.boing()
                MarimbaSoundEngine.shared.playBoing()
                toast(lang == .en ? "Grab the ⭐ Key Star first before entering 🏁!" : "先吃掉迷宫里的 ⭐ 星星，才能打开 🏁 终点哦！", happy: false)
            }
        }
    }

    func resetMaze(isSecondary: Bool) {
        guard !isSolved(isSecondary: isSecondary),
              let ms = activeSpec(isSecondary: isSecondary).mazeSpec else { return }
        mazeRow = ms.startRow
        mazeCol = ms.startCol
        mazeGotStar = (ms.starRow < 0)
        KidsHaptics.shared.pop()
    }

    func toggleSwitch(_ idx: Int, isSecondary: Bool, lang: KidsLang) {
        guard !isSolved(isSecondary: isSecondary), idx < switchValues.count else { return }
        let spec = activeSpec(isSecondary: isSecondary)
        if spec.switchCoupled {
            for d in -1...1 {
                let j = idx + d
                if j >= 0 && j < switchValues.count { switchValues[j].toggle() }
            }
        } else {
            switchValues[idx].toggle()
        }
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        if switchValues == spec.switchTarget { markSolved(isSecondary: isSecondary, lang: lang) }
    }

    func resetSwitches(isSecondary: Bool) {
        guard !isSolved(isSecondary: isSecondary) else { return }
        switchValues = activeSpec(isSecondary: isSecondary).switchInitial
        KidsHaptics.shared.pop()
    }

    func tapColor(_ c: Int, isSecondary: Bool, lang: KidsLang) {
        guard !isSolved(isSecondary: isSecondary) else { return }
        let target = activeSpec(isSecondary: isSecondary).colorSeq
        MarimbaSoundEngine.shared.playCandyBell(index: c % 5)
        if c == target[colorProgress.count] {
            colorProgress.append(c)
            KidsHaptics.shared.pop()
            if colorProgress == target { markSolved(isSecondary: isSecondary, lang: lang) }
        } else {
            colorProgress = []
            KidsHaptics.shared.boing()
            toast(lang == .en ? "Oops! Double-check the order (watch for 🔄 Reverse twist!) and try again." : "顺序不对哦（注意是不是 🔄 倒序机关！），再试一次吧！", happy: false)
        }
    }

    func currentSumTotal(spec: DoorsPuzzleSpec) -> Int {
        sumSelected.enumerated().reduce(0) { acc, pair in
            acc + (pair.element && pair.offset < spec.sumValues.count ? spec.sumValues[pair.offset] : 0)
        }
    }

    var currentSumCount: Int { sumSelected.filter { $0 }.count }

    func toggleSumPiece(_ idx: Int, isSecondary: Bool, lang: KidsLang) {
        guard !isSolved(isSecondary: isSecondary), idx < sumSelected.count else { return }
        let spec = activeSpec(isSecondary: isSecondary)
        sumSelected[idx].toggle()
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playMarimbaTick()
        let total = currentSumTotal(spec: spec)
        let countOK = (spec.sumExactCount == 0) || (currentSumCount == spec.sumExactCount)
        if total == spec.sumTarget && countOK {
            markSolved(isSecondary: isSecondary, lang: lang)
        }
    }

    func tapNote(_ n: Int, isSecondary: Bool, lang: KidsLang) {
        MarimbaSoundEngine.shared.playCandyBell(index: n % 5)
        guard !isSolved(isSecondary: isSecondary) else { return }
        let target = activeSpec(isSecondary: isSecondary).noteSeq
        if n == target[noteProgress.count] {
            noteProgress.append(n)
            KidsHaptics.shared.pop()
            if noteProgress == target { markSolved(isSecondary: isSecondary, lang: lang) }
        } else {
            noteProgress = []
            KidsHaptics.shared.boing()
            toast(lang == .en ? "Melody slipped! Watch whether it's normal or 🔄 Backwards." : "旋律按错啦！看看是不是 🔄 倒弹机关哦！", happy: false)
        }
    }

    func tapLogicOption(_ idx: Int, isSecondary: Bool, lang: KidsLang) {
        guard !isSolved(isSecondary: isSecondary) else { return }
        let opts = activeSpec(isSecondary: isSecondary).logicOptions
        guard idx < opts.count else { return }
        if !opts[idx].isCorrect {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            toast(lang == .en ? "That one doesn't fit the rule — try another!" : "这个不符合条件哦，换一个试试！", happy: false)
            return
        }
        guard !logicPicked[idx] else { return }
        logicPicked[idx] = true
        KidsHaptics.shared.pop()
        MarimbaSoundEngine.shared.playCandyBell(index: idx % 5)
        if opts.enumerated().allSatisfy({ !$0.element.isCorrect || logicPicked[$0.offset] }) {
            markSolved(isSecondary: isSecondary, lang: lang)
        }
    }

    func cycleMirror(_ row: Int, isSecondary: Bool, lang: KidsLang) {
        guard !isSolved(isSecondary: isSecondary), row < mirrorValues.count else { return }
        let target = activeSpec(isSecondary: isSecondary).mirrorTarget
        mirrorValues[row] = (mirrorValues[row] + 1) % 4
        KidsHaptics.shared.tick()
        MarimbaSoundEngine.shared.playCandyBell(index: mirrorValues[row])
        if mirrorValues == target { markSolved(isSecondary: isSecondary, lang: lang) }
    }

    // MARK: - REWARD COLLECTION & EXIT DOOR

    func collectReward(isSecondary: Bool, lang: KidsLang) {
        guard isSolved(isSecondary: isSecondary) else { return }
        if isDualLockRoom {
            if isSecondary {
                guard !keyHalfATaken else { return }
                keyHalfATaken = true
                selectedPocket = .keyHalfA
                KidsHaptics.shared.cheer()
                MarimbaSoundEngine.shared.playPickupSparkle()
                toast(lang == .en ? "👑 Got Key Half A! Solve the other mechanism for Half B!" : "👑 拿到「主钥匙（上半）」！去解开另一个机关拿下半吧！", happy: true)
            } else {
                guard !keyHalfBTaken else { return }
                keyHalfBTaken = true
                selectedPocket = .keyHalfB
                KidsHaptics.shared.cheer()
                MarimbaSoundEngine.shared.playPickupSparkle()
                toast(lang == .en ? "🗝️ Got Key Half B! Tap ✨ Combine in your Pocket!" : "🗝️ 拿到「主钥匙（下半）」！在口袋点「✨ 拼合」合成主钥匙！", happy: true)
            }
        } else {
            guard !keyCollected else { return }
            keyCollected = true
            selectedPocket = .doorKey
            KidsHaptics.shared.cheer()
            MarimbaSoundEngine.shared.playPickupSparkle()
            toast(lang == .en ? "🔑 Got Room \(currentRoomID) Key! Unlock \(level.template.doorLabel.en)!" : "🔑 拿到第 \(currentRoomID) 关钥匙！快去开「\(level.template.doorLabel.zh)」吧！", happy: true)
        }
    }

    func tryUnlockExitDoor(lang: KidsLang) {
        guard !doorCleared else { return }
        if !hasReadyDoorKey {
            KidsHaptics.shared.boing()
            MarimbaSoundEngine.shared.playBoing()
            let msg = isDualLockRoom
                ? (lang == .en ? "Solve BOTH room mechanisms and Combine Key Half A + Half B first!" : "先解开房间里的两个机关，并把上下两半钥匙拼合吧！")
                : (lang == .en ? "Locked! Solve \(level.template.safeSpotLabel.en) to collect the Room Key." : "门锁着呢！先解开「\(level.template.safeSpotLabel.zh)」拿到钥匙吧。")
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

    // MARK: - PIP 3-STEP PROGRESSIVE HINTS (FOR ALL 14 MECHANICS & 4 FLOWS!)

    func currentHint() -> KidsHintStep {
        let lvl = level
        if isDualLockRoom {
            if !secondarySolved || !keyHalfATaken, let sec = lvl.secondaryPuzzle {
                return KidsHintStep(
                    pipSay: KText("Mechanism A is inside \(lvl.template.clueSpotLabel.en) (\(sec.badge.en))!", "第一个机关藏在「\(lvl.template.clueSpotLabel.zh)」（\(sec.badge.zh)）！"),
                    clue: sec.prompt,
                    answer: sec.answerCheat
                )
            }
            if !primarySolved || !keyHalfBTaken {
                return KidsHintStep(
                    pipSay: KText("Mechanism B is inside \(lvl.template.safeSpotLabel.en) (\(lvl.primaryPuzzle.badge.en))!", "第二个机关藏在「\(lvl.template.safeSpotLabel.zh)」（\(lvl.primaryPuzzle.badge.zh)）！"),
                    clue: lvl.primaryPuzzle.clueText,
                    answer: lvl.primaryPuzzle.answerCheat
                )
            }
            if !masterKeyCrafted {
                return KidsHintStep(
                    pipSay: KText("Snap Key Half A and Key Half B together in your Pocket!", "把口袋里的钥匙上半和下半拼合成完整主钥匙！"),
                    clue: KText("Tap ✨ Combine → tap Key Half A → tap Key Half B.", "点击「✨ 拼合」→ 点上半 → 点下半。"),
                    answer: KText("Combine Key Half A + Key Half B → Master Key!", "拼合上下两半钥匙 → 得到完整主钥匙！")
                )
            }
        } else {
            if needsRoomTool && !toolTaken {
                return KidsHintStep(
                    pipSay: KText("Find the glowing tool in this room first!", "先在房间里拾取闪闪发光的小工具！"),
                    clue: KText("Tap \(lvl.toolEmoji) \(lvl.toolName.en) to pick it up.", "点击「\(lvl.toolEmoji) \(lvl.toolName.zh)」收进口袋里！"),
                    answer: KText("Tap the glowing \(lvl.toolName.en) pin on the room scene.", "直接点击画面里发光的「\(lvl.toolName.zh)」圆标即可。")
                )
            }
            if needsRoomTool && !clueRevealed {
                return KidsHintStep(
                    pipSay: KText("Use \(lvl.toolName.en) on \(lvl.template.clueSpotLabel.en)!", "用「\(lvl.toolName.zh)」查看「\(lvl.template.clueSpotLabel.zh)」！"),
                    clue: KText("Open \(lvl.template.clueSpotLabel.en) and press Use \(lvl.toolName.en).", "点开「\(lvl.template.clueSpotLabel.zh)」点击使用「\(lvl.toolName.zh)」。"),
                    answer: KText("Tap \(lvl.template.clueSpotLabel.en) → Use \(lvl.toolName.en)!", "点击「\(lvl.template.clueSpotLabel.zh)」→ 使用「\(lvl.toolName.zh)」！")
                )
            }
            if !primarySolved {
                return KidsHintStep(
                    pipSay: KText("Crack \(lvl.template.safeSpotLabel.en) (\(lvl.primaryPuzzle.badge.en))!", "解开「\(lvl.template.safeSpotLabel.zh)」（\(lvl.primaryPuzzle.badge.zh)）！"),
                    clue: lvl.primaryPuzzle.clueText,
                    answer: lvl.primaryPuzzle.answerCheat
                )
            }
            if !keyCollected {
                return KidsHintStep(
                    pipSay: KText("Grab the Room Key from the opened lockbox!", "别忘了从打开的机关盒里收下钥匙！"),
                    clue: KText("Open \(lvl.template.safeSpotLabel.en) and tap Collect Key.", "打开「\(lvl.template.safeSpotLabel.zh)」点击拿取钥匙。"),
                    answer: KText("Tap \(lvl.template.safeSpotLabel.en) → Collect Room \(lvl.id) Key!", "点开「\(lvl.template.safeSpotLabel.zh)」→ 拿取第 \(lvl.id) 关钥匙！")
                )
            }
        }
        return KidsHintStep(
            pipSay: KText("Key ready — unlock \(lvl.template.doorLabel.en) to escape!", "钥匙就绪啦，快去打开「\(lvl.template.doorLabel.zh)」通关！"),
            clue: KText("Tap \(lvl.template.doorLabel.en) and press Unlock Door!", "点击「\(lvl.template.doorLabel.zh)」并按下开门按钮！"),
            answer: KText("Tap \(lvl.template.doorLabel.en) → Unlock Door → Room \(min(100, lvl.id + 1))!", "点击「\(lvl.template.doorLabel.zh)」→ 打开大门进入下一关！")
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
