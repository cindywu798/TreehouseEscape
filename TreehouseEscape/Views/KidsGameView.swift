import SwiftUI
#if canImport(PencilKit)
import PencilKit
#endif

struct KidsGameView: View {
    @EnvironmentObject var store: TreehouseStore
    #if canImport(PencilKit)
    @State private var pads: [KidsRoomID: PKDrawing] = [:]
    #endif
    @State private var pipHintLevel: Int = 1

    var body: some View {
        GeometryReader { geo in
            let wide = geo.size.width >= 820

            ZStack {
                StorybookTheme.creamCanvas.ignoresSafeArea()

                VStack(spacing: 0) {
                    topBar(compact: !wide)

                    if wide {
                        HStack(spacing: 0) {
                            stageView
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                            rightBackpackRail
                                .frame(width: min(296, max(252, geo.size.width * 0.25)))
                        }
                    } else {
                        VStack(spacing: 0) {
                            stageView
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                            bottomBackpackDock
                        }
                    }
                }

                // Slide-over Crayon Sketchpad
                if store.showSketchpad {
                    HStack {
                        Spacer()
                        #if canImport(PencilKit)
                        CrayonSketchpadView(drawing: padBinding())
                            .frame(width: min(geo.size.width - 28, wide ? 400 : geo.size.width - 24))
                            .padding(.vertical, 14)
                            .padding(.trailing, wide ? 276 : 12)
                            .transition(.move(edge: .trailing).combined(with: .opacity))
                        #endif
                    }
                    .zIndex(25)
                }

                if let modal = store.activeModal {
                    KidsPuzzleModalOverlay(modal: modal)
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                        .zIndex(30)
                }

                if store.showVictory {
                    victoryOverlay
                        .transition(.opacity.combined(with: .scale(scale: 0.92)))
                        .zIndex(40)
                }
            }
            .animation(.spring(response: 0.3, dampingFraction: 0.84), value: store.showSketchpad)
            .animation(.easeInOut(duration: 0.2), value: store.activeModal?.id)
            .sheet(isPresented: $store.showStickers) { stickersSheet }
            .sheet(isPresented: $store.showPipHint) { pipHintSheet }
            .sheet(isPresented: $store.showSettings) { settingsSheet }
            .sheet(item: $store.inspectingItem) { item in itemDetailSheet(item) }
        }
    }

    #if canImport(PencilKit)
    private func padBinding() -> Binding<PKDrawing> {
        let rm = store.activeRoom
        return Binding(
            get: { pads[rm] ?? PKDrawing() },
            set: { pads[rm] = $0 }
        )
    }
    #endif

    // MARK: - Sunny Top HUD

    private func topBar(compact: Bool) -> some View {
        HStack(spacing: 10) {
            Button {
                store.route = .map
                KidsHaptics.shared.pop()
            } label: {
                HStack(spacing: 5) {
                    Text("🗺️")
                    if !compact { Text(store.t("Map", "地图")) }
                }
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Capsule().fill(Color.white))
                .overlay(Capsule().strokeBorder(StorybookTheme.honeyGold, lineWidth: 1.8))
            }

            HStack(spacing: 6) {
                ForEach(KidsWall.allCases) { w in
                    let active = store.state.wall == w
                    Button { store.goToWall(w) } label: {
                        Text(store.t(w.shortLabel))
                            .font(.system(size: 13, weight: .black, design: .rounded))
                            .foregroundColor(active ? .white : StorybookTheme.softCocoa)
                            .frame(width: 30, height: 30)
                            .background(Circle().fill(active ? StorybookTheme.hex(store.activeRoom.accentHex) : Color.white))
                    }
                }
                if !compact {
                    Text(store.t(store.state.wall.title(for: store.activeRoom)))
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundColor(StorybookTheme.cocoaInk)
                        .padding(.leading, 6)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Capsule().fill(Color.white.opacity(0.72)))

            Spacer()

            HStack(spacing: 4) {
                Text("⏱️").font(.system(size: 12))
                Text(store.formattedTime(store.state.elapsedSeconds))
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundColor(StorybookTheme.cocoaInk)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Capsule().fill(Color.white))

            Button {
                store.triggerSparkleScan()
            } label: {
                Text("✨")
                    .font(.system(size: 16))
                    .padding(7)
                    .background(Circle().fill(store.sparkleScan ? StorybookTheme.honeyGold : Color.white))
            }

            Button {
                store.toggleLang()
            } label: {
                Text(store.lang.shortLabel)
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundColor(StorybookTheme.cocoaInk)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.white))
                    .overlay(Capsule().strokeBorder(StorybookTheme.honeyGold, lineWidth: 1.5))
            }

            Button {
                store.showSettings = true
                KidsHaptics.shared.pop()
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 15))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .padding(8)
                    .background(Circle().fill(Color.white))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(StorybookTheme.creamCanvas)
        .overlay(Rectangle().fill(StorybookTheme.honeyGold.opacity(0.45)).frame(height: 2), alignment: .bottom)
    }

    // MARK: - Stage + Pip Cheer Toast

    private var stageView: some View {
        ZStack {
            KidsRoomWallView()

            HStack {
                Button { store.turnLeft() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 24, weight: .black))
                        .foregroundColor(StorybookTheme.cocoaInk)
                        .frame(width: 46, height: 66)
                        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.88)))
                        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.honeyGold, lineWidth: 2))
                }
                .padding(.leading, 12)

                Spacer()

                Button { store.turnRight() } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 24, weight: .black))
                        .foregroundColor(StorybookTheme.cocoaInk)
                        .frame(width: 46, height: 66)
                        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.88)))
                        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.honeyGold, lineWidth: 2))
                }
                .padding(.trailing, 12)
            }

            if let msg = store.pipToast {
                VStack {
                    HStack(spacing: 8) {
                        Text("🐿️").font(.system(size: 20))
                        Text(msg)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.cocoaInk)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(Color.white.opacity(0.96))
                            .overlay(Capsule().strokeBorder(store.pipToastHappy ? StorybookTheme.leafGreen : StorybookTheme.honeyGold, lineWidth: 2.5))
                            .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
                    )
                    .padding(.top, 14)
                    .padding(.horizontal, 24)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .allowsHitTesting(false)
            }
        }
    }

    // MARK: - Right Backpack Rail (iPad Landscape)

    private var rightBackpackRail: some View {
        VStack(spacing: 12) {
            HStack {
                Text("🎒 " + store.t("Backpack", "小书包"))
                    .font(.system(size: 16, weight: .black, design: .rounded))
                    .foregroundColor(StorybookTheme.cocoaInk)
                Spacer()
                Button {
                    store.toggleCombine()
                } label: {
                    Text("✨ " + store.t("Combine", "拼合"))
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundColor(store.combineMode ? .white : StorybookTheme.cocoaInk)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(store.combineMode ? StorybookTheme.grapePurple : StorybookTheme.honeyGold))
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 14)

            if let sel = store.selectedItem {
                HStack(spacing: 8) {
                    Text(sel.emoji).font(.system(size: 24))
                    VStack(alignment: .leading, spacing: 1) {
                        Text(store.combineMode ? store.t("Tap partner to snap!", "再点另一半拼合！") : store.t("Holding:", "拿着："))
                            .font(.system(size: 10, weight: .black, design: .rounded))
                            .foregroundColor(StorybookTheme.sunnyOrange)
                        Text(store.t(sel.name))
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .foregroundColor(StorybookTheme.cocoaInk)
                            .lineLimit(1)
                    }
                    Spacer()
                    Button { store.inspectingItem = sel } label: {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(StorybookTheme.skyBlue)
                    }
                }
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
                .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(StorybookTheme.sunnyOrange, lineWidth: 2))
                .padding(.horizontal, 12)
            }

            ScrollView(showsIndicators: false) {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                    let items = store.state.backpack
                    let count = max(6, items.count)
                    ForEach(0..<count, id: \.self) { idx in
                        if idx < items.count {
                            backpackSlot(items[idx], compact: false)
                        } else {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white.opacity(0.55))
                                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.woodBorder.opacity(0.35), style: StrokeStyle(lineWidth: 1.5, dash: [5, 5])))
                                .frame(height: 84)
                        }
                    }
                }
                .padding(.horizontal, 12)
            }

            Divider()

            VStack(spacing: 8) {
                Button {
                    store.showSketchpad.toggle()
                    KidsHaptics.shared.pop()
                    MarimbaSoundEngine.shared.playWoodPop()
                } label: {
                    HStack {
                        Text("🖍️")
                        Text(store.t("Crayon Doodle Pad", "彩色画板 & 算草纸"))
                        Spacer()
                        Image(systemName: store.showSketchpad ? "chevron.right" : "chevron.left")
                            .font(.caption.bold())
                    }
                    .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                    .foregroundColor(store.showSketchpad ? .white : StorybookTheme.cocoaInk)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 14).fill(store.showSketchpad ? StorybookTheme.skyBlue : Color.white))
                    .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(StorybookTheme.skyBlue, lineWidth: 2))
                }

                HStack(spacing: 8) {
                    Button {
                        store.showStickers = true
                        KidsHaptics.shared.pop()
                    } label: {
                        Text("📒 " + store.t("Clues (\(store.state.stickers.count))", "贴纸 (\(store.state.stickers.count))"))
                            .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                            .foregroundColor(StorybookTheme.cocoaInk)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
                            .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(StorybookTheme.leafGreen, lineWidth: 2))
                    }

                    Button {
                        pipHintLevel = 1
                        store.showPipHint = true
                        KidsHaptics.shared.pop()
                    } label: {
                        Text("🐿️ " + store.t("Ask Pip", "问皮普"))
                            .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(RoundedRectangle(cornerRadius: 14).fill(StorybookTheme.sunnyOrange))
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 14)
        }
        .background(StorybookTheme.creamCanvas)
        .overlay(Rectangle().fill(StorybookTheme.honeyGold.opacity(0.5)).frame(width: 2), alignment: .leading)
    }

    // MARK: - Bottom Dock (iPhone / Split View)

    private var bottomBackpackDock: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Button { store.toggleCombine() } label: {
                    Text("✨ " + store.t("Combine", "拼合"))
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundColor(store.combineMode ? .white : StorybookTheme.cocoaInk)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(store.combineMode ? StorybookTheme.grapePurple : StorybookTheme.honeyGold))
                }
                Button { store.showSketchpad.toggle() } label: {
                    Text("🖍️ " + store.t("Draw", "画板"))
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.cocoaInk)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.white))
                }
                Button { store.showStickers = true } label: {
                    Text("📒 \(store.state.stickers.count)")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.cocoaInk)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.white))
                }
                Spacer()
                Button {
                    pipHintLevel = 1
                    store.showPipHint = true
                } label: {
                    Text("🐿️ " + store.t("Ask Pip", "问皮普"))
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(StorybookTheme.sunnyOrange))
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    let items = store.state.backpack
                    let count = max(5, items.count)
                    ForEach(0..<count, id: \.self) { i in
                        if i < items.count {
                            backpackSlot(items[i], compact: true).frame(width: 82)
                        } else {
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.white.opacity(0.55))
                                .frame(width: 82, height: 68)
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 10)
            }
        }
        .background(StorybookTheme.creamCanvas)
        .overlay(Rectangle().fill(StorybookTheme.honeyGold.opacity(0.5)).frame(height: 2), alignment: .top)
    }

    private func backpackSlot(_ item: KidsItemID, compact: Bool) -> some View {
        let sel = store.selectedItem == item
        return Button {
            store.tapBackpackItem(item)
        } label: {
            VStack(spacing: 4) {
                Text(item.emoji).font(.system(size: compact ? 26 : 32))
                Text(store.t(item.name))
                    .font(.system(size: compact ? 10 : 11, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.cocoaInk)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 6)
            .padding(.vertical, compact ? 6 : 8)
            .frame(maxWidth: .infinity, minHeight: compact ? 68 : 84)
            .background(RoundedRectangle(cornerRadius: 16).fill(sel ? StorybookTheme.honeyGold.opacity(0.35) : Color.white))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(sel ? StorybookTheme.sunnyOrange : StorybookTheme.woodBorder.opacity(0.4), lineWidth: sel ? 3 : 1.5)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Sheets & Victory Celebration

    private var stickersSheet: some View {
        NavigationStack {
            ZStack {
                StorybookTheme.creamCanvas.ignoresSafeArea()
                if store.state.stickers.isEmpty {
                    VStack(spacing: 12) {
                        Text("📒").font(.system(size: 52))
                        Text(store.t("Tap posters, windows, and chalkboards to collect Clue Stickers here!", "点击房间里的海报、窗户和黑板，线索贴纸会自动贴到这里！"))
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(StorybookTheme.softCocoa)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(store.state.stickers) { st in
                                HStack(alignment: .top, spacing: 12) {
                                    Text(st.emoji).font(.system(size: 32))
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(store.t(st.title))
                                            .font(.system(size: 16, weight: .heavy, design: .rounded))
                                            .foregroundColor(StorybookTheme.cocoaInk)
                                        Text(store.t(st.note))
                                            .font(.system(size: 14, weight: .medium, design: .rounded))
                                            .foregroundColor(StorybookTheme.softCocoa)
                                    }
                                    Spacer()
                                }
                                .padding(14)
                                .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
                                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.honeyGold, lineWidth: 2))
                            }
                        }
                        .padding(18)
                    }
                }
            }
            .navigationTitle(store.t("Clue Stickers", "线索贴纸本"))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(store.t("Done", "好啦")) { store.showStickers = false }
                }
            }
        }
    }

    private var pipHintSheet: some View {
        let hint = store.pipHint()
        return NavigationStack {
            ZStack {
                StorybookTheme.creamCanvas.ignoresSafeArea()
                VStack(spacing: 16) {
                    Text("🐿️💡").font(.system(size: 48))
                    Text(store.t("Pip the Squirrel's Helper!", "小松鼠皮普来帮忙啦！"))
                        .font(.system(size: 21, weight: .black, design: .rounded))
                        .foregroundColor(StorybookTheme.cocoaInk)

                    hintBox(step: 1, title: KText("Step 1 · Where to Look", "第1步 · 去哪儿找"), text: hint.pipSay)
                    hintBox(step: 2, title: KText("Step 2 · Big Clue", "第2步 · 聪明线索"), text: hint.clue)
                    hintBox(step: 3, title: KText("Step 3 · Full Answer", "第3步 · 完整解法"), text: hint.answer)

                    Spacer()
                }
                .padding(20)
            }
            .onAppear { store.recordHintUsed() }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(store.t("Got It!", "我知道啦！")) { store.showPipHint = false }
                }
            }
        }
    }

    private func hintBox(step: Int, title: KText, text: KText) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(store.t(title))
                .font(.system(size: 12, weight: .black, design: .rounded))
                .foregroundColor(StorybookTheme.sunnyOrange)
            if step <= pipHintLevel {
                Text(store.t(text))
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(StorybookTheme.cocoaInk)
            } else {
                Button(store.t("Show More Help", "展开下一步提示")) {
                    pipHintLevel = step
                    store.recordHintUsed()
                    KidsHaptics.shared.pop()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.honeyGold, fg: StorybookTheme.cocoaInk))
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.honeyGold, lineWidth: 2))
    }

    private func itemDetailSheet(_ item: KidsItemID) -> some View {
        NavigationStack {
            ZStack {
                StorybookTheme.creamCanvas.ignoresSafeArea()
                VStack(spacing: 16) {
                    KidsItemBadgeView(item: item, size: 100)
                    Text(store.t(item.name))
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundColor(StorybookTheme.cocoaInk)
                    Text(store.t(item.tip))
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(StorybookTheme.softCocoa)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    Spacer()
                }
                .padding(.top, 32)
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(store.t("Close", "关闭")) { store.inspectingItem = nil }
                }
            }
        }
    }

    private var settingsSheet: some View {
        NavigationStack {
            Form {
                Section(store.t("Language", "语言切换")) {
                    Picker(store.t("Language", "界面语言"), selection: $store.lang) {
                        ForEach(KidsLang.allCases) { l in Text(l.displayName).tag(l) }
                    }
                    .pickerStyle(.segmented)
                }
                Section(store.t("Sounds & Touch", "音效与震动")) {
                    Toggle(store.t("Playful Xylophone Sounds", "木琴与卡通音效"), isOn: $store.soundEnabled)
                    Toggle(store.t("Tap Vibrations", "按键触感反馈"), isOn: $store.hapticsEnabled)
                }
                Section(store.t("This Room", "当前房间")) {
                    Button(role: .destructive) {
                        store.showSettings = false
                        store.resetRoom(store.activeRoom)
                    } label: {
                        Label(store.t("Restart This Room", "重新开始本关"), systemImage: "arrow.counterclockwise")
                    }
                }
            }
            .navigationTitle(store.t("Settings", "设置"))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(store.t("Done", "完成")) { store.showSettings = false }
                }
            }
        }
    }

    private var victoryOverlay: some View {
        let s = store.state
        let stars = s.hintsUsed == 0 ? 3 : (s.hintsUsed <= 2 ? 2 : 1)
        return ZStack {
            Color.black.opacity(0.48).ignoresSafeArea()
            VStack(spacing: 16) {
                Text("🎉 🐿️ 🎉").font(.system(size: 52))
                Text(store.t("YOU ESCAPED!", "闯关成功啦！"))
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                Text(store.t(store.activeRoom.title))
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(StorybookTheme.cocoaInk)

                HStack(spacing: 8) {
                    ForEach(1...3, id: \.self) { i in
                        Image(systemName: i <= stars ? "star.fill" : "star")
                            .font(.system(size: 34))
                            .foregroundColor(StorybookTheme.honeyGold)
                    }
                }

                Text(store.t(store.activeRoom.victoryCheer))
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)

                HStack(spacing: 22) {
                    Label(store.formattedTime(s.elapsedSeconds), systemImage: "clock.fill")
                    Label("\(s.hintsUsed)", systemImage: "lightbulb.fill")
                }
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.sunnyOrange)

                HStack(spacing: 12) {
                    Button(store.t("Map", "返回地图")) {
                        store.showVictory = false
                        store.route = .map
                    }
                    .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.creamCanvas, fg: StorybookTheme.cocoaInk))

                    if let next = store.activeRoom.nextRoom {
                        Button(store.t("Next: \(next.title.en)!", "下一关：\(next.title.zh)！")) {
                            store.enterRoom(next)
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                    } else {
                        Button(store.t("Play Home", "回到首页")) {
                            store.showVictory = false
                            store.route = .title
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.skyBlue, fg: .white))
                    }
                }
            }
            .padding(28)
            .frame(maxWidth: 480)
            .background(RoundedRectangle(cornerRadius: 28).fill(Color.white))
            .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(StorybookTheme.honeyGold, lineWidth: 4))
            .shadow(color: .black.opacity(0.25), radius: 24, y: 12)
            .padding(24)
        }
    }
}
