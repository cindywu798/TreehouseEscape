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

            ZStack {
                StorybookTheme.creamCanvas.ignoresSafeArea()

                VStack(spacing: 12) {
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
                            Text(store.t("🚪 100 ROOMS ESCAPE · \(doors.clearedRooms.count)/100 CLEARED", "🚪 百门密室大闯关 · 已通关 \(doors.clearedRooms.count)/100 关"))
                                .font(.system(size: 11, weight: .heavy, design: .rounded))
                                .foregroundColor(StorybookTheme.sunnyOrange)
                            Text(store.t(HundredDoorsCatalog.chapterTitles[ch]))
                                .font(.system(size: 19, weight: .black, design: .rounded))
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

                    // Quick Resume Bar + Chapter Tabs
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

                    // 10 Rooms Grid for Selected Chapter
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

        return Button {
            guard unlocked else {
                KidsHaptics.shared.boing()
                MarimbaSoundEngine.shared.playBoing()
                return
            }
            doors.startRoom(lvl.id)
            store.route = .doorsPlaying(lvl.id)
        } label: {
            VStack(alignment: .leading, spacing: 7) {
                ZStack(alignment: .topLeading) {
                    Image(lvl.template.imageName)
                        .resizable()
                        .aspectRatio(16.0 / 9.0, contentMode: .fill)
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
                                .font(.system(size: 13))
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
                        Text(lvl.toolEmoji)
                            .font(.system(size: 12))
                        Text(unlocked ? store.t("Tap to Escape!", "点击挑战！") : store.t("Locked", "未解锁"))
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(unlocked ? cardAccent : StorybookTheme.softCocoa)
                    }
                    Spacer()
                }
            }
            .padding(10)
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
                            .font(.system(size: 14.5, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 13)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(accent))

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

                            // 1. Secret Clue Spot
                            spotButton(
                                label: lvl.template.clueSpotLabel,
                                solved: doors.clueRevealed,
                                rect: lvl.template.clueRect,
                                w: fitW, h: fitH
                            ) { doors.openModal(.clueSpot) }

                            // 2. Locked Safe / Mechanism
                            spotButton(
                                label: doors.puzzleSolved
                                    ? KText("\(lvl.template.safeSpotLabel.en) (Open)", "\(lvl.template.safeSpotLabel.zh)（已开）")
                                    : lvl.template.safeSpotLabel,
                                solved: lvl.isBoss ? doors.keyHalfBTaken : doors.keyCollected,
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

                            // 4. Hidden Tool Pickup Pin
                            if !doors.toolTaken {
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

                // Compact Bottom Pocket Bar (Authentic 100-Rooms item bar!)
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
                        .font(.system(size: 11.5, weight: .heavy, design: .rounded))
                        .foregroundColor(StorybookTheme.cocoaInk)
                        .lineLimit(1)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(
                    Capsule().fill(Color.white.opacity(0.94))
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

            if doors.clueRevealed {
                Button {
                    doors.openModal(.clueSpot)
                } label: {
                    HStack(spacing: 4) {
                        Text("📋")
                        Text(store.t(lvl.clueSummary))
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
                        Text(doors.clueRevealed ? store.t("Solve the lockbox for your Key!", "解开密码箱拿钥匙吧！") : store.t("Tap glowing items in the room!", "点击房间里闪光的物品！"))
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
        case .keyHalfA: return ("👑", KText("Boss Key Half A", "Boss 钥匙（上半）"))
        case .keyHalfB: return ("🗝️", KText("Boss Key Half B", "Boss 钥匙（下半）"))
        case .doorKey:
            return doors.level.isBoss
                ? ("🔑", KText("Golden Boss Key", "黄金 Boss 主钥匙"))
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
                     ? store.t("Incredible! You unlocked every single door from Room 01 to Room 100!", "太了不起了！你从第 1 关一路解谜闯到了第 100 关，真正的百门逃脱大师！")
                     : store.t("Click! The door swings open — Room \(String(format: "%02d", id + 1)) is unlocked and waiting!", "咔哒！大门敞开啦——第 \(String(format: "%02d", id + 1)) 关已经解锁，快推门进入下一间密室吧！"))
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

// MARK: - ZERO-SCROLL 100-ROOMS MODAL OVERLAY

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
                            .font(.system(size: 18.5, weight: .heavy, design: .rounded))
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
                            .padding(.vertical, 14)
                            .frame(maxWidth: .infinity)
                        ScrollView(showsIndicators: false) {
                            modalBody
                                .padding(.horizontal, 18)
                                .padding(.vertical, 14)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .background(Color.white)

                    // Inline Pocket Strip so kids can select Tool or Combine Boss Halves inside any modal!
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
                .frame(maxWidth: 640, maxHeight: min(650, max(400, geo.size.height - 28)))
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(StorybookTheme.honeyGold, lineWidth: 4))
                .shadow(color: .black.opacity(0.28), radius: 22, y: 10)
                .padding(14)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var modalTitle: String {
        let lvl = doors.level
        switch modal {
        case .clueSpot:   return store.t(lvl.template.clueSpotLabel)
        case .safePuzzle: return store.t(lvl.template.safeSpotLabel)
        case .exitDoor:   return store.t(lvl.template.doorLabel)
        case .hintSheet:  return "🐿️ " + store.t("Pip's 100-Rooms Hint", "皮普百门闯关提示")
        }
    }

    private func inlineLabel(_ item: DoorsPocketItem, lvl: DoorsLevelDef) -> (String, KText) {
        switch item {
        case .tool:     return (lvl.toolEmoji, lvl.toolName)
        case .keyHalfA: return ("👑", KText("Boss Half A", "Boss 上半"))
        case .keyHalfB: return ("🗝️", KText("Boss Half B", "Boss 下半"))
        case .doorKey:  return ("🔑", lvl.isBoss ? KText("Boss Key", "Boss 主钥匙") : KText("Room Key", "房间钥匙"))
        }
    }

    @ViewBuilder
    private var modalBody: some View {
        switch modal {
        case .clueSpot:   clueSpotBody
        case .safePuzzle: safePuzzleBody
        case .exitDoor:   exitDoorBody
        case .hintSheet:  hintSheetBody
        }
    }

    private var clueSpotBody: some View {
        let lvl = doors.level
        let accent = StorybookTheme.hex(lvl.accentHex)
        return VStack(spacing: 12) {
            if doors.clueRevealed {
                VStack(spacing: 8) {
                    Text(store.t(lvl.clueSummary))
                        .font(.system(size: 20, weight: .black, design: .rounded))
                        .foregroundColor(StorybookTheme.cocoaInk)
                        .multilineTextAlignment(.center)
                    Text(store.t(lvl.clueDetail))
                        .font(.system(size: 13.5, weight: .bold, design: .rounded))
                        .foregroundColor(accent)
                        .multilineTextAlignment(.center)
                }
                .padding(16)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen, lineWidth: 2.2))

                Text(store.t("✅ Clue pinned to your Pocket Bar! Go open \(lvl.template.safeSpotLabel.en).", "✅ 线索已固定在底部口袋栏！快去打开「\(lvl.template.safeSpotLabel.zh)」吧！"))
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .multilineTextAlignment(.center)
            } else {
                RoundedRectangle(cornerRadius: 16)
                    .fill(StorybookTheme.creamCanvas)
                    .frame(height: 88)
                    .overlay(Text("✨  ❓  ✨").font(.system(size: 36)))

                Text(store.t(
                    "A secret clue is hidden here! Find \(lvl.toolEmoji) \(lvl.toolName.en) in the room and use it here.",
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
    private var safePuzzleBody: some View {
        let lvl = doors.level
        let accent = StorybookTheme.hex(lvl.accentHex)

        VStack(spacing: 11) {
            // Top-pinned Collect Banner whenever solved so Collect NEVER requires scrolling!
            if doors.puzzleSolved {
                let alreadyTaken = lvl.isBoss ? doors.keyHalfBTaken : doors.keyCollected
                HStack(spacing: 12) {
                    Text(lvl.isBoss ? "🗝️" : "🔑").font(.system(size: 30))
                    if !alreadyTaken {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(store.t("🎉 Lockbox Popped Open!", "🎉 机关盒弹开啦！"))
                                .font(.system(size: 14, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.leafGreen)
                            Button(lvl.isBoss
                                   ? store.t("Collect Boss Key Half B!", "拿取 Boss 钥匙（下半）！")
                                   : store.t("Collect Room \(lvl.id) Key!", "拿取第 \(lvl.id) 关钥匙！")) {
                                doors.collectSafeReward(lang: store.lang)
                            }
                            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                        }
                        Spacer(minLength: 0)
                    } else {
                        Text(lvl.isBoss
                             ? store.t("✅ Boss Key Half B collected! Combine Half A + Half B below.", "✅ 已拿取 Boss 钥匙（下半）！在下方点✨拼合两半钥匙吧。")
                             : store.t("✅ Room \(lvl.id) Key collected! Go unlock \(lvl.template.doorLabel.en)!", "✅ 已收下第 \(lvl.id) 关钥匙！快去打开「\(lvl.template.doorLabel.zh)」吧！"))
                            .font(.system(size: 13.5, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(11)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 15).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 15).strokeBorder(StorybookTheme.leafGreen, lineWidth: 2))
            } else if doors.clueRevealed {
                Text("📋 " + store.t(lvl.clueSummary))
                    .font(.system(size: 13.5, weight: .black, design: .rounded))
                    .foregroundColor(StorybookTheme.cocoaInk)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(StorybookTheme.honeyGold.opacity(0.25)))
            } else {
                Text(store.t("Tip: Inspect \(lvl.template.clueSpotLabel.en) with \(lvl.toolName.en) to uncover the clue!", "小提示：先用「\(lvl.toolName.zh)」查看「\(lvl.template.clueSpotLabel.zh)」找到线索哦！"))
                    .font(.system(size: 12.5, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }

            switch lvl.puzzleKind {
            case .digitLock, .bossDualLock:
                digitLockView(accent: accent)
            case .colorSequence:
                colorSequenceView
            case .switchPanel:
                switchPanelView
            case .targetSum:
                targetSumView(accent: accent)
            case .musicNotes:
                musicNotesView
            case .symbolWheel:
                symbolWheelView(accent: accent)
            case .arrowCode:
                arrowCodeView(accent: accent)
            case .logicPick:
                logicPickView(accent: accent)
            case .mirrorGrid:
                mirrorGridView
            }
        }
    }

    private func digitLockView(accent: Color) -> some View {
        Group {
            if doors.puzzleSolved {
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
                HStack(spacing: 12) {
                    ForEach(0..<doors.dialDigits.count, id: \.self) { idx in
                        VStack(spacing: 5) {
                            Button {
                                doors.stepDial(at: idx, delta: 1, lang: store.lang)
                            } label: {
                                Image(systemName: "chevron.up")
                                    .font(.system(size: 15, weight: .black))
                                    .foregroundColor(.white)
                                    .frame(width: 54, height: 32)
                                    .background(RoundedRectangle(cornerRadius: 10).fill(accent))
                            }
                            .buttonStyle(.plain)

                            Text("\(doors.dialDigits[idx])")
                                .font(.system(size: 32, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                                .frame(width: 56, height: 58)
                                .background(RoundedRectangle(cornerRadius: 13).fill(StorybookTheme.creamCanvas))
                                .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(accent, lineWidth: 2.5))

                            Button {
                                doors.stepDial(at: idx, delta: -1, lang: store.lang)
                            } label: {
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 15, weight: .black))
                                    .foregroundColor(.white)
                                    .frame(width: 54, height: 32)
                                    .background(RoundedRectangle(cornerRadius: 10).fill(accent))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private var colorSequenceView: some View {
        let gems: [(Int, String, Color, KText)] = [
            (0, "🔴", StorybookTheme.berryPink, KText("Red", "红")),
            (1, "🔵", StorybookTheme.skyBlue, KText("Blue", "蓝")),
            (2, "🟡", StorybookTheme.honeyGold, KText("Yellow", "黄")),
            (3, "🟢", StorybookTheme.leafGreen, KText("Green", "绿")),
            (4, "🟣", StorybookTheme.grapePurple, KText("Purple", "紫"))
        ]
        return VStack(spacing: 10) {
            HStack(spacing: 8) {
                ForEach(0..<doors.level.colorSeq.count, id: \.self) { i in
                    let done = i < doors.colorProgress.count || doors.puzzleSolved
                    let c = done ? gems[doors.level.colorSeq[i]].2 : StorybookTheme.woodBorder.opacity(0.25)
                    Circle().fill(c).frame(width: 22, height: 22)
                }
            }
            HStack(spacing: 8) {
                ForEach(gems, id: \.0) { g in
                    Button {
                        doors.tapColor(g.0, lang: store.lang)
                    } label: {
                        VStack(spacing: 4) {
                            Text(g.1).font(.system(size: 26))
                            Text(store.t(g.3))
                                .font(.system(size: 12, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 13).fill(g.2))
                    }
                    .buttonStyle(.plain)
                    .disabled(doors.puzzleSolved)
                }
            }
        }
    }

    private var switchPanelView: some View {
        let meta: [(Int, String, KText, Color)] = [
            (0, "🔴", KText("Red", "红"), StorybookTheme.berryPink),
            (1, "🟡", KText("Yellow", "黄"), StorybookTheme.honeyGold),
            (2, "🔵", KText("Blue", "蓝"), StorybookTheme.skyBlue),
            (3, "🟢", KText("Green", "绿"), StorybookTheme.leafGreen)
        ]
        return HStack(spacing: 10) {
            ForEach(meta, id: \.0) { sw in
                let isOn = doors.switchValues[sw.0]
                Button {
                    doors.toggleSwitch(sw.0, lang: store.lang)
                } label: {
                    VStack(spacing: 5) {
                        Text(isOn ? "💡" : "⚪️").font(.system(size: 22))
                        Text("\(sw.1) " + store.t(sw.2))
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundColor(StorybookTheme.cocoaInk)
                        Text(isOn ? "ON" : "OFF")
                            .font(.system(size: 13, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(isOn ? StorybookTheme.leafGreen : StorybookTheme.woodBorder))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 13).fill(isOn ? sw.3.opacity(0.18) : StorybookTheme.creamCanvas))
                    .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(sw.3, lineWidth: 2))
                }
                .buttonStyle(.plain)
                .disabled(doors.puzzleSolved)
            }
        }
    }

    private func targetSumView(accent: Color) -> some View {
        let lvl = doors.level
        let total = doors.currentSumTotal
        return VStack(spacing: 10) {
            HStack(spacing: 12) {
                Text("⚖️ \(total) \(lvl.sumUnit) / \(lvl.sumTarget) \(lvl.sumUnit)")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundColor(total == lvl.sumTarget ? StorybookTheme.leafGreen : (total > lvl.sumTarget ? StorybookTheme.berryPink : StorybookTheme.cocoaInk))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: 13).fill(StorybookTheme.creamCanvas))

            HStack(spacing: 10) {
                ForEach(0..<lvl.sumValues.count, id: \.self) { idx in
                    let sel = doors.sumSelected[idx]
                    Button {
                        doors.toggleSumPiece(idx, lang: store.lang)
                    } label: {
                        Text("+\(lvl.sumValues[idx]) \(lvl.sumUnit)")
                            .font(.system(size: 16, weight: .black, design: .rounded))
                            .foregroundColor(sel ? .white : StorybookTheme.cocoaInk)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(RoundedRectangle(cornerRadius: 13).fill(sel ? accent : StorybookTheme.creamCanvas))
                            .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(accent, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .disabled(doors.puzzleSolved)
                }
            }
        }
    }

    private var musicNotesView: some View {
        let keys: [(Int, String, String, Color)] = [
            (0, "Do", "C", StorybookTheme.berryPink),
            (1, "Re", "D", StorybookTheme.sunnyOrange),
            (2, "Mi", "E", StorybookTheme.honeyGold),
            (3, "Sol", "G", StorybookTheme.leafGreen),
            (4, "Do↑", "C5", StorybookTheme.skyBlue)
        ]
        return VStack(spacing: 10) {
            HStack(spacing: 8) {
                ForEach(0..<doors.level.noteSeq.count, id: \.self) { i in
                    let done = i < doors.noteProgress.count || doors.puzzleSolved
                    Text(done ? "🎵" : "⬜️").font(.system(size: 18))
                }
            }
            HStack(spacing: 8) {
                ForEach(keys, id: \.0) { k in
                    Button {
                        doors.tapNote(k.0, lang: store.lang)
                    } label: {
                        VStack(spacing: 4) {
                            Spacer()
                            Text(k.1)
                                .font(.system(size: 13, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(k.3))
                            Text(k.2)
                                .font(.system(size: 12, weight: .heavy, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 82)
                        .padding(.bottom, 8)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white))
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(k.3, lineWidth: 2.2))
                    }
                    .buttonStyle(.plain)
                    .disabled(doors.puzzleSolved)
                }
            }
        }
    }

    private func symbolWheelView(accent: Color) -> some View {
        let pool = doors.level.symbolPool
        return HStack(spacing: 14) {
            ForEach(0..<doors.symbolValues.count, id: \.self) { idx in
                let curIdx = doors.symbolValues[idx]
                let matched = curIdx == doors.level.symbolTarget[idx]
                Button {
                    doors.cycleSymbol(idx, lang: store.lang)
                } label: {
                    VStack(spacing: 4) {
                        Text(pool[curIdx]).font(.system(size: 36))
                        Text(store.t("Tap", "点击"))
                            .font(.system(size: 10.5, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.softCocoa)
                    }
                    .frame(width: 78, height: 82)
                    .background(RoundedRectangle(cornerRadius: 15).fill(matched && doors.puzzleSolved ? StorybookTheme.leafGreen.opacity(0.2) : StorybookTheme.creamCanvas))
                    .overlay(RoundedRectangle(cornerRadius: 15).strokeBorder(matched && doors.puzzleSolved ? StorybookTheme.leafGreen : accent, lineWidth: 2.5))
                }
                .buttonStyle(.plain)
                .disabled(doors.puzzleSolved)
            }
        }
    }

    private func arrowCodeView(accent: Color) -> some View {
        let arrows = ["⬆️", "➡️", "⬇️", "⬅️"]
        return VStack(spacing: 10) {
            HStack(spacing: 8) {
                ForEach(0..<doors.level.arrowSeq.count, id: \.self) { i in
                    let done = i < doors.arrowProgress.count || doors.puzzleSolved
                    Text(done ? arrows[doors.level.arrowSeq[i]] : "⬜️")
                        .font(.system(size: 20))
                        .frame(width: 34, height: 34)
                        .background(RoundedRectangle(cornerRadius: 8).fill(done ? StorybookTheme.leafGreen.opacity(0.18) : StorybookTheme.creamCanvas))
                }
            }
            HStack(spacing: 10) {
                ForEach(0..<4, id: \.self) { dir in
                    Button {
                        doors.tapArrow(dir, lang: store.lang)
                    } label: {
                        Text(arrows[dir])
                            .font(.system(size: 26))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: 13).fill(accent.opacity(0.15)))
                            .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(accent, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .disabled(doors.puzzleSolved)
                }
            }
        }
    }

    private func logicPickView(accent: Color) -> some View {
        let opts = doors.level.logicOptions
        return VStack(spacing: 9) {
            Text(store.t(doors.level.logicPrompt))
                .font(.system(size: 13.5, weight: .black, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)
            HStack(spacing: 8) {
                ForEach(0..<opts.count, id: \.self) { idx in
                    let picked = doors.logicPicked[idx]
                    Button {
                        doors.tapLogicOption(idx, lang: store.lang)
                    } label: {
                        VStack(spacing: 4) {
                            Text(opts[idx].emoji).font(.system(size: 26))
                            Text(store.t(opts[idx].label))
                                .font(.system(size: 11, weight: .heavy, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                                .lineLimit(1)
                            if picked {
                                Image(systemName: "checkmark.circle.fill").foregroundColor(StorybookTheme.leafGreen)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(RoundedRectangle(cornerRadius: 13).fill(picked ? StorybookTheme.leafGreen.opacity(0.2) : StorybookTheme.creamCanvas))
                        .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(picked ? StorybookTheme.leafGreen : accent, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .disabled(doors.puzzleSolved)
                }
            }
        }
    }

    private var mirrorGridView: some View {
        let pool = doors.level.mirrorPool
        let target = doors.level.mirrorTarget
        return VStack(spacing: 8) {
            ForEach(0..<3, id: \.self) { row in
                let curIdx = doors.mirrorValues[row]
                let match = curIdx == target[row]
                HStack(spacing: 16) {
                    Text(pool[target[row]])
                        .font(.system(size: 26))
                        .frame(width: 68, height: 42)
                        .background(RoundedRectangle(cornerRadius: 11).fill(StorybookTheme.honeyGold.opacity(0.25)))
                        .overlay(RoundedRectangle(cornerRadius: 11).strokeBorder(StorybookTheme.honeyGold, lineWidth: 2))

                    Rectangle().fill(StorybookTheme.sunnyOrange).frame(width: 4, height: 38).clipShape(Capsule())

                    Button {
                        doors.cycleMirror(row, lang: store.lang)
                    } label: {
                        Text(pool[curIdx])
                            .font(.system(size: 26))
                            .frame(width: 68, height: 42)
                            .background(RoundedRectangle(cornerRadius: 11).fill(match ? StorybookTheme.leafGreen.opacity(0.22) : Color.white))
                            .overlay(RoundedRectangle(cornerRadius: 11).strokeBorder(match ? StorybookTheme.leafGreen : StorybookTheme.woodBorder, lineWidth: 2.2))
                    }
                    .buttonStyle(.plain)
                    .disabled(doors.puzzleSolved)
                }
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 15).fill(StorybookTheme.creamCanvas))
    }

    private var exitDoorBody: some View {
        let lvl = doors.level
        let accent = StorybookTheme.hex(lvl.accentHex)
        return VStack(spacing: 14) {
            HStack(spacing: 12) {
                VStack(spacing: 4) {
                    Text(store.t(lvl.template.safeSpotLabel))
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.softCocoa)
                    Label(doors.puzzleSolved ? store.t("Solved!", "已解开！") : store.t("Locked", "未解开"),
                          systemImage: doors.puzzleSolved ? "checkmark.circle.fill" : "lock.fill")
                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                        .foregroundColor(doors.puzzleSolved ? StorybookTheme.leafGreen : StorybookTheme.sunnyOrange)
                }
                .padding(10)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 14).fill(StorybookTheme.creamCanvas))

                VStack(spacing: 4) {
                    Text(lvl.isBoss ? store.t("Golden Boss Key", "黄金 Boss 主钥匙") : store.t("Room \(lvl.id) Key", "第 \(lvl.id) 关钥匙"))
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.softCocoa)
                    Label(doors.hasReadyDoorKey ? store.t("Ready!", "已到手！") : store.t("Needed", "需要钥匙"),
                          systemImage: doors.hasReadyDoorKey ? "checkmark.circle.fill" : "key.fill")
                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                        .foregroundColor(doors.hasReadyDoorKey ? StorybookTheme.leafGreen : StorybookTheme.sunnyOrange)
                }
                .padding(10)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 14).fill(StorybookTheme.creamCanvas))
            }

            Button(store.t("🔑 Unlock Door & Escape Room \(String(format: "%02d", lvl.id))!", "🔑 打开大门逃出第 \(String(format: "%02d", lvl.id)) 关！")) {
                doors.tryUnlockExitDoor(lang: store.lang)
            }
            .buttonStyle(KidsBouncyButtonStyle(bg: doors.hasReadyDoorKey ? StorybookTheme.leafGreen : accent, fg: .white))
        }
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
