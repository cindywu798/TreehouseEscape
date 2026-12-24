import SwiftUI

// MARK: - 100 ROOMS CHAPTER & STAGE PICKER MAP

struct HundredDoorsMapView: View {
    @EnvironmentObject var store: TreehouseStore
    @EnvironmentObject var doors: HundredDoorsStore

    var body: some View {
        GeometryReader { geo in
            let colsCount = geo.size.width > 940 ? 5 : (geo.size.width > 620 ? 3 : 2)
            let columns = Array(repeating: GridItem(.flexible(), spacing: 12, alignment: .top), count: colsCount)
            let ch = doors.selectedChapter
            let accent = StorybookTheme.hex(HundredDoorsCatalog.chapterAccents[ch])
            let startRoom = ch * 10 + 1
            let chapterRooms = Array(startRoom...(startRoom + 9))
            let nextRoom = min(100, doors.highestUnlocked)
            let chDiff = HundredDoorsCatalog.level(startRoom).difficulty

            ZStack {
                StorybookTheme.creamCanvas.ignoresSafeArea()

                VStack(spacing: 11) {
                    // Header
                    HStack(spacing: 10) {
                        Button {
                            store.route = .title
                            KidsHaptics.shared.pop()
                        } label: {
                            Label(store.t("Home", "首页"), systemImage: "chevron.left")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                                .padding(.horizontal, 13)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(Color.white))
                                .overlay(Capsule().strokeBorder(StorybookTheme.honeyGold, lineWidth: 2))
                        }

                        Spacer()

                        VStack(spacing: 2) {
                            HStack(spacing: 6) {
                                Text(store.t("🚪 100 ROOMS · \(doors.clearedRooms.count)/100 CLEARED", "🚪 百门密室 · 已通关 \(doors.clearedRooms.count)/100 关"))
                                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                                    .foregroundColor(StorybookTheme.sunnyOrange)
                                Text(store.t(chDiff.label))
                                    .font(.system(size: 10.5, weight: .black, design: .rounded))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(Capsule().fill(StorybookTheme.hex(chDiff.badgeHex)))
                            }
                            Text(store.t(HundredDoorsCatalog.chapterTitles[ch]))
                                .font(.system(size: 18.5, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                                .lineLimit(1)
                        }

                        Spacer()

                        Button {
                            doors.toggleFreePlay()
                        } label: {
                            Text(doors.freePlayUnlockAll ? store.t("🔓 All 100 Open", "🔓 100关全开") : store.t("🔒 Sequential", "🔒 逐关解锁"))
                                .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                                .foregroundColor(doors.freePlayUnlockAll ? .white : StorybookTheme.cocoaInk)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(doors.freePlayUnlockAll ? StorybookTheme.leafGreen : Color.white))
                                .overlay(Capsule().strokeBorder(doors.freePlayUnlockAll ? StorybookTheme.leafGreen : StorybookTheme.honeyGold, lineWidth: 2))
                        }

                        Button {
                            store.toggleLang()
                        } label: {
                            Text(store.lang.shortLabel)
                                .font(.system(size: 13.5, weight: .bold, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(Color.white))
                                .overlay(Capsule().strokeBorder(StorybookTheme.honeyGold, lineWidth: 2))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)

                    // Quick Resume Bar + 10 Chapter Tabs
                    HStack(spacing: 12) {
                        Button {
                            doors.startRoom(nextRoom)
                            store.route = .doorsPlaying(nextRoom)
                        } label: {
                            HStack(spacing: 6) {
                                Text("🚪")
                                Text(store.t("Play Room \(String(format: "%02d", nextRoom))!", "进入第 \(String(format: "%02d", nextRoom)) 关！"))
                            }
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(0..<10, id: \.self) { idx in
                                    let isSel = doors.selectedChapter == idx
                                    let chAccent = StorybookTheme.hex(HundredDoorsCatalog.chapterAccents[idx])
                                    let lo = idx * 10 + 1
                                    let hi = lo + 9
                                    let clearedInCh = (lo...hi).filter { doors.clearedRooms.contains($0) }.count
                                    Button {
                                        doors.selectedChapter = idx
                                        KidsHaptics.shared.pop()
                                    } label: {
                                        VStack(spacing: 1) {
                                            Text("\(lo)–\(hi)")
                                                .font(.system(size: 13, weight: .black, design: .rounded))
                                            Text("\(clearedInCh)/10")
                                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                                .opacity(0.9)
                                        }
                                        .foregroundColor(isSel ? .white : StorybookTheme.cocoaInk)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(RoundedRectangle(cornerRadius: 12).fill(isSel ? chAccent : Color.white))
                                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(chAccent.opacity(0.65), lineWidth: 2))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    }
                    .padding(.horizontal, 20)

                    // 10 Completely Unique Rooms Grid for Selected Chapter
                    ScrollView(showsIndicators: false) {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(chapterRooms, id: \.self) { rid in
                                doorStageCard(HundredDoorsCatalog.level(rid), accent: accent)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 6)
                    }
                }
            }
        }
    }

    private func doorStageCard(_ lvl: DoorsLevelDef, accent: Color) -> some View {
        let unlocked = doors.isRoomUnlocked(lvl.id)
        let cleared = doors.clearedRooms.contains(lvl.id)
        let stars = doors.starsByRoom[lvl.id] ?? 0
        let cardAccent = lvl.isBoss ? StorybookTheme.honeyGold : accent
        let mechLabel: KText = lvl.isBoss
            ? KText("👑 2-Lock Boss", "👑 双机关 Boss")
            : (lvl.flow == .dualLockCraft ? KText("⚔️ 2-Lock Vault", "⚔️ 双锁密室") : lvl.primaryPuzzle.badge)

        return Button {
            guard unlocked else {
                KidsHaptics.shared.boing()
                MarimbaSoundEngine.shared.playBoing()
                return
            }
            doors.startRoom(lvl.id)
            store.route = .doorsPlaying(lvl.id)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                ZStack(alignment: .topLeading) {
                    Image(lvl.template.imageName)
                        .resizable()
                        .aspectRatio(16.0 / 9.0, contentMode: .fill)
                        .overlay(
                            Group {
                                if !lvl.tintHex.isEmpty {
                                    StorybookTheme.hex(lvl.tintHex).opacity(lvl.tintOpacity)
                                }
                            }
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .opacity(unlocked ? 1.0 : 0.45)

                    HStack {
                        Text(lvl.isBoss ? "👑 BOSS \(lvl.id)" : store.t("DOOR \(String(format: "%02d", lvl.id))", "第 \(String(format: "%02d", lvl.id)) 门"))
                            .font(.system(size: 10.5, weight: .black, design: .rounded))
                            .foregroundColor(lvl.isBoss ? StorybookTheme.cocoaInk : .white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(cardAccent))
                        Spacer()
                        if cleared {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 16))
                                .foregroundColor(StorybookTheme.leafGreen)
                                .background(Circle().fill(Color.white).padding(2))
                        } else if !unlocked {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.white)
                                .padding(5)
                                .background(Circle().fill(Color.black.opacity(0.55)))
                        }
                    }
                    .padding(6)
                }

                Text(store.t(lvl.template.roomType))
                    .font(.system(size: 13.5, weight: .black, design: .rounded))
                    .foregroundColor(StorybookTheme.cocoaInk)
                    .lineLimit(1)

                HStack(spacing: 4) {
                    if cleared {
                        ForEach(1...3, id: \.self) { i in
                            Image(systemName: i <= stars ? "star.fill" : "star")
                                .font(.system(size: 10.5))
                                .foregroundColor(StorybookTheme.honeyGold)
                        }
                    } else {
                        Text(store.t(mechLabel))
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .foregroundColor(unlocked ? cardAccent : StorybookTheme.softCocoa)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 2)
                    Text(String(repeating: "★", count: lvl.difficulty.rawValue))
                        .font(.system(size: 9.5, weight: .black))
                        .foregroundColor(StorybookTheme.hex(lvl.difficulty.badgeHex))
                }
            }
            .padding(9)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(cleared ? StorybookTheme.leafGreen : cardAccent.opacity(unlocked ? 0.65 : 0.25), lineWidth: cleared ? 2.5 : 2))
            .shadow(color: Color.black.opacity(0.06), radius: 6, y: 3)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - SINGLE-SCREEN 100 ROOMS PLAY VIEW

struct HundredDoorsPlayView: View {
    @EnvironmentObject var store: TreehouseStore
    @EnvironmentObject var doors: HundredDoorsStore
    @State private var pulse = false

    var body: some View {
        let lvl = doors.level
        let accent = StorybookTheme.hex(lvl.accentHex)

        ZStack {
            StorybookTheme.creamCanvas.ignoresSafeArea()

            VStack(spacing: 6) {
                // Top HUD
                HStack(spacing: 8) {
                    Button {
                        doors.closeModal()
                        store.route = .doorsMap
                        KidsHaptics.shared.pop()
                    } label: {
                        Label(store.t("100 Rooms", "百门地图"), systemImage: "square.grid.2x2.fill")
                            .font(.system(size: 13.5, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.cocoaInk)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(Color.white))
                            .overlay(Capsule().strokeBorder(StorybookTheme.honeyGold, lineWidth: 2))
                    }

                    HStack(spacing: 6) {
                        Text(lvl.isBoss ? "👑" : "🚪")
                        Text(store.t(lvl.roomTitle))
                            .font(.system(size: 14, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(accent))

                    Text(store.t(lvl.difficulty.label))
                        .font(.system(size: 11.5, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(StorybookTheme.hex(lvl.difficulty.badgeHex)))

                    Spacer()

                    Button {
                        doors.triggerScan()
                    } label: {
                        HStack(spacing: 4) {
                            Text("✨")
                            Text(store.t("Scan", "找点"))
                        }
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.cocoaInk)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(Color.white))
                        .overlay(Capsule().strokeBorder(StorybookTheme.honeyGold, lineWidth: 2))
                    }

                    Button {
                        doors.hintStep = 1
                        doors.recordHint()
                        doors.openModal(.hintSheet)
                    } label: {
                        HStack(spacing: 4) {
                            Text("💡")
                            Text(store.t("Hint", "提示"))
                        }
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(StorybookTheme.sunnyOrange))
                    }

                    Button {
                        store.toggleLang()
                    } label: {
                        Text(store.lang.shortLabel)
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.cocoaInk)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(Color.white))
                            .overlay(Capsule().strokeBorder(StorybookTheme.honeyGold, lineWidth: 2))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)

                // Interactive Single-Screen 16:9 Room Viewport
                GeometryReader { outer in
                    let targetAspect: CGFloat = 16.0 / 9.0
                    let fitW = min(outer.size.width, outer.size.height * targetAspect)
                    let fitH = fitW / targetAspect

                    ZStack {
                        ZStack {
                            Image(lvl.template.imageName)
                                .resizable()
                                .scaledToFill()
                                .frame(width: fitW, height: fitH)
                                .clipped()

                            if !lvl.tintHex.isEmpty {
                                StorybookTheme.hex(lvl.tintHex)
                                    .opacity(lvl.tintOpacity)
                                    .allowsHitTesting(false)
                            }

                            // 1. Clue Spot OR Mechanism A (in Dual-Lock / Boss rooms)
                            spotButton(
                                label: spotALabel(lvl),
                                solved: doors.isDualLockRoom ? doors.keyHalfATaken : doors.clueRevealed,
                                rect: lvl.template.clueRect,
                                w: fitW, h: fitH
                            ) { doors.openModal(.clueSpot) }

                            // 2. Primary Mechanism / Safe Spot (Mechanism B in Dual-Lock / Boss rooms)
                            spotButton(
                                label: spotBLabel(lvl),
                                solved: doors.isDualLockRoom ? doors.keyHalfBTaken : doors.keyCollected,
                                rect: lvl.template.safeRect,
                                w: fitW, h: fitH
                            ) { doors.openModal(.safePuzzle) }

                            // 3. Locked Exit Door
                            spotButton(
                                label: doors.hasReadyDoorKey
                                    ? KText("\(lvl.template.doorLabel.en) (Key Ready!)", "\(lvl.template.doorLabel.zh)（可开门！）")
                                    : lvl.template.doorLabel,
                                solved: doors.doorCleared,
                                rect: lvl.template.doorRect,
                                w: fitW, h: fitH
                            ) { doors.openModal(.exitDoor) }

                            // 4. Hidden Tool Pickup Pin (ONLY in toolClueSafe & clueSynthesis rooms!)
                            if doors.needsRoomTool && !doors.toolTaken {
                                Button {
                                    doors.pickupTool(lang: store.lang)
                                } label: {
                                    VStack(spacing: 3) {
                                        ZStack {
                                            Circle()
                                                .fill(StorybookTheme.honeyGold.opacity(pulse ? 0.45 : 0.2))
                                                .frame(width: 50, height: 50)
                                            Circle()
                                                .fill(Color.white.opacity(0.95))
                                                .overlay(Circle().strokeBorder(StorybookTheme.sunnyOrange, lineWidth: 2.5))
                                                .frame(width: 38, height: 38)
                                                .overlay(Text(lvl.toolEmoji).font(.system(size: 19)))
                                        }
                                        Text(store.t(lvl.toolName))
                                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                                            .foregroundColor(StorybookTheme.cocoaInk)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 3)
                                            .background(Capsule().fill(Color.white.opacity(0.95)))
                                            .shadow(color: .black.opacity(0.16), radius: 4, y: 2)
                                    }
                                }
                                .buttonStyle(.plain)
                                .position(x: fitW * lvl.template.toolPos.x, y: fitH * lvl.template.toolPos.y)
                            }
                        }
                        .frame(width: fitW, height: fitH)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.woodBorder.opacity(0.45), lineWidth: 2))
                        .shadow(color: Color.black.opacity(0.14), radius: 12, y: 4)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 1.7).repeatForever(autoreverses: true)) { pulse = true }
                    }
                }
                .padding(.horizontal, 10)

                // Compact Bottom Pocket Bar
                pocketBar
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
            }

            // Toast Banner
            if let toast = doors.toastMsg {
                VStack {
                    Text(toast)
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(doors.toastHappy ? StorybookTheme.leafGreen : StorybookTheme.cocoaInk))
                        .shadow(color: .black.opacity(0.22), radius: 8, y: 4)
                        .padding(.top, 54)
                    Spacer()
                }
                .allowsHitTesting(false)
                .transition(.move(edge: .top).combined(with: .opacity))
            }

            // Zero-Scroll Modal Overlay
            if let modal = doors.activeModal {
                HundredDoorsModalOverlay(modal: modal)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }

            // Room Cleared Celebration Overlay
            if doors.doorCleared {
                doorClearedOverlay
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
            }
        }
    }

    private func spotALabel(_ lvl: DoorsLevelDef) -> KText {
        if let sec = lvl.secondaryPuzzle {
            return KText("\(sec.badge.en) · \(lvl.template.clueSpotLabel.en)", "\(sec.badge.zh) · \(lvl.template.clueSpotLabel.zh)")
        }
        if lvl.flow == .directMechanism {
            return KText("📘 \(lvl.template.clueSpotLabel.en) Guide", "📘 \(lvl.template.clueSpotLabel.zh)说明")
        }
        return lvl.template.clueSpotLabel
    }

    private func spotBLabel(_ lvl: DoorsLevelDef) -> KText {
        if doors.primarySolved {
            return KText("\(lvl.template.safeSpotLabel.en) (Open)", "\(lvl.template.safeSpotLabel.zh)（已开）")
        }
        return KText("\(lvl.primaryPuzzle.badge.en) · \(lvl.template.safeSpotLabel.en)", "\(lvl.primaryPuzzle.badge.zh) · \(lvl.template.safeSpotLabel.zh)")
    }

    private func spotButton(label: KText, solved: Bool, rect: DoorsHotspotRect, w: CGFloat, h: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(doors.sparkleScan ? StorybookTheme.honeyGold.opacity(0.24) : Color.white.opacity(0.01))
                    .overlay(
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .strokeBorder(
                                doors.sparkleScan ? StorybookTheme.sunnyOrange : (solved ? StorybookTheme.leafGreen.opacity(0.7) : Color.white.opacity(0.38)),
                                style: StrokeStyle(lineWidth: doors.sparkleScan ? 3 : 1.5, dash: doors.sparkleScan ? [] : [6, 5])
                            )
                    )
                    .frame(width: w * rect.rw, height: h * rect.rh)

                HStack(spacing: 4) {
                    if solved {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 11))
                            .foregroundColor(StorybookTheme.leafGreen)
                    } else {
                        Circle().fill(StorybookTheme.honeyGold).frame(width: 7, height: 7)
                    }
                    Text(store.t(label))
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundColor(StorybookTheme.cocoaInk)
                        .lineLimit(1)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(
                    Capsule().fill(Color.white.opacity(0.95))
                        .overlay(Capsule().strokeBorder(solved ? StorybookTheme.leafGreen : StorybookTheme.honeyGold, lineWidth: 1.5))
                        .shadow(color: .black.opacity(0.18), radius: 5, y: 2)
                )
                .padding(.bottom, 5)
            }
        }
        .buttonStyle(.plain)
        .position(x: w * rect.x, y: h * rect.y)
    }

    private var pocketBar: some View {
        let lvl = doors.level
        return HStack(spacing: 10) {
            Text("🎒 " + store.t("Pocket", "口袋"))
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)

            if !doors.isDualLockRoom && doors.clueRevealed {
                Button {
                    doors.openModal(.clueSpot)
                } label: {
                    HStack(spacing: 4) {
                        Text("📋")
                        Text(store.t(lvl.primaryPuzzle.clueText))
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundColor(StorybookTheme.cocoaInk)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: 11).fill(StorybookTheme.honeyGold.opacity(0.28)))
                    .overlay(RoundedRectangle(cornerRadius: 11).strokeBorder(StorybookTheme.honeyGold, lineWidth: 1.8))
                }
                .buttonStyle(.plain)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    if doors.pocketItems.isEmpty {
                        Text(emptyPocketHint(lvl))
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.softCocoa)
                    } else {
                        ForEach(doors.pocketItems) { item in
                            pocketChip(item)
                        }
                    }
                }
            }

            if doors.pocketItems.count >= 2 {
                Button {
                    doors.toggleCombine(lang: store.lang)
                } label: {
                    Text(doors.combineMode ? store.t("✨ Combining…", "✨ 拼合中…") : store.t("✨ Combine", "✨ 拼合"))
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundColor(doors.combineMode ? .white : StorybookTheme.cocoaInk)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(doors.combineMode ? StorybookTheme.grapePurple : StorybookTheme.honeyGold))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.honeyGold.opacity(0.65), lineWidth: 2))
        .shadow(color: .black.opacity(0.06), radius: 6, y: 2)
    }

    private func emptyPocketHint(_ lvl: DoorsLevelDef) -> String {
        if doors.isDualLockRoom {
            return store.t("Solve BOTH room mechanisms to earn Key Half A & Half B!", "解开房间里的两个机关，集齐上下两半主钥匙！")
        }
        if lvl.flow == .directMechanism {
            return store.t("Direct Mechanism Room — tap \(lvl.template.safeSpotLabel.en) to solve!", "直觉机关房 — 直接点击「\(lvl.template.safeSpotLabel.zh)」开始挑战！")
        }
        return doors.clueRevealed
            ? store.t("Solve \(lvl.template.safeSpotLabel.en) for your Key!", "解开「\(lvl.template.safeSpotLabel.zh)」拿到房间钥匙！")
            : store.t("Tap the glowing tool in the room!", "点击房间里发光的小工具！")
    }

    private func pocketChip(_ item: DoorsPocketItem) -> some View {
        let isSel = doors.selectedPocket == item
        let info = pocketLabel(item)
        return Button {
            doors.tapPocket(item, lang: store.lang)
        } label: {
            HStack(spacing: 5) {
                Text(info.0).font(.system(size: 16))
                Text(store.t(info.1))
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.cocoaInk)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(RoundedRectangle(cornerRadius: 11).fill(isSel ? StorybookTheme.honeyGold.opacity(0.45) : StorybookTheme.creamCanvas))
            .overlay(RoundedRectangle(cornerRadius: 11).strokeBorder(isSel ? StorybookTheme.sunnyOrange : StorybookTheme.woodBorder.opacity(0.45), lineWidth: isSel ? 2.5 : 1.2))
        }
        .buttonStyle(.plain)
    }

    private func pocketLabel(_ item: DoorsPocketItem) -> (String, KText) {
        switch item {
        case .tool:     return (doors.level.toolEmoji, doors.level.toolName)
        case .keyHalfA: return ("👑", KText("Key Half A", "主钥匙（上半）"))
        case .keyHalfB: return ("🗝️", KText("Key Half B", "主钥匙（下半）"))
        case .doorKey:
            return doors.isDualLockRoom
                ? ("🔑", KText("Golden Master Key", "黄金完整主钥匙"))
                : ("🔑", KText("Room \(doors.currentRoomID) Key", "第 \(doors.currentRoomID) 关钥匙"))
        }
    }

    private var doorClearedOverlay: some View {
        let id = doors.currentRoomID
        let stars = doors.hintsUsed == 0 ? 3 : (doors.hintsUsed <= 2 ? 2 : 1)
        let isFinal100 = id >= 100

        return ZStack {
            Color.black.opacity(0.54).ignoresSafeArea()

            VStack(spacing: 14) {
                Text(isFinal100 ? "🏆" : (doors.level.isBoss ? "👑" : "🎉"))
                    .font(.system(size: 54))

                Text(isFinal100
                     ? store.t("ALL 100 ROOMS ESCAPED!", "恭喜通关全部 100 关！")
                     : store.t("ROOM \(String(format: "%02d", id)) CLEARED!", "第 \(String(format: "%02d", id)) 关逃脱成功！"))
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(StorybookTheme.cocoaInk)

                HStack(spacing: 6) {
                    ForEach(1...3, id: \.self) { i in
                        Image(systemName: i <= stars ? "star.fill" : "star")
                            .font(.system(size: 26))
                            .foregroundColor(StorybookTheme.honeyGold)
                    }
                }

                Text(isFinal100
                     ? store.t("Incredible! You conquered all 100 rooms from Easy Explorer to Grandmaster Clocktower!", "太了不起了！你从第 1 关入门级一路通关至第 100 关大师级钟楼城堡，真正的百门逃脱大师！")
                     : store.t("Click! The door swings open — Room \(String(format: "%02d", id + 1)) awaits with a brand-new room & puzzle!", "咔哒！大门敞开啦——第 \(String(format: "%02d", id + 1)) 关带着全新实景房与机关等你挑战！"))
                    .font(.system(size: 14.5, weight: .semibold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)

                HStack(spacing: 12) {
                    Button {
                        doors.doorCleared = false
                        store.route = .doorsMap
                    } label: {
                        Text(store.t("100 Map", "百门地图"))
                    }
                    .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.creamCanvas, fg: StorybookTheme.cocoaInk))

                    if !isFinal100 {
                        Button {
                            let next = id + 1
                            doors.startRoom(next)
                            store.route = .doorsPlaying(next)
                        } label: {
                            Text(store.t("Next Room (\(String(format: "%02d", id + 1))) →", "下一关（第 \(String(format: "%02d", id + 1)) 关）→"))
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                    }
                }
                .padding(.top, 4)
            }
            .padding(26)
            .frame(maxWidth: 460)
            .background(RoundedRectangle(cornerRadius: 26).fill(Color.white))
            .overlay(RoundedRectangle(cornerRadius: 26).strokeBorder(StorybookTheme.honeyGold, lineWidth: 4))
            .shadow(color: .black.opacity(0.28), radius: 22, y: 10)
            .padding(20)
        }
    }
}

// MARK: - ZERO-SCROLL 100-ROOMS MODAL OVERLAY (ALL 13 TACTILE MECHANICS!)

struct HundredDoorsModalOverlay: View {
    @EnvironmentObject var store: TreehouseStore
    @EnvironmentObject var doors: HundredDoorsStore
    let modal: DoorsModalKind

    var body: some View {
        let lvl = doors.level
        GeometryReader { geo in
            ZStack {
                Color.black.opacity(0.48)
                    .ignoresSafeArea()
                    .onTapGesture { doors.closeModal() }

                VStack(spacing: 0) {
                    // Header
                    HStack(spacing: 10) {
                        Text(modalTitle)
                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                            .foregroundColor(StorybookTheme.cocoaInk)
                            .lineLimit(1)
                        Spacer()
                        Button {
                            doors.closeModal()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 26))
                                .foregroundColor(StorybookTheme.berryPink)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(StorybookTheme.creamCanvas)

                    Divider()

                    ViewThatFits(in: .vertical) {
                        modalBody
                            .padding(.horizontal, 18)
                            .padding(.vertical, 13)
                            .frame(maxWidth: .infinity)
                        ScrollView(showsIndicators: false) {
                            modalBody
                                .padding(.horizontal, 18)
                                .padding(.vertical, 13)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .background(Color.white)

                    // Inline Pocket Strip
                    if modal != .hintSheet && !doors.pocketItems.isEmpty {
                        Divider()
                        HStack(spacing: 8) {
                            Text("🎒")
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 7) {
                                    ForEach(doors.pocketItems) { item in
                                        let isSel = doors.selectedPocket == item
                                        let label = inlineLabel(item, lvl: lvl)
                                        Button {
                                            doors.tapPocket(item, lang: store.lang)
                                        } label: {
                                            HStack(spacing: 4) {
                                                Text(label.0)
                                                Text(store.t(label.1))
                                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                                    .foregroundColor(StorybookTheme.cocoaInk)
                                            }
                                            .padding(.horizontal, 9)
                                            .padding(.vertical, 5)
                                            .background(RoundedRectangle(cornerRadius: 10).fill(isSel ? StorybookTheme.honeyGold.opacity(0.45) : Color.white))
                                            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(isSel ? StorybookTheme.sunnyOrange : StorybookTheme.woodBorder.opacity(0.45), lineWidth: isSel ? 2.2 : 1.2))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                            if doors.pocketItems.count >= 2 {
                                Button {
                                    doors.toggleCombine(lang: store.lang)
                                } label: {
                                    Text(doors.combineMode ? store.t("✨ Combining…", "✨ 拼合中…") : store.t("✨ Combine", "✨ 拼合"))
                                        .font(.system(size: 11.5, weight: .heavy, design: .rounded))
                                        .foregroundColor(doors.combineMode ? .white : StorybookTheme.cocoaInk)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(Capsule().fill(doors.combineMode ? StorybookTheme.grapePurple : StorybookTheme.honeyGold))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(StorybookTheme.creamCanvas)
                    }
                }
                .frame(maxWidth: 650, maxHeight: min(660, max(420, geo.size.height - 26)))
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(StorybookTheme.honeyGold, lineWidth: 4))
                .shadow(color: .black.opacity(0.28), radius: 22, y: 10)
                .padding(13)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var modalTitle: String {
        let lvl = doors.level
        switch modal {
        case .clueSpot:
            if let sec = lvl.secondaryPuzzle {
                return "\(store.t(sec.badge)) · \(store.t(lvl.template.clueSpotLabel))"
            }
            return store.t(lvl.template.clueSpotLabel)
        case .safePuzzle:
            return "\(store.t(lvl.primaryPuzzle.badge)) · \(store.t(lvl.template.safeSpotLabel))"
        case .exitDoor:
            return store.t(lvl.template.doorLabel)
        case .hintSheet:
            return "🐿️ " + store.t("Pip's 100-Rooms Hint", "皮普百门闯关提示")
        }
    }

    private func inlineLabel(_ item: DoorsPocketItem, lvl: DoorsLevelDef) -> (String, KText) {
        switch item {
        case .tool:     return (lvl.toolEmoji, lvl.toolName)
        case .keyHalfA: return ("👑", KText("Key Half A", "主钥匙（上半）"))
        case .keyHalfB: return ("🗝️", KText("Key Half B", "主钥匙（下半）"))
        case .doorKey:  return ("🔑", doors.isDualLockRoom ? KText("Master Key", "完整主钥匙") : KText("Room Key", "房间钥匙"))
        }
    }

    @ViewBuilder
    private var modalBody: some View {
        switch modal {
        case .clueSpot:
            if let sec = doors.level.secondaryPuzzle {
                puzzleBody(spec: sec, isSecondary: true)
            } else {
                clueSpotBody
            }
        case .safePuzzle:
            puzzleBody(spec: doors.level.primaryPuzzle, isSecondary: false)
        case .exitDoor:
            exitDoorBody
        case .hintSheet:
            hintSheetBody
        }
    }

    private var clueSpotBody: some View {
        let lvl = doors.level
        let accent = StorybookTheme.hex(lvl.accentHex)
        return VStack(spacing: 12) {
            if doors.clueRevealed || !doors.needsRoomTool {
                VStack(spacing: 8) {
                    Text(store.t(lvl.primaryPuzzle.badge))
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(accent))
                    Text(store.t(lvl.primaryPuzzle.clueText))
                        .font(.system(size: 17.5, weight: .black, design: .rounded))
                        .foregroundColor(StorybookTheme.cocoaInk)
                        .multilineTextAlignment(.center)
                    Text(store.t(lvl.primaryPuzzle.prompt))
                        .font(.system(size: 13.5, weight: .bold, design: .rounded))
                        .foregroundColor(accent)
                        .multilineTextAlignment(.center)
                }
                .padding(16)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen, lineWidth: 2.2))

                Text(store.t("✅ Clue ready! Now crack \(lvl.template.safeSpotLabel.en)!", "✅ 线索已就绪！快去破解「\(lvl.template.safeSpotLabel.zh)」吧！"))
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .multilineTextAlignment(.center)
            } else {
                RoundedRectangle(cornerRadius: 16)
                    .fill(StorybookTheme.creamCanvas)
                    .frame(height: 82)
                    .overlay(Text("✨  ❓  ✨").font(.system(size: 34)))

                Text(store.t(
                    "A secret riddle is hidden here! Find \(lvl.toolEmoji) \(lvl.toolName.en) in the room and use it here.",
                    "这里藏着一条秘密线索！先在房间里拿到「\(lvl.toolEmoji) \(lvl.toolName.zh)」再来这里查看吧。"
                ))
                .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)
                .multilineTextAlignment(.center)

                Button(store.t("\(lvl.toolEmoji) Use \(lvl.toolName.en)!", "\(lvl.toolEmoji) 使用「\(lvl.toolName.zh)」！")) {
                    doors.useToolOnClueSpot(lang: store.lang)
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: accent, fg: .white))
            }
        }
    }

    @ViewBuilder
    private func puzzleBody(spec: DoorsPuzzleSpec, isSecondary: Bool) -> some View {
        let lvl = doors.level
        let accent = StorybookTheme.hex(lvl.accentHex)
        let solved = isSecondary ? doors.secondarySolved : doors.primarySolved
        let alreadyTaken = doors.isDualLockRoom
            ? (isSecondary ? doors.keyHalfATaken : doors.keyHalfBTaken)
            : doors.keyCollected

        VStack(spacing: 10) {
            // Top-pinned Collect Banner whenever solved so Collect NEVER requires scrolling!
            if solved {
                HStack(spacing: 12) {
                    Text(doors.isDualLockRoom ? (isSecondary ? "👑" : "🗝️") : "🔑").font(.system(size: 28))
                    if !alreadyTaken {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(store.t("🎉 Mechanism Unlocked!", "🎉 机关弹开啦！"))
                                .font(.system(size: 13.5, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.leafGreen)
                            Button(doors.isDualLockRoom
                                   ? (isSecondary ? store.t("Collect Key Half A!", "拿取主钥匙（上半）！") : store.t("Collect Key Half B!", "拿取主钥匙（下半）！"))
                                   : store.t("Collect Room \(lvl.id) Key!", "拿取第 \(lvl.id) 关钥匙！")) {
                                doors.collectReward(isSecondary: isSecondary, lang: store.lang)
                            }
                            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                        }
                        Spacer(minLength: 0)
                    } else {
                        Text(doors.isDualLockRoom
                             ? store.t("✅ Key Half collected! Solve the other mechanism & tap ✨ Combine below.", "✅ 已收下这半把钥匙！集齐两半后在下方点✨拼合即可。")
                             : store.t("✅ Room \(lvl.id) Key collected! Go unlock \(lvl.template.doorLabel.en)!", "✅ 已收下第 \(lvl.id) 关钥匙！快去打开「\(lvl.template.doorLabel.zh)」吧！"))
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(10)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 15).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 15).strokeBorder(StorybookTheme.leafGreen, lineWidth: 2))
            } else {
                Text(store.t(spec.prompt))
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundColor(StorybookTheme.cocoaInk)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: 12).fill(StorybookTheme.honeyGold.opacity(0.22)))
            }

            switch spec.kind {
            case .digitLock, .algebraLock, .sequenceLock:
                digitAndEquationView(spec: spec, isSecondary: isSecondary, solved: solved, accent: accent)
            case .wordLock:
                wordLockView(spec: spec, isSecondary: isSecondary, solved: solved, accent: accent)
            case .pipeConnect:
                if let ps = spec.pipeSpec {
                    pipeGridView(spec: ps, isSecondary: isSecondary, solved: solved)
                }
            case .gearSync:
                if let gs = spec.gearSpec {
                    gearSyncView(spec: gs, isSecondary: isSecondary, solved: solved, accent: accent)
                }
            case .mazeGrid:
                if let ms = spec.mazeSpec {
                    mazeGridView(spec: ms, isSecondary: isSecondary, solved: solved, accent: accent)
                }
            case .lightsOut:
                lightsOutView(spec: spec, isSecondary: isSecondary, solved: solved)
            case .colorSequence:
                colorSequenceView(spec: spec, isSecondary: isSecondary, solved: solved)
            case .targetSum:
                targetSumView(spec: spec, isSecondary: isSecondary, solved: solved, accent: accent)
            case .musicNotes:
                musicNotesView(spec: spec, isSecondary: isSecondary, solved: solved)
            case .logicPick:
                logicPickView(spec: spec, isSecondary: isSecondary, solved: solved, accent: accent)
            case .mirrorGrid:
                mirrorGridView(spec: spec, isSecondary: isSecondary, solved: solved)
            }
        }
    }

    // 1-3. Digit / Visual Algebra / Number Sequence Lock
    private func digitAndEquationView(spec: DoorsPuzzleSpec, isSecondary: Bool, solved: Bool, accent: Color) -> some View {
        VStack(spacing: 10) {
            if solved {
                HStack(spacing: 8) {
                    Image(systemName: "lock.open.fill").foregroundColor(.white)
                    Text(doors.dialDigits.map(String.init).joined(separator: " · "))
                        .font(.system(size: 19, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Text(store.t("Unlocked!", "已解锁！"))
                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                        .foregroundColor(.white.opacity(0.95))
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .background(Capsule().fill(StorybookTheme.leafGreen))
            } else {
                if !spec.equations.isEmpty {
                    let showEqs = doors.isDualLockRoom || doors.clueRevealed || !doors.needsRoomTool
                    if showEqs {
                        VStack(spacing: 5) {
                            ForEach(spec.equations, id: \.self) { eq in
                                Text(eq)
                                    .font(.system(size: 15, weight: .black, design: .rounded))
                                    .foregroundColor(StorybookTheme.cocoaInk)
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: 13).fill(StorybookTheme.creamCanvas))
                        .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(accent.opacity(0.5), lineWidth: 1.5))
                    } else {
                        Text(store.t("🔎 Use your tool on \(doors.level.template.clueSpotLabel.en) first to reveal the equations!", "🔎 先用工具查看「\(doors.level.template.clueSpotLabel.zh)」揭晓算式线索！"))
                            .font(.system(size: 12.5, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.sunnyOrange)
                            .multilineTextAlignment(.center)
                    }
                }

                HStack(spacing: 12) {
                    ForEach(0..<doors.dialDigits.count, id: \.self) { idx in
                        VStack(spacing: 4) {
                            Button {
                                doors.stepDial(at: idx, delta: 1, isSecondary: isSecondary, lang: store.lang)
                            } label: {
                                Image(systemName: "chevron.up")
                                    .font(.system(size: 14, weight: .black))
                                    .foregroundColor(.white)
                                    .frame(width: 52, height: 30)
                                    .background(RoundedRectangle(cornerRadius: 9).fill(accent))
                            }
                            .buttonStyle(.plain)

                            Text("\(doors.dialDigits[idx])")
                                .font(.system(size: 30, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                                .frame(width: 54, height: 52)
                                .background(RoundedRectangle(cornerRadius: 12).fill(StorybookTheme.creamCanvas))
                                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(accent, lineWidth: 2.5))

                            Button {
                                doors.stepDial(at: idx, delta: -1, isSecondary: isSecondary, lang: store.lang)
                            } label: {
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 14, weight: .black))
                                    .foregroundColor(.white)
                                    .frame(width: 52, height: 30)
                                    .background(RoundedRectangle(cornerRadius: 9).fill(accent))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    // 4. Spinning Letter Cryptex Word Padlock
    private func wordLockView(spec: DoorsPuzzleSpec, isSecondary: Bool, solved: Bool, accent: Color) -> some View {
        Group {
            if solved {
                HStack(spacing: 8) {
                    Image(systemName: "lock.open.fill").foregroundColor(.white)
                    Text(spec.wordAnswer)
                        .font(.system(size: 19, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Text(store.t("Unlocked!", "已解锁！"))
                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                        .foregroundColor(.white.opacity(0.95))
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .background(Capsule().fill(StorybookTheme.leafGreen))
            } else {
                HStack(spacing: 10) {
                    ForEach(0..<spec.wordWheels.count, id: \.self) { idx in
                        let curIdx = idx < doors.wordIndices.count ? doors.wordIndices[idx] : 0
                        let letter = spec.wordWheels[idx][curIdx]
                        VStack(spacing: 4) {
                            Button {
                                doors.stepWordWheel(at: idx, delta: 1, isSecondary: isSecondary, lang: store.lang)
                            } label: {
                                Image(systemName: "chevron.up")
                                    .font(.system(size: 14, weight: .black))
                                    .foregroundColor(.white)
                                    .frame(width: 52, height: 28)
                                    .background(RoundedRectangle(cornerRadius: 9).fill(accent))
                            }
                            .buttonStyle(.plain)

                            Text(letter)
                                .font(.system(size: 28, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                                .frame(width: 54, height: 52)
                                .background(RoundedRectangle(cornerRadius: 12).fill(StorybookTheme.creamCanvas))
                                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(accent, lineWidth: 2.5))

                            Button {
                                doors.stepWordWheel(at: idx, delta: -1, isSecondary: isSecondary, lang: store.lang)
                            } label: {
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 14, weight: .black))
                                    .foregroundColor(.white)
                                    .frame(width: 52, height: 28)
                                    .background(RoundedRectangle(cornerRadius: 9).fill(accent))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    // 5. Rotatable Pipe / Wire Circuit Grid (3x3 or 4x4 with live BFS Power Glow!)
    private func pipeGridView(spec: PipeSpec, isSecondary: Bool, solved: Bool) -> some View {
        let n = spec.gridSize
        let tileSz: CGFloat = n == 4 ? 48 : 58
        return HStack(spacing: 10) {
            VStack {
                Text("⚡")
                    .font(.system(size: 22))
                    .padding(6)
                    .background(Circle().fill(StorybookTheme.honeyGold.opacity(0.35)))
                Spacer()
            }
            .frame(height: tileSz * CGFloat(n) + CGFloat(n - 1) * 5)

            VStack(spacing: 5) {
                ForEach(0..<n, id: \.self) { r in
                    HStack(spacing: 5) {
                        ForEach(0..<n, id: \.self) { c in
                            let idx = r * n + c
                            let kind = spec.types[idx]
                            let rot = idx < doors.pipeRots.count ? doors.pipeRots[idx] : 0
                            let powered = doors.pipePowered.contains(idx)
                            Button {
                                doors.rotatePipe(at: idx, isSecondary: isSecondary, lang: store.lang)
                            } label: {
                                PipeTileGraphic(kind: kind, rot: rot, powered: powered, solved: solved)
                                    .frame(width: tileSz, height: tileSz)
                            }
                            .buttonStyle(.plain)
                            .disabled(solved || kind == .empty)
                        }
                    }
                }
            }
            .padding(8)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color(red: 0.17, green: 0.21, blue: 0.27)))

            VStack {
                Spacer()
                Text(solved ? "🔓" : "🔒")
                    .font(.system(size: 22))
                    .padding(6)
                    .background(Circle().fill(solved ? StorybookTheme.leafGreen.opacity(0.35) : StorybookTheme.creamCanvas))
            }
            .frame(height: tileSz * CGFloat(n) + CGFloat(n - 1) * 5)
        }
    }

    // 6. Coupled Mechanical Gears (3 or 4 interlocking gears)
    private func gearSyncView(spec: GearSpec, isSecondary: Bool, solved: Bool, accent: Color) -> some View {
        let posIcons = ["★", "➡️", "⬇️", "⬅️"]
        let posDeg: [Double] = [0, 90, 180, 270]
        return VStack(spacing: 10) {
            HStack(spacing: 10) {
                ForEach(0..<spec.count, id: \.self) { idx in
                    let p = idx < doors.gearPos.count ? doors.gearPos[idx] : 0
                    let aligned = (p == 0)
                    let nextPartner = (spec.couplings[idx].count > 1) ? spec.couplings[idx][1] + 1 : idx + 1
                    Button {
                        doors.turnGear(at: idx, isSecondary: isSecondary, lang: store.lang)
                    } label: {
                        VStack(spacing: 5) {
                            ZStack {
                                Circle()
                                    .fill(aligned ? StorybookTheme.leafGreen.opacity(0.22) : StorybookTheme.creamCanvas)
                                    .overlay(Circle().strokeBorder(aligned ? StorybookTheme.leafGreen : accent, lineWidth: 3))
                                    .frame(width: 58, height: 58)
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(aligned ? StorybookTheme.leafGreen : accent.opacity(0.35))
                                    .rotationEffect(.degrees(posDeg[p]))
                                Text(posIcons[p])
                                    .font(.system(size: 18, weight: .black))
                                    .foregroundColor(aligned ? StorybookTheme.leafGreen : StorybookTheme.cocoaInk)
                            }
                            Text(store.t("Gear #\(idx + 1)", "齿轮 #\(idx + 1)"))
                                .font(.system(size: 11.5, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                            Text("+#\(nextPartner)")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundColor(StorybookTheme.softCocoa)
                        }
                        .padding(8)
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
                        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(aligned ? StorybookTheme.leafGreen : StorybookTheme.woodBorder.opacity(0.45), lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .disabled(solved)
                }
            }
            if !solved {
                Button(store.t("↺ Reset Gears", "↺ 重置齿轮")) {
                    doors.resetGears(isSecondary: isSecondary)
                }
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Capsule().fill(StorybookTheme.creamCanvas))
            }
        }
    }

    // 7. Interactive Robot / Explorer Maze (4x4 or 5x5 + Mandatory ⭐ Star)
    private func mazeGridView(spec: MazeSpec, isSecondary: Bool, solved: Bool, accent: Color) -> some View {
        let n = spec.size
        let cellSz: CGFloat = n == 5 ? 36 : 44
        return HStack(spacing: 16) {
            VStack(spacing: 4) {
                ForEach(0..<n, id: \.self) { r in
                    HStack(spacing: 4) {
                        ForEach(0..<n, id: \.self) { c in
                            let flat = r * n + c
                            let isWall = spec.walls.contains(flat)
                            let isBot = (r == doors.mazeRow && c == doors.mazeCol)
                            let isGoal = (r == spec.goalRow && c == spec.goalCol)
                            let isStar = (spec.starRow == r && spec.starCol == c && !doors.mazeGotStar)
                            let isAdj = abs(r - doors.mazeRow) + abs(c - doors.mazeCol) == 1 && !isWall

                            Button {
                                if isAdj {
                                    doors.moveMaze(dr: r - doors.mazeRow, dc: c - doors.mazeCol, isSecondary: isSecondary, lang: store.lang)
                                }
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(isWall ? StorybookTheme.woodBorder : (isBot ? accent.opacity(0.28) : (isGoal ? StorybookTheme.leafGreen.opacity(0.22) : Color.white)))
                                        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(isBot ? accent : StorybookTheme.woodBorder.opacity(0.45), lineWidth: isBot ? 2.2 : 1.2))
                                    if isBot {
                                        Text("🤖").font(.system(size: cellSz * 0.56))
                                    } else if isWall {
                                        Text("🧱").font(.system(size: cellSz * 0.52))
                                    } else if isStar {
                                        Text("⭐").font(.system(size: cellSz * 0.54))
                                    } else if isGoal {
                                        Text("🏁").font(.system(size: cellSz * 0.54))
                                    }
                                }
                                .frame(width: cellSz, height: cellSz)
                            }
                            .buttonStyle(.plain)
                            .disabled(solved)
                        }
                    }
                }
            }
            .padding(8)
            .background(RoundedRectangle(cornerRadius: 15).fill(StorybookTheme.creamCanvas))

            VStack(spacing: 6) {
                if spec.starRow >= 0 {
                    Text(doors.mazeGotStar ? store.t("⭐ Star Got!", "⭐ 已吃星！") : store.t("⭐ Get Star!", "⭐ 先吃星！"))
                        .font(.system(size: 11.5, weight: .black, design: .rounded))
                        .foregroundColor(doors.mazeGotStar ? StorybookTheme.leafGreen : StorybookTheme.sunnyOrange)
                }
                Button { doors.moveMaze(dr: -1, dc: 0, isSecondary: isSecondary, lang: store.lang) } label: {
                    Text("⬆️").font(.system(size: 20)).frame(width: 44, height: 38).background(RoundedRectangle(cornerRadius: 10).fill(accent.opacity(0.18)))
                }.buttonStyle(.plain).disabled(solved)
                HStack(spacing: 6) {
                    Button { doors.moveMaze(dr: 0, dc: -1, isSecondary: isSecondary, lang: store.lang) } label: {
                        Text("⬅️").font(.system(size: 20)).frame(width: 44, height: 38).background(RoundedRectangle(cornerRadius: 10).fill(accent.opacity(0.18)))
                    }.buttonStyle(.plain).disabled(solved)
                    Button { doors.moveMaze(dr: 1, dc: 0, isSecondary: isSecondary, lang: store.lang) } label: {
                        Text("⬇️").font(.system(size: 20)).frame(width: 44, height: 38).background(RoundedRectangle(cornerRadius: 10).fill(accent.opacity(0.18)))
                    }.buttonStyle(.plain).disabled(solved)
                    Button { doors.moveMaze(dr: 0, dc: 1, isSecondary: isSecondary, lang: store.lang) } label: {
                        Text("➡️").font(.system(size: 20)).frame(width: 44, height: 38).background(RoundedRectangle(cornerRadius: 10).fill(accent.opacity(0.18)))
                    }.buttonStyle(.plain).disabled(solved)
                }
                if !solved {
                    Button(store.t("↺ Reset", "↺ 重来")) { doors.resetMaze(isSecondary: isSecondary) }
                        .font(.system(size: 11.5, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.softCocoa)
                        .padding(.top, 2)
                }
            }
        }
    }

    // 8. Logic Constraint Breakers & Coupled Lights-Out
    private func lightsOutView(spec: DoorsPuzzleSpec, isSecondary: Bool, solved: Bool) -> some View {
        let colors: [(String, KText, Color)] = [
            ("🔴", KText("Red", "红"), StorybookTheme.berryPink),
            ("🟡", KText("Yellow", "黄"), StorybookTheme.honeyGold),
            ("🔵", KText("Blue", "蓝"), StorybookTheme.skyBlue),
            ("🟢", KText("Green", "绿"), StorybookTheme.leafGreen),
            ("🟣", KText("Purple", "紫"), StorybookTheme.grapePurple)
        ]
        return VStack(spacing: 9) {
            HStack(spacing: 8) {
                ForEach(0..<doors.switchValues.count, id: \.self) { idx in
                    let isOn = doors.switchValues[idx]
                    let m = colors[idx % colors.count]
                    Button {
                        doors.toggleSwitch(idx, isSecondary: isSecondary, lang: store.lang)
                    } label: {
                        VStack(spacing: 5) {
                            Text(isOn ? "💡" : "⚪️").font(.system(size: 22))
                            Text(spec.switchCoupled ? "#\(idx + 1)" : "\(m.0) \(store.t(m.1))")
                                .font(.system(size: 11.5, weight: .heavy, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                            Text(isOn ? "ON" : "OFF")
                                .font(.system(size: 12, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(isOn ? StorybookTheme.leafGreen : StorybookTheme.woodBorder))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 13).fill(isOn ? m.2.opacity(0.20) : StorybookTheme.creamCanvas))
                        .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(m.2, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .disabled(solved)
                }
            }
            if spec.switchCoupled && !solved {
                Button(store.t("↺ Reset Switches", "↺ 重置开关")) { doors.resetSwitches(isSecondary: isSecondary) }
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(StorybookTheme.creamCanvas))
            }
        }
    }

    // 9. Color Sequence (Normal or Reverse Twist!)
    private func colorSequenceView(spec: DoorsPuzzleSpec, isSecondary: Bool, solved: Bool) -> some View {
        let gems: [(Int, String, Color, KText)] = [
            (0, "🔴", StorybookTheme.berryPink, KText("Red", "红")),
            (1, "🔵", StorybookTheme.skyBlue, KText("Blue", "蓝")),
            (2, "🟡", StorybookTheme.honeyGold, KText("Yellow", "黄")),
            (3, "🟢", StorybookTheme.leafGreen, KText("Green", "绿")),
            (4, "🟣", StorybookTheme.grapePurple, KText("Purple", "紫"))
        ]
        return VStack(spacing: 10) {
            if !solved && (doors.clueRevealed || !doors.needsRoomTool) {
                Text("📋 " + store.t(spec.clueText))
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundColor(StorybookTheme.cocoaInk)
            }
            HStack(spacing: 7) {
                ForEach(0..<spec.colorSeq.count, id: \.self) { i in
                    let done = i < doors.colorProgress.count || solved
                    let c = done ? gems[spec.colorSeq[i]].2 : StorybookTheme.woodBorder.opacity(0.25)
                    Circle().fill(c).frame(width: 20, height: 20)
                }
            }
            HStack(spacing: 8) {
                ForEach(gems, id: \.0) { g in
                    Button {
                        doors.tapColor(g.0, isSecondary: isSecondary, lang: store.lang)
                    } label: {
                        VStack(spacing: 4) {
                            Text(g.1).font(.system(size: 24))
                            Text(store.t(g.3))
                                .font(.system(size: 11.5, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(RoundedRectangle(cornerRadius: 13).fill(g.2))
                    }
                    .buttonStyle(.plain)
                    .disabled(solved)
                }
            }
        }
    }

    // 10. Precision Target Sum (4, 5, or 6 pieces + optional exact piece count)
    private func targetSumView(spec: DoorsPuzzleSpec, isSecondary: Bool, solved: Bool, accent: Color) -> some View {
        let total = doors.currentSumTotal(spec: spec)
        let cols = Array(repeating: GridItem(.flexible(), spacing: 8), count: spec.sumValues.count >= 6 ? 3 : spec.sumValues.count)
        return VStack(spacing: 10) {
            HStack(spacing: 12) {
                Text("⚖️ \(total) \(spec.sumUnit) / \(spec.sumTarget) \(spec.sumUnit)")
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundColor(total == spec.sumTarget ? StorybookTheme.leafGreen : (total > spec.sumTarget ? StorybookTheme.berryPink : StorybookTheme.cocoaInk))
                if spec.sumExactCount > 0 {
                    Text(store.t("(\(doors.currentSumCount)/\(spec.sumExactCount) pcs)", "（已选 \(doors.currentSumCount)/\(spec.sumExactCount) 块）"))
                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                        .foregroundColor(doors.currentSumCount == spec.sumExactCount ? StorybookTheme.leafGreen : StorybookTheme.sunnyOrange)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(RoundedRectangle(cornerRadius: 13).fill(StorybookTheme.creamCanvas))

            LazyVGrid(columns: cols, spacing: 8) {
                ForEach(0..<spec.sumValues.count, id: \.self) { idx in
                    let sel = idx < doors.sumSelected.count && doors.sumSelected[idx]
                    Button {
                        doors.toggleSumPiece(idx, isSecondary: isSecondary, lang: store.lang)
                    } label: {
                        Text("+\(spec.sumValues[idx]) \(spec.sumUnit)")
                            .font(.system(size: 15, weight: .black, design: .rounded))
                            .foregroundColor(sel ? .white : StorybookTheme.cocoaInk)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .background(RoundedRectangle(cornerRadius: 12).fill(sel ? accent : StorybookTheme.creamCanvas))
                            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(accent, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .disabled(solved)
                }
            }
        }
    }

    // 11. Music Notes (5 or 6 Chime Keys + Reverse Echo Twist!)
    private func musicNotesView(spec: DoorsPuzzleSpec, isSecondary: Bool, solved: Bool) -> some View {
        let allKeys: [(Int, String, String, Color)] = [
            (0, "Do", "C", StorybookTheme.berryPink),
            (1, "Re", "D", StorybookTheme.sunnyOrange),
            (2, "Mi", "E", StorybookTheme.honeyGold),
            (3, "Fa", "F", StorybookTheme.leafGreen),
            (4, "Sol", "G", StorybookTheme.skyBlue),
            (5, "La", "A", StorybookTheme.grapePurple)
        ]
        let keys = Array(allKeys.prefix(max(5, spec.noteCount)))
        return VStack(spacing: 9) {
            if !solved && (doors.clueRevealed || !doors.needsRoomTool) {
                Text(store.t(spec.clueText))
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundColor(StorybookTheme.cocoaInk)
            }
            HStack(spacing: 6) {
                ForEach(0..<spec.noteSeq.count, id: \.self) { i in
                    let done = i < doors.noteProgress.count || solved
                    Text(done ? "🎵" : "⬜️").font(.system(size: 17))
                }
            }
            HStack(spacing: 7) {
                ForEach(keys, id: \.0) { k in
                    Button {
                        doors.tapNote(k.0, isSecondary: isSecondary, lang: store.lang)
                    } label: {
                        VStack(spacing: 4) {
                            Spacer()
                            Text(k.1)
                                .font(.system(size: 12, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(k.3))
                            Text(k.2)
                                .font(.system(size: 11.5, weight: .heavy, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 78)
                        .padding(.bottom, 7)
                        .background(RoundedRectangle(cornerRadius: 11).fill(Color.white))
                        .overlay(RoundedRectangle(cornerRadius: 11).strokeBorder(k.3, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .disabled(solved)
                }
            }
        }
    }

    // 12. Smart STEM / Multi-Condition Logic Pick (5 or 6 options)
    private func logicPickView(spec: DoorsPuzzleSpec, isSecondary: Bool, solved: Bool, accent: Color) -> some View {
        let opts = spec.logicOptions
        let cols = Array(repeating: GridItem(.flexible(), spacing: 8), count: opts.count == 6 ? 3 : opts.count)
        return LazyVGrid(columns: cols, spacing: 8) {
            ForEach(0..<opts.count, id: \.self) { idx in
                let picked = idx < doors.logicPicked.count && doors.logicPicked[idx]
                Button {
                    doors.tapLogicOption(idx, isSecondary: isSecondary, lang: store.lang)
                } label: {
                    VStack(spacing: 4) {
                        Text(opts[idx].emoji).font(.system(size: 24))
                        Text(store.t(opts[idx].label))
                            .font(.system(size: 11.5, weight: .heavy, design: .rounded))
                            .foregroundColor(StorybookTheme.cocoaInk)
                            .lineLimit(1)
                        if picked {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(StorybookTheme.leafGreen)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 12).fill(picked ? StorybookTheme.leafGreen.opacity(0.2) : StorybookTheme.creamCanvas))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(picked ? StorybookTheme.leafGreen : accent, lineWidth: 2))
                }
                .buttonStyle(.plain)
                .disabled(solved)
            }
        }
    }

    // 13. Mirror / Upside-Down Flip / Shift Symmetry Grid (3 or 4 rows)
    private func mirrorGridView(spec: DoorsPuzzleSpec, isSecondary: Bool, solved: Bool) -> some View {
        let pool = spec.mirrorPool
        let rows = spec.mirrorTarget.count
        return VStack(spacing: 6) {
            ForEach(0..<rows, id: \.self) { row in
                let curIdx = row < doors.mirrorValues.count ? doors.mirrorValues[row] : 0
                let match = curIdx == spec.mirrorTarget[row]
                HStack(spacing: 16) {
                    Text(pool[spec.mirrorLeft[row]])
                        .font(.system(size: 24))
                        .frame(width: 64, height: 38)
                        .background(RoundedRectangle(cornerRadius: 10).fill(StorybookTheme.honeyGold.opacity(0.25)))
                        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(StorybookTheme.honeyGold, lineWidth: 2))

                    Rectangle().fill(StorybookTheme.sunnyOrange).frame(width: 4, height: 32).clipShape(Capsule())

                    Button {
                        doors.cycleMirror(row, isSecondary: isSecondary, lang: store.lang)
                    } label: {
                        Text(pool[curIdx])
                            .font(.system(size: 24))
                            .frame(width: 64, height: 38)
                            .background(RoundedRectangle(cornerRadius: 10).fill(match ? StorybookTheme.leafGreen.opacity(0.22) : Color.white))
                            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(match ? StorybookTheme.leafGreen : StorybookTheme.woodBorder, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .disabled(solved)
                }
            }
        }
        .padding(9)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 15).fill(StorybookTheme.creamCanvas))
    }

    private var exitDoorBody: some View {
        let lvl = doors.level
        let accent = StorybookTheme.hex(lvl.accentHex)
        return VStack(spacing: 14) {
            HStack(spacing: 10) {
                if doors.isDualLockRoom {
                    statusPill(title: store.t("Mech A (Half A)", "机关 A（上半）"), done: doors.keyHalfATaken)
                    statusPill(title: store.t("Mech B (Half B)", "机关 B（下半）"), done: doors.keyHalfBTaken)
                    statusPill(title: store.t("Master Key", "完整主钥匙"), done: doors.masterKeyCrafted)
                } else {
                    statusPill(title: store.t(lvl.template.safeSpotLabel), done: doors.primarySolved)
                    statusPill(title: store.t("Room \(lvl.id) Key", "第 \(lvl.id) 关钥匙"), done: doors.keyCollected)
                }
            }

            Button(store.t("🔑 Unlock Door & Escape Room \(String(format: "%02d", lvl.id))!", "🔑 打开大门逃出第 \(String(format: "%02d", lvl.id)) 关！")) {
                doors.tryUnlockExitDoor(lang: store.lang)
            }
            .buttonStyle(KidsBouncyButtonStyle(bg: doors.hasReadyDoorKey ? StorybookTheme.leafGreen : accent, fg: .white))
        }
    }

    private func statusPill(title: String, done: Bool) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 11.5, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)
                .lineLimit(1)
            Label(done ? store.t("Ready!", "已就绪！") : store.t("Locked", "未完成"),
                  systemImage: done ? "checkmark.circle.fill" : "lock.fill")
                .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                .foregroundColor(done ? StorybookTheme.leafGreen : StorybookTheme.sunnyOrange)
        }
        .padding(9)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 13).fill(StorybookTheme.creamCanvas))
    }

    private var hintSheetBody: some View {
        let h = doors.currentHint()
        return VStack(alignment: .leading, spacing: 10) {
            hintBox(title: KText("Step 1 · Where to Look", "第 1 步 · 去哪儿找"), text: h.pipSay, bg: StorybookTheme.creamCanvas)
            if doors.hintStep >= 2 {
                hintBox(title: KText("Step 2 · Clue", "第 2 步 · 解谜提示"), text: h.clue, bg: StorybookTheme.honeyGold.opacity(0.18))
            }
            if doors.hintStep >= 3 {
                hintBox(title: KText("Step 3 · Exact Answer", "第 3 步 · 完整答案"), text: h.answer, bg: StorybookTheme.leafGreen.opacity(0.16))
            }
            if doors.hintStep < 3 {
                Button(doors.hintStep == 1 ? store.t("Show Step 2 Clue", "看第 2 步线索") : store.t("Show Exact Answer", "看完整答案")) {
                    doors.hintStep += 1
                    doors.recordHint()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.sunnyOrange, fg: .white))
            }
        }
    }

    private func hintBox(title: KText, text: KText, bg: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(store.t(title))
                .font(.system(size: 11.5, weight: .black, design: .rounded))
                .foregroundColor(StorybookTheme.sunnyOrange)
            Text(store.t(text))
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 13).fill(bg))
    }
}

// MARK: - VECTOR PIPE TILE RENDERER (SWIFTUI CANVAS)

private struct PipeTileGraphic: View {
    let kind: PipeTileKind
    let rot: Int
    let powered: Bool
    let solved: Bool

    var body: some View {
        let mask = HundredDoorsStore.pipeOpenMask(type: kind, rot: rot)
        let strokeColor: Color = solved
            ? StorybookTheme.leafGreen
            : (powered ? StorybookTheme.honeyGold : Color(red: 0.56, green: 0.65, blue: 0.74))

        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(kind == .empty ? Color.white.opacity(0.06) : Color(red: 0.24, green: 0.30, blue: 0.38))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(powered ? strokeColor : Color.white.opacity(0.16), lineWidth: powered ? 2 : 1)
                )

            if kind != .empty {
                Canvas { ctx, size in
                    let mid = CGPoint(x: size.width / 2, y: size.height / 2)
                    var path = Path()
                    if (mask & 1) != 0 { path.move(to: mid); path.addLine(to: CGPoint(x: mid.x, y: 0)) }
                    if (mask & 2) != 0 { path.move(to: mid); path.addLine(to: CGPoint(x: size.width, y: mid.y)) }
                    if (mask & 4) != 0 { path.move(to: mid); path.addLine(to: CGPoint(x: mid.x, y: size.height)) }
                    if (mask & 8) != 0 { path.move(to: mid); path.addLine(to: CGPoint(x: 0, y: mid.y)) }
                    ctx.stroke(path, with: .color(strokeColor), style: StrokeStyle(lineWidth: 11, lineCap: .round, lineJoin: .round))
                    if powered {
                        ctx.stroke(path, with: .color(.white.opacity(0.7)), style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round))
                    }
                    let hub = CGRect(x: mid.x - 6, y: mid.y - 6, width: 12, height: 12)
                    ctx.fill(Path(ellipseIn: hub), with: .color(strokeColor))
                }
            }
        }
    }
}
