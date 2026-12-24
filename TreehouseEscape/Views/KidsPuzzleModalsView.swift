import SwiftUI

struct KidsPuzzleModalOverlay: View {
    @EnvironmentObject var store: TreehouseStore
    let modal: KidsModalID

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.opacity(0.48)
                    .ignoresSafeArea()
                    .onTapGesture { store.closeModal() }

                VStack(spacing: 0) {
                    // Header
                    HStack(spacing: 10) {
                        Text(store.t(modal.title))
                            .font(.system(size: 19, weight: .heavy, design: .rounded))
                            .foregroundColor(StorybookTheme.cocoaInk)
                            .lineLimit(1)
                        Spacer()

                        Button {
                            store.closeModal()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 27))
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

                    // Quick-Equip Inline Backpack Bar (with Combine) so kids never have to close a modal!
                    if !store.state.backpack.isEmpty {
                        Divider()
                        VStack(alignment: .leading, spacing: 5) {
                            HStack(spacing: 8) {
                                Text("🎒 " + store.t("Tap an item to hold it:", "点选小书包物品："))
                                    .font(.system(size: 11.5, weight: .bold, design: .rounded))
                                    .foregroundColor(StorybookTheme.softCocoa)

                                if let sel = store.selectedItem {
                                    Text(store.t("Holding: \(sel.name.en)", "正拿着：\(sel.name.zh)"))
                                        .font(.system(size: 11.5, weight: .black, design: .rounded))
                                        .foregroundColor(StorybookTheme.sunnyOrange)
                                        .lineLimit(1)
                                }

                                Spacer()

                                if store.state.backpack.count >= 2 {
                                    Button {
                                        store.toggleCombine()
                                    } label: {
                                        Text(store.combineMode ? store.t("✨ Combining…", "✨ 拼合中…") : store.t("✨ Combine", "✨ 拼合"))
                                            .font(.system(size: 11.5, weight: .heavy, design: .rounded))
                                            .foregroundColor(store.combineMode ? .white : StorybookTheme.cocoaInk)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 4)
                                            .background(Capsule().fill(store.combineMode ? StorybookTheme.grapePurple : StorybookTheme.honeyGold))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(store.state.backpack) { item in
                                        let isSel = store.selectedItem == item
                                        Button {
                                            store.tapBackpackItem(item)
                                        } label: {
                                            HStack(spacing: 5) {
                                                Text(item.emoji).font(.system(size: 17))
                                                Text(store.t(item.name))
                                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                                    .foregroundColor(StorybookTheme.cocoaInk)
                                            }
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(RoundedRectangle(cornerRadius: 11).fill(isSel ? StorybookTheme.honeyGold.opacity(0.42) : Color.white))
                                            .overlay(RoundedRectangle(cornerRadius: 11).strokeBorder(isSel ? StorybookTheme.sunnyOrange : StorybookTheme.woodBorder.opacity(0.4), lineWidth: isSel ? 2.5 : 1.2))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(StorybookTheme.creamCanvas)
                    }
                }
                .frame(maxWidth: 650, maxHeight: min(670, max(420, geo.size.height - 28)))
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(StorybookTheme.honeyGold, lineWidth: 4)
                )
                .shadow(color: .black.opacity(0.28), radius: 22, y: 10)
                .padding(14)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    @ViewBuilder
    private var modalBody: some View {
        switch modal {
        case .treeBirdWindow:    bedWindowView
        case .treeEasel:         bedPosterView
        case .treeToyChest:      bedToyChestView
        case .treePatternShelf:  bedBookshelfView
        case .treeKnotHole:      bedUnderBedView
        case .treeRainbowBox:    bedNightLightView
        case .treeTrapdoor:      bedDoorView

        case .bakeMenuBoard:     clsChalkboardView
        case .bakeCashRegister:  clsSupplyBoxView
        case .bakeCandyBells:    clsXylophoneView
        case .bakeCookieOven:    clsWarmCabinetView
        case .bakeMixer:         clsBeakerView
        case .bakeExitDoor:      clsHallwayDoorView

        case .dinoPlanetBanner:  homSolarPosterView
        case .dinoSandbox:       homCuttingBoardView
        case .dinoLocker:        homKeySafeView
        case .dinoPlanetConsole: homPlanetPlaqueView
        case .dinoCodingGrid:    homRcRugView
        case .dinoRocketHatch:   homPatioDoorView

        case .libClocks:         libClocksView
        case .libTinyBook:       libTinyBookView
        case .libLockbox:        libLockboxView
        case .libBookSort:       libBookSortView
        case .libCheckout:       libCheckoutView
        case .libExitDoor:       libExitDoorView

        case .grnPetalChart:     grnPetalChartView
        case .grnSeedlings:      grnSeedlingsView
        case .grnSeedBox:        grnSeedBoxView
        case .grnLifeCycle:      grnLifeCycleView
        case .grnWaterTank:      grnWaterTankView
        case .grnExitDoor:       grnExitDoorView

        case .artShapeChart:     artShapeChartView
        case .artRibbonTube:     artRibbonTubeView
        case .artPaintBox:       artPaintBoxView
        case .artPiano:          artPianoView
        case .artSymmetry:       artSymmetryView
        case .artExitDoor:       artExitDoorView

        case .bakDisplayCase:    bakDisplayCaseView
        case .bakFlourBoard:     bakFlourBoardView
        case .bakRecipeBox:      bakRecipeBoxView
        case .bakCakeFraction:   bakCakeFractionView
        case .bakRegister:       bakRegisterView
        case .bakExitDoor:       bakExitDoorView

        case .musFossilCase:     musFossilCaseView
        case .musNotebook:       musNotebookView
        case .musSpecimenBox:    musSpecimenBoxView
        case .musMagnetLab:      musMagnetLabView
        case .musCircuitWall:    musCircuitWallView
        case .musExitDoor:       musExitDoorView

        case .petToyShelf:       petToyShelfView
        case .petPawMat:         petPawMatView
        case .petTreatBox:       petTreatBoxView
        case .petSnackBar:       petSnackBarView
        case .petBalanceScale:   petBalanceScaleView
        case .petExitDoor:       petExitDoorView
        }
    }

    private func threeDigitLock(digits: [Int], unlocked: Bool, color: Color, onStep: @escaping (Int, Int) -> Void) -> some View {
        Group {
            if unlocked {
                // Collapse disabled spinners into a crisp 1-line unlocked pill so the Collect button is always front-and-center with zero scrolling!
                HStack(spacing: 10) {
                    Image(systemName: "lock.open.fill")
                        .font(.system(size: 16, weight: .black))
                        .foregroundColor(.white)
                    Text(digits.map(String.init).joined(separator: "  ·  "))
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Text(store.t("Unlocked!", "已解锁！"))
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundColor(.white.opacity(0.95))
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 9)
                .background(Capsule().fill(StorybookTheme.leafGreen))
            } else {
                HStack(spacing: 16) {
                    ForEach(0..<3, id: \.self) { idx in
                        VStack(spacing: 6) {
                            Button { onStep(idx, 1) } label: {
                                Image(systemName: "chevron.up")
                                    .font(.system(size: 17, weight: .black))
                                    .foregroundColor(.white)
                                    .frame(width: 62, height: 34)
                                    .background(RoundedRectangle(cornerRadius: 11).fill(color))
                            }

                            Text("\(digits[idx])")
                                .font(.system(size: 32, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                                .frame(width: 64, height: 62)
                                .background(RoundedRectangle(cornerRadius: 13).fill(StorybookTheme.creamCanvas))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 13)
                                        .strokeBorder(color, lineWidth: 3)
                                )

                            Button { onStep(idx, -1) } label: {
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 17, weight: .black))
                                    .foregroundColor(.white)
                                    .frame(width: 62, height: 34)
                                    .background(RoundedRectangle(cornerRadius: 11).fill(color))
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - ROOM 1 MODALS (MY SUNNY BEDROOM)

    private var bedWindowView: some View {
        VStack(spacing: 14) {
            Text(store.t("Look outside your sunny bedroom window and count the birds at each birdhouse!", "望向阳光卧室窗外的树梢，数一数红、蓝、黄鸟屋各有几只小鸟！"))
                .font(.system(size: 14.5, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)
                .multilineTextAlignment(.center)

            HStack(spacing: 12) {
                birdHouseCard(title: KText("Red House", "红鸟屋"), bg: StorybookTheme.berryPink, count: 3)
                birdHouseCard(title: KText("Blue House", "蓝鸟屋"), bg: StorybookTheme.skyBlue, count: 5)
                birdHouseCard(title: KText("Yellow House", "黄鸟屋"), bg: StorybookTheme.honeyGold, count: 2)
            }
        }
    }

    private func birdHouseCard(title: KText, bg: Color, count: Int) -> some View {
        VStack(spacing: 8) {
            Text(store.t(title))
                .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Capsule().fill(bg))

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 32))], spacing: 6) {
                ForEach(0..<count, id: \.self) { _ in Text("🐦").font(.system(size: 26)) }
            }
            .frame(minHeight: 74)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(bg, lineWidth: 2.5))
    }

    private var bedPosterView: some View {
        VStack(spacing: 11) {
            Text(store.t("Your Study Desk Color-Mixing Art Poster!", "书桌上方贴着的混色艺术海报！"))
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)

            colorRow("🔴", "🟡", StorybookTheme.sunnyOrange, KText("ORANGE", "橙色"))
            colorRow("🔵", "🟡", StorybookTheme.leafGreen,   KText("GREEN", "绿色"))
            colorRow("🔴", "🔵", StorybookTheme.grapePurple, KText("PURPLE", "紫色"))
        }
    }

    private func colorRow(_ a: String, _ b: String, _ col: Color, _ nm: KText) -> some View {
        HStack(spacing: 14) {
            Text(a).font(.system(size: 26))
            Text("+").font(.system(size: 20, weight: .black))
            Text(b).font(.system(size: 26))
            Text("=").font(.system(size: 20, weight: .black))
            Text(store.t(nm))
                .font(.system(size: 14.5, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 15)
                .padding(.vertical, 6)
                .background(Capsule().fill(col))
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 14).fill(StorybookTheme.creamCanvas))
    }

    private var bedToyChestView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            if !s.chestUnlocked {
                Text(store.t("Enter the Red · Blue · Yellow bird counts from your bedroom window!", "输入卧室窗外 红 · 蓝 · 黄 鸟屋的小鸟数量！"))
                    .font(.system(size: 14.5, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }

            threeDigitLock(digits: s.chestDigits, unlocked: s.chestUnlocked, color: StorybookTheme.sunnyOrange) { idx, d in
                store.stepChestDigit(at: idx, delta: d)
            }

            if s.chestUnlocked {
                VStack(spacing: 10) {
                    if !s.chestLootTaken {
                        HStack(spacing: 22) {
                            KidsItemBadgeView(item: .acornTop, size: 50)
                            KidsItemBadgeView(item: .toyBattery, size: 50)
                        }
                        Button(store.t("Collect Key Handle & AA Battery!", "收下钥匙柄与5号小电池！")) {
                            store.collectChestLoot()
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                    } else {
                        Text(store.t("Toy chest treasures collected!", "玩具箱里的宝物都拿走啦！"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen.opacity(0.55), lineWidth: 2))
            }
        }
    }

    private var bedBookshelfView: some View {
        let s = store.state
        return VStack(spacing: 10) {
            // Reward card pinned at the VERY TOP once solved so Collect is immediately visible with zero scrolling!
            if s.patternSolved {
                HStack(spacing: 14) {
                    if !s.plugTaken {
                        KidsItemBadgeView(item: .rainbowPlug, size: 46)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(store.t("🎉 Secret Cubby Opened!", "🎉 实木书架暗格弹开啦！"))
                                .font(.system(size: 14, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.leafGreen)
                            Button(store.t("Take Night-Light Plug!", "拿取夜灯电源插头！")) {
                                store.collectRainbowPlug()
                            }
                            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                        }
                        Spacer(minLength: 0)
                    } else {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 22))
                            .foregroundColor(StorybookTheme.leafGreen)
                        Text(store.t("Bookshelf puzzle solved! Night-Light Plug is in your Backpack.", "书架找规律暗格已解开！「夜灯电源插头」已收入小书包。"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen, lineWidth: 2))
            } else {
                Text(store.t("Complete all 3 block patterns to open the bookshelf puzzle cubby!", "补全 3 排找规律，打开实木书架里的秘密暗格！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }

            patternRow(0, "⭐ 🟢 🔺 ⭐ 🟢 ❓", ["⭐", "🟢", "🔺"], 2)
            patternRow(1, "🍎 🍌 🍎 🍌 ❓", ["🍎", "🍌", "🍇"], 0)
            patternRow(2, "2 · 4 · 6 · ❓", ["7", "8", "9"], 1)
        }
    }

    private func patternRow(_ rowIdx: Int, _ prompt: String, _ options: [String], _ correctIdx: Int) -> some View {
        let picked = store.state.patternChoices[rowIdx]
        return HStack(spacing: 10) {
            Text(prompt)
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)
                .minimumScaleFactor(0.75)
                .lineLimit(1)

            Spacer(minLength: 6)

            HStack(spacing: 8) {
                ForEach(0..<options.count, id: \.self) { idx in
                    let isSel = picked == idx
                    Button {
                        store.pickPatternAnswer(row: rowIdx, choice: idx)
                    } label: {
                        Text(options[idx])
                            .font(.system(size: 19, weight: .black, design: .rounded))
                            .frame(width: 52, height: 40)
                            .background(RoundedRectangle(cornerRadius: 11).fill(isSel ? StorybookTheme.honeyGold : Color.white))
                            .overlay(
                                RoundedRectangle(cornerRadius: 11)
                                    .strokeBorder(isSel ? (idx == correctIdx ? StorybookTheme.leafGreen : StorybookTheme.berryPink) : StorybookTheme.woodBorder, lineWidth: 2.2)
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(store.state.patternSolved)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 14).fill(StorybookTheme.creamCanvas))
    }

    private var bedUnderBedView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color(red: 0.22, green: 0.16, blue: 0.12))
                    .frame(height: 102)
                    .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(StorybookTheme.woodBorder, lineWidth: 5))
                Text(s.knotHoleFished ? "✨" : "🔧✨")
                    .font(.system(size: 46))
            }
            if !s.knotHoleFished {
                Text(store.t("The lower half of your bedroom key rolled far under the wooden bed! Tap Toy Magnet below, then pull it out.", "卧室钥匙的下半截滚到了床底最深处！点一下下方小书包里的「马蹄小磁铁」把它吸出来吧。"))
                    .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
                Button(store.t("🧲 Reach Under Bed with Toy Magnet!", "🧲 用马蹄小磁铁吸出来！")) {
                    store.fishKnotHole()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.skyBlue, fg: .white))
            } else {
                Text(store.t("Got it! Combine Key Handle + Key Blade in your Backpack!", "太棒了！去小书包里把「钥匙柄」和「钥匙齿」拼合起来吧！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var bedNightLightView: some View {
        let s = store.state
        let equations = ["🔴 + 🟡", "🔵 + 🟡", "🔴 + 🔵"]
        let colorNames: [KText] = [KText("Pink", "粉色"), KText("Orange", "橙色"), KText("Green", "绿色"), KText("Purple", "紫色")]
        let palette: [Color] = [StorybookTheme.berryPink, StorybookTheme.sunnyOrange, StorybookTheme.leafGreen, StorybookTheme.grapePurple]

        return VStack(spacing: 12) {
            if s.rainbowSolved {
                Text(store.t("🌈 Night-Light synced! Your blue Bedroom Door latch clicked open!", "🌈 彩虹夜灯配对成功！1号墙卧室门智能锁扣已松开！"))
                    .font(.system(size: 14.5, weight: .heavy, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 12).fill(StorybookTheme.leafGreen.opacity(0.12)))
            }

            HStack(spacing: 10) {
                Button(s.batteryInserted ? store.t("🔋 AA Battery ✓", "🔋 电池已装 ✓") : store.t("Insert AA Battery", "装入5号小电池")) {
                    store.insertTreeBattery()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: s.batteryInserted ? StorybookTheme.leafGreen : StorybookTheme.honeyGold, fg: s.batteryInserted ? .white : StorybookTheme.cocoaInk))
                .disabled(s.batteryInserted)

                Button(s.plugInserted ? store.t("🔌 Plug Connected ✓", "🔌 插头已插 ✓") : store.t("Connect Night-Light Plug", "插入夜灯插头")) {
                    store.insertRainbowPlug()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: s.plugInserted ? StorybookTheme.leafGreen : StorybookTheme.skyBlue, fg: .white))
                .disabled(s.plugInserted)
            }

            if !s.rainbowSolved {
                Text(store.t("Tap each glowing bulb to match the Color Art Poster above your desk!", "点击三盏圆球灯泡，调出书桌混色海报对应的颜色！"))
                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 12) {
                ForEach(0..<3, id: \.self) { i in
                    let cv = s.lanternColors[i]
                    Button {
                        store.cycleLanternColor(at: i)
                    } label: {
                        VStack(spacing: 6) {
                            Text(equations[i]).font(.system(size: 16.5, weight: .bold))
                            Circle()
                                .fill(palette[cv])
                                .frame(width: 54, height: 54)
                                .overlay(Circle().strokeBorder(Color.white, lineWidth: 3))
                                .shadow(color: palette[cv].opacity(0.45), radius: 5)
                            Text(store.t(colorNames[cv]))
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: 14).fill(StorybookTheme.creamCanvas))
                    }
                    .buttonStyle(.plain)
                    .disabled(s.rainbowSolved)
                }
            }
        }
    }

    private var bedDoorView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            HStack(spacing: 12) {
                kidsCheckPill(label: KText("Smart Door Latch", "门锁夜灯同步"), ok: s.rainbowSolved)
                kidsCheckPill(label: KText("Brass Bedroom Key", "完整卧室钥匙"), ok: s.backpack.contains(.acornKey))
            }
            Button(store.t("🔑 Unlock Bedroom Door & Go Downstairs!", "🔑 用卧室钥匙开门吃早餐！")) {
                store.tryEscapeTreehouse()
            }
            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
        }
    }

    // MARK: - ROOM 2 MODALS (THE SUNNY CLASSROOM)

    private var clsChalkboardView: some View {
        VStack(spacing: 12) {
            Text(store.t("Solve the green chalkboard math riddle to find the Teacher's Supply Box code!", "算出绿黑板上的三道加法题，就能打开讲台粉色密码盒！"))
                .font(.system(size: 14.5, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)
                .multilineTextAlignment(.center)

            VStack(spacing: 8) {
                Text("🍎 Apple = 4    ✏️ Pencil = 3    📖 Book = 5")
                    .font(.system(size: 16, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                Divider().overlay(Color.white.opacity(0.3))
                Text("1st:  🍎 + ✏️  =  ?").font(.system(size: 17.5, weight: .bold, design: .rounded)).foregroundColor(StorybookTheme.honeyGold)
                Text("2nd:  📖 + ✏️  =  ?").font(.system(size: 17.5, weight: .bold, design: .rounded)).foregroundColor(StorybookTheme.honeyGold)
                Text("3rd:  🍎 + 📖  =  ?").font(.system(size: 17.5, weight: .bold, design: .rounded)).foregroundColor(StorybookTheme.honeyGold)
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color(red: 0.16, green: 0.30, blue: 0.24)))
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.woodBorder, lineWidth: 5))
        }
    }

    private var clsSupplyBoxView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            if !s.regUnlocked {
                Text(store.t("Enter the 3 chalkboard math sums to open the coral supply box!", "输入绿黑板三道加法的答案打开粉色密码盒！"))
                    .font(.system(size: 14.5, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }

            threeDigitLock(digits: s.regDigits, unlocked: s.regUnlocked, color: StorybookTheme.berryPink) { idx, d in
                store.stepRegisterDigit(at: idx, delta: d)
            }

            if s.regUnlocked {
                VStack(spacing: 10) {
                    if !s.regLootTaken {
                        HStack(spacing: 22) {
                            KidsItemBadgeView(item: .ovenMitt, size: 50)
                            KidsItemBadgeView(item: .starLeft, size: 50)
                        }
                        Button(store.t("Collect Safety Gloves & Hall Pass (Left)!", "收下科学隔热手套与左半星章！")) {
                            store.collectRegisterLoot()
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                    } else {
                        Text(store.t("Supply box emptied!", "讲台密码盒已拿空！"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen.opacity(0.55), lineWidth: 2))
            }
        }
    }

    private var clsXylophoneView: some View {
        let s = store.state
        let bars: [(color: Color, label: KText)] = [
            (StorybookTheme.berryPink,   KText("Pink", "粉")),
            (StorybookTheme.skyBlue,     KText("Blue", "蓝")),
            (StorybookTheme.honeyGold,   KText("Yellow", "黄")),
            (StorybookTheme.leafGreen,   KText("Green", "绿")),
            (StorybookTheme.grapePurple, KText("Purple", "紫"))
        ]
        return VStack(spacing: 12) {
            // Pin reward banner at the TOP once solved so Collect requires zero scrolling!
            if s.bellsSolved {
                HStack(spacing: 14) {
                    if !s.frostingTaken {
                        KidsItemBadgeView(item: .frostingBag, size: 46)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(store.t("🎉 Glass Display Lifted!", "🎉 音乐角玻璃罩打开啦！"))
                                .font(.system(size: 14, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.leafGreen)
                            Button(store.t("Take Blue Lab Solution!", "拿取蓝色实验液！")) {
                                store.collectFrostingBag()
                            }
                            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                        }
                        Spacer(minLength: 0)
                    } else {
                        Text(store.t("✅ Glass display unlocked! Blue Lab Solution collected.", "✅ 音乐角玻璃罩已打开！已收下蓝色实验液。"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen, lineWidth: 2))
            }

            HStack(spacing: 8) {
                Text(store.t("Music Stand Notes:", "乐谱架顺序："))
                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                Text("🩷  →  💛  →  💚  →  💙")
                    .font(.system(size: 20))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Capsule().fill(StorybookTheme.creamCanvas))

            HStack(alignment: .bottom, spacing: 10) {
                ForEach(0..<5, id: \.self) { i in
                    let lit = s.bellProgress.contains(i) || s.bellsSolved
                    Button {
                        store.tapCandyBell(i)
                    } label: {
                        VStack(spacing: 5) {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(bars[i].color)
                                .frame(width: 54, height: CGFloat(92 - i * 8))
                                .overlay(Text("🎵").font(.system(size: 21)))
                                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(lit ? StorybookTheme.cocoaInk : Color.white, lineWidth: lit ? 3.5 : 2))
                            Text(store.t(bars[i].label))
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var clsWarmCabinetView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            Text(s.ovenOpened ? "✨⭐✨" : "🔥 🌓 🔥")
                .font(.system(size: 46))
            if !s.ovenOpened {
                Text(store.t("The right half of the Golden Hall Pass is warming inside! Wear your Safety Gloves first so you don't burn your hands.", "金色通行星章的右半块正在科学恒温箱里！记得先点下方「科学隔热手套」保护小手哦。"))
                    .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
                Button(store.t("🧤 Open Safely with Safety Gloves!", "🧤 戴手套安全取出星章！")) {
                    store.openCookieOven()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.sunnyOrange, fg: .white))
            } else {
                Text(store.t("Combine both Hall Pass halves in your Backpack!", "快去小书包把两半通行星章拼合成完整金星章吧！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
            }
        }
    }

    private var clsBeakerView: some View {
        let s = store.state
        let vals = [2, 4, 5, 7]
        let sum = store.currentScoopSum

        return VStack(spacing: 11) {
            if s.mixerSolved {
                Text(store.t("🔔 11 mL Exact! The Classroom Hallway Door bell latch unlocked!", "🔔 精确 11 mL！1号墙教室大门的电铃锁扣已松开！"))
                    .font(.system(size: 14.5, weight: .heavy, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 12).fill(StorybookTheme.leafGreen.opacity(0.12)))
            }

            HStack(spacing: 10) {
                Button(s.whiskAttached ? store.t("🥄 Stir Spoon Ready ✓", "🥄 木勺已放 ✓") : store.t("Place Stir Spoon", "放入木质搅拌勺")) {
                    store.attachWhisk()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: s.whiskAttached ? StorybookTheme.leafGreen : StorybookTheme.honeyGold, fg: s.whiskAttached ? .white : StorybookTheme.cocoaInk))
                .disabled(s.whiskAttached)

                Button(s.frostingAttached ? store.t("🧪 Blue Solution ✓", "🧪 实验液已倒 ✓") : store.t("Pour Blue Lab Solution", "倒入蓝色实验液")) {
                    store.attachFrosting()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: s.frostingAttached ? StorybookTheme.leafGreen : StorybookTheme.skyBlue, fg: .white))
                .disabled(s.frostingAttached)
            }

            HStack(spacing: 12) {
                Text(store.t("Measure EXACTLY 11 mL:", "凑出刚好 11 mL："))
                    .font(.system(size: 14.5, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                Text("\(sum) / 11 mL")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(sum == 11 ? StorybookTheme.leafGreen : (sum > 11 ? StorybookTheme.berryPink : StorybookTheme.cocoaInk))
            }

            HStack(spacing: 10) {
                ForEach(0..<4, id: \.self) { i in
                    let on = s.scoopSelected[i]
                    Button {
                        store.toggleScoop(i)
                    } label: {
                        VStack(spacing: 3) {
                            Text("🧪").font(.system(size: 22))
                            Text("+\(vals[i]) mL")
                                .font(.system(size: 15, weight: .black, design: .rounded))
                                .foregroundColor(on ? .white : StorybookTheme.cocoaInk)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(RoundedRectangle(cornerRadius: 13).fill(on ? StorybookTheme.skyBlue : StorybookTheme.creamCanvas))
                        .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(StorybookTheme.skyBlue, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .disabled(s.mixerSolved)
                }
            }
        }
    }

    private var clsHallwayDoorView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            HStack(spacing: 12) {
                kidsCheckPill(label: KText("11 mL Science Bell", "科学量杯解锁"), ok: s.mixerSolved)
                kidsCheckPill(label: KText("Golden Hall Pass", "金色通行星章"), ok: s.backpack.contains(.starBadge))
            }
            Button(store.t("⭐ Tap Golden Hall Pass & Head to Recess!", "⭐ 刷金色通行星章打开教室大门！")) {
                store.tryEscapeBakery()
            }
            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.berryPink, fg: .white))
        }
    }

    // MARK: - ROOM 3 MODALS (FAMILY KITCHEN & LIVING ROOM)

    private var homSolarPosterView: some View {
        VStack(spacing: 10) {
            Text(store.t("Living Room Solar System Poster — Closest to Farthest from the Sun!", "客厅太阳系科普海报——离太阳由近到远的顺序！"))
                .font(.system(size: 14.5, weight: .heavy, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)
                .multilineTextAlignment(.center)

            VStack(spacing: 7) {
                planetRow("1", "☿", KText("Mercury (Closest!)", "水星（离太阳最近！）"))
                planetRow("3", "🌍", KText("Earth (Our Home!)", "地球（我们的家园！）"))
                planetRow("4", "🔴", KText("Mars (Red Planet)", "火星（红色星球）"))
                planetRow("6", "🪐", KText("Saturn (Famous Rings!)", "土星（漂亮光环！）"))
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color(red: 0.12, green: 0.16, blue: 0.36)))
        }
    }

    private func planetRow(_ num: String, _ emoji: String, _ name: KText) -> some View {
        HStack(spacing: 10) {
            Text("#\(num)")
                .font(.system(size: 13.5, weight: .black, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)
                .frame(width: 30, height: 30)
                .background(Circle().fill(StorybookTheme.honeyGold))
            Text(emoji).font(.system(size: 24))
            Text(store.t(name))
                .font(.system(size: 14.5, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(RoundedRectangle(cornerRadius: 11).fill(Color.white.opacity(0.08)))
    }

    private var homCuttingBoardView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            if !s.sandBrushed {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(red: 0.94, green: 0.86, blue: 0.72))
                    .frame(height: 100)
                    .overlay(Text("🍞  ☁️  ❓  ☁️").font(.system(size: 38)))
                Text(store.t("White flour covers 3 cookie-cutter marks! Select the Pastry Brush below to sweep it clean.", "白色面粉盖住了案板上的三块饼干压印！选中「厨房小毛刷」把面粉扫干净吧。"))
                    .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
                Button(store.t("🖌️ Sweep Flour with Pastry Brush!", "🖌️ 用厨房小毛刷扫开面粉！")) {
                    store.brushDinoSandbox()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.sunnyOrange, fg: .white))
            } else {
                Text(store.t("Count the shiny sugar dots stamped inside each cookie shape (Left → Right)!", "从左到右数一数三块饼干压印里的糖点数量！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
                HStack(spacing: 12) {
                    cookieDotCard(title: KText("Triangle", "三角饼干"), dots: 3)
                    cookieDotCard(title: KText("Star", "星星饼干"), dots: 5)
                    cookieDotCard(title: KText("Square", "方形饼干"), dots: 4)
                }
            }
        }
    }

    private func cookieDotCard(title: KText, dots: Int) -> some View {
        VStack(spacing: 8) {
            Text(store.t(title))
                .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 20))], spacing: 6) {
                ForEach(0..<dots, id: \.self) { _ in
                    Circle().fill(StorybookTheme.sunnyOrange).frame(width: 14, height: 14)
                }
            }
            .frame(minHeight: 48)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(red: 0.96, green: 0.90, blue: 0.78)))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(StorybookTheme.woodBorder, lineWidth: 2))
    }

    private var homKeySafeView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            if !s.lockerUnlocked {
                Text(store.t("Enter the 3 cookie dot counts from the Kitchen Cutting Board!", "输入厨房案板上三块饼干压印从左到右的点数！"))
                    .font(.system(size: 14.5, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }

            threeDigitLock(digits: s.lockerDigits, unlocked: s.lockerUnlocked, color: StorybookTheme.skyBlue) { idx, d in
                store.stepLockerDigit(at: idx, delta: d)
            }

            if s.lockerUnlocked {
                VStack(spacing: 10) {
                    if !s.lockerLootTaken {
                        HStack(spacing: 22) {
                            KidsItemBadgeView(item: .rocketRing, size: 50)
                            KidsItemBadgeView(item: .powerChip, size: 50)
                        }
                        Button(store.t("Collect Patio Key Ring & RC Car Battery!", "收下庭院钥匙环与遥控车电池组！")) {
                            store.collectLockerLoot()
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                    } else {
                        Text(store.t("Kitchen Key Safe emptied!", "蓝色厨房钥匙盒已拿空！"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen.opacity(0.55), lineWidth: 2))
            }
        }
    }

    private var homPlanetPlaqueView: some View {
        let s = store.state
        let cards: [(id: Int, emoji: String, name: KText)] = [
            (2, "🔴", KText("Mars", "火星")),
            (0, "☿",  KText("Mercury", "水星")),
            (3, "🪐", KText("Saturn", "土星")),
            (1, "🌍", KText("Earth", "地球"))
        ]
        return VStack(spacing: 12) {
            // Pin Collect reward at the TOP once solved so zero scrolling is ever needed!
            if s.planetsSolved {
                HStack(spacing: 14) {
                    if !s.crystalTaken {
                        KidsItemBadgeView(item: .rocketCrystal, size: 46)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(store.t("🎉 Cabinet Drawer Popped Open!", "🎉 展示柜暗屉弹开啦！"))
                                .font(.system(size: 14, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.leafGreen)
                            Button(store.t("Collect Key Star Charm!", "拿取钥匙星形挂饰！")) {
                                store.collectStarCrystal()
                            }
                            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                        }
                        Spacer(minLength: 0)
                    } else {
                        Text(store.t("✅ Cabinet drawer emptied! Key Star Charm collected.", "✅ 展示柜暗屉已拿空！已收下钥匙星形挂饰。"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen, lineWidth: 2))
            } else {
                Text(store.t("Press the 4 sculpted planets from CLOSEST to FARTHEST from the Sun!", "对照客厅星图，按离太阳由近到远的顺序按下这 4 颗行星！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 10) {
                ForEach(cards, id: \.id) { card in
                    let done = s.planetProgress.contains(card.id) || s.planetsSolved
                    Button {
                        store.tapPlanetButton(card.id)
                    } label: {
                        VStack(spacing: 6) {
                            Text(card.emoji).font(.system(size: 32))
                            Text(store.t(card.name))
                                .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                            if done {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(StorybookTheme.leafGreen)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 14).fill(done ? Color(red: 0.16, green: 0.34, blue: 0.32) : Color(red: 0.15, green: 0.20, blue: 0.42)))
                        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(done ? StorybookTheme.leafGreen : StorybookTheme.skyBlue, lineWidth: 2.2))
                    }
                    .buttonStyle(.plain)
                    .disabled(s.planetsSolved)
                }
            }
        }
    }

    private var homRcRugView: some View {
        let s = store.state
        return VStack(spacing: 12) {
            if s.codingSolved {
                Text(store.t("🌟 Star Switch Pressed! The Backyard Patio smart lock is ready!", "🌟 压下星星开关啦！1号墙法式玻璃后院门已解锁供电！"))
                    .font(.system(size: 14.5, weight: .heavy, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 12).fill(StorybookTheme.leafGreen.opacity(0.12)))
            } else if !s.chipInserted {
                HStack(spacing: 12) {
                    Text(store.t("Pop the RC Car Battery in to drive!", "装入电池启动红遥控车！"))
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.softCocoa)
                    Button(store.t("🔋 Insert RC Car Battery!", "🔋 装入遥控车电池组！")) {
                        store.insertPowerChip()
                    }
                    .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.grapePurple, fg: .white))
                }
            } else {
                Text(store.t("Steer your red RC Toy Car around the ABC blocks to press the Gold Star switch!", "点击方向键，遥控红色小车绕开 ABC 积木，压下右上角星星开关！"))
                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 20) {
                VStack(spacing: 5) {
                    ForEach(0..<4, id: \.self) { r in
                        HStack(spacing: 5) {
                            ForEach(0..<4, id: \.self) { c in
                                let isCar = (r == s.dinoRow && c == s.dinoCol)
                                let isStar = (r == 0 && c == 3)
                                let isBlock = TreehouseStore.dinoRocks.contains(r * 4 + c)
                                let tileBg: Color = ((r + c) % 2 == 0) ? StorybookTheme.creamCanvas : StorybookTheme.skyBlue.opacity(0.22)
                                ZStack {
                                    RoundedRectangle(cornerRadius: 9)
                                        .fill(isCar ? StorybookTheme.berryPink.opacity(0.25) : (isStar ? StorybookTheme.honeyGold.opacity(0.45) : tileBg))
                                        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(StorybookTheme.skyBlue.opacity(0.45), lineWidth: 1.5))
                                    if isCar {
                                        Text("🚗").font(.system(size: 26))
                                    } else if isStar {
                                        Text("⭐").font(.system(size: 24))
                                    } else if isBlock {
                                        Text("🧱").font(.system(size: 22))
                                    }
                                }
                                .frame(width: 50, height: 50)
                            }
                        }
                    }
                }

                VStack(spacing: 7) {
                    arrowBtn("arrow.up", dr: -1, dc: 0)
                    HStack(spacing: 7) {
                        arrowBtn("arrow.left", dr: 0, dc: -1)
                        arrowBtn("arrow.down", dr: 1, dc: 0)
                        arrowBtn("arrow.right", dr: 0, dc: 1)
                    }
                    if !s.codingSolved && s.chipInserted {
                        Button(store.t("Reset Car", "回到起点")) {
                            store.resetRoboDino()
                        }
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.softCocoa)
                        .padding(.top, 4)
                    }
                }
            }
        }
    }

    private func arrowBtn(_ icon: String, dr: Int, dc: Int) -> some View {
        Button {
            store.moveRoboDino(dr: dr, dc: dc)
        } label: {
            Image(systemName: icon)
                .font(.system(size: 19, weight: .black))
                .foregroundColor(.white)
                .frame(width: 46, height: 46)
                .background(RoundedRectangle(cornerRadius: 12).fill(StorybookTheme.grapePurple))
        }
        .disabled(!store.state.chipInserted || store.state.codingSolved)
        .opacity((!store.state.chipInserted || store.state.codingSolved) ? 0.4 : 1.0)
    }

    private var homPatioDoorView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            HStack(spacing: 12) {
                kidsCheckPill(label: KText("Rug Star Switch", "客厅星星开关"), ok: s.codingSolved)
                kidsCheckPill(label: KText("Backyard Patio Key", "完整后院门钥匙"), ok: s.backpack.contains(.rocketKey))
            }
            Button(store.t("🔑 Unlock French Patio Door & Join the Picnic!", "🔑 开门去阳光后院野餐！")) {
                store.tryEscapeDinoLab()
            }
            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.skyBlue, fg: .white))
        }
    }

    // MARK: - ROOM 4 MODALS (THE NEIGHBORHOOD LIBRARY)

    private var libClocksView: some View {
        VStack(spacing: 12) {
            Text(store.t("Read the hour shown on each sunny Library Wall Clock (Left → Right)!", "读出阅览室墙上三面挂钟分别是几点钟（从左到右）！"))
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)
                .multilineTextAlignment(.center)

            HStack(spacing: 12) {
                analogClockCard(title: KText("Red Clock", "红色挂钟"), accent: StorybookTheme.berryPink, hour: 2)
                analogClockCard(title: KText("Blue Clock", "蓝色挂钟"), accent: StorybookTheme.skyBlue, hour: 4)
                analogClockCard(title: KText("Yellow Clock", "黄色挂钟"), accent: StorybookTheme.honeyGold, hour: 8)
            }
        }
    }

    private func analogClockCard(title: KText, accent: Color, hour: Int) -> some View {
        let hourAngle = Double(hour % 12) * 30.0
        return VStack(spacing: 8) {
            Text(store.t(title))
                .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 3)
                .background(Capsule().fill(accent))

            ZStack {
                Circle()
                    .fill(Color.white)
                    .overlay(Circle().strokeBorder(accent, lineWidth: 5))
                ForEach(1...12, id: \.self) { n in
                    let rad = (Double(n) * 30.0 - 90.0) * .pi / 180.0
                    Text("\(n)")
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundColor(StorybookTheme.cocoaInk)
                        .offset(x: CGFloat(cos(rad)) * 34, y: CGFloat(sin(rad)) * 34)
                }
                // Minute hand straight up at 12
                RoundedRectangle(cornerRadius: 2)
                    .fill(StorybookTheme.softCocoa)
                    .frame(width: 3, height: 28)
                    .offset(y: -14)
                // Hour hand pointing cleanly to `hour`
                RoundedRectangle(cornerRadius: 2.5)
                    .fill(StorybookTheme.cocoaInk)
                    .frame(width: 4.5, height: 20)
                    .offset(y: -10)
                    .rotationEffect(.degrees(hourAngle))
                Circle()
                    .fill(accent)
                    .frame(width: 8, height: 8)
            }
            .frame(width: 96, height: 96)
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
    }

    private var libTinyBookView: some View {
        let s = store.state
        return VStack(spacing: 12) {
            if !s.libBookInspected {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(red: 0.98, green: 0.95, blue: 0.87))
                    .frame(height: 98)
                    .overlay(
                        VStack(spacing: 4) {
                            Text("📖").font(.system(size: 32))
                            Text("a · b · c · d  (tiny secret shelf note)")
                                .font(.system(size: 8.5, weight: .bold))
                                .foregroundColor(StorybookTheme.softCocoa.opacity(0.45))
                        }
                    )
                    .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.woodBorder, lineWidth: 2))
                Text(store.t("The print is super tiny! Tap Magnifying Glass below to zoom in and read it.", "绘本里的线索字实在太小啦！点选下方「黄铜放大镜」放大来看吧。"))
                    .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
                Button(store.t("🔍 Zoom In with Magnifying Glass!", "🔍 用放大镜放大看清！")) {
                    store.inspectTinyBook()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.grapePurple, fg: .white))
            } else {
                Text(store.t("Alphabetical Shelf Order (A → B → C → D):", "图书馆绘本字母归架顺序（A → B → C → D）："))
                    .font(.system(size: 14.5, weight: .black, design: .rounded))
                    .foregroundColor(StorybookTheme.cocoaInk)
                HStack(spacing: 10) {
                    tinyBookCard("A", "🦁", KText("Animals", "动物"), StorybookTheme.leafGreen)
                    tinyBookCard("B", "⛵", KText("Boats", "小船"), StorybookTheme.skyBlue)
                    tinyBookCard("C", "☁️", KText("Clouds", "云朵"), StorybookTheme.honeyGold)
                    tinyBookCard("D", "🦖", KText("Dinosaurs", "恐龙"), StorybookTheme.berryPink)
                }
            }
        }
    }

    private func tinyBookCard(_ letter: String, _ emoji: String, _ label: KText, _ bg: Color) -> some View {
        VStack(spacing: 4) {
            Text(letter)
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .frame(width: 26, height: 26)
                .background(Circle().fill(bg))
            Text(emoji).font(.system(size: 26))
            Text(store.t(label))
                .font(.system(size: 11.5, weight: .heavy, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 14).fill(StorybookTheme.creamCanvas))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(bg, lineWidth: 2))
    }

    private var libLockboxView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            if !s.libBoxUnlocked {
                Text(store.t("Enter the 3 wall clock hours (Red · Blue · Yellow) from Wall 1!", "输入1号墙红、蓝、黄三面挂钟显示的小时数！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }
            threeDigitLock(digits: s.libBoxDigits, unlocked: s.libBoxUnlocked, color: StorybookTheme.grapePurple) { idx, d in
                store.stepLibBoxDigit(at: idx, delta: d)
            }
            if s.libBoxUnlocked {
                VStack(spacing: 10) {
                    if !s.libBoxLootTaken {
                        HStack(spacing: 22) {
                            KidsItemBadgeView(item: .libBookTop, size: 50)
                            KidsItemBadgeView(item: .libStampInk, size: 50)
                        }
                        Button(store.t("Collect Bookmark Top & Stamp Ink!", "收下书签钥匙头与印章墨盒！")) {
                            store.collectLibBoxLoot()
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                    } else {
                        Text(store.t("Book Lockbox emptied!", "紫色密码箱已拿空！"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen.opacity(0.55), lineWidth: 2))
            }
        }
    }

    private var libBookSortView: some View {
        let s = store.state
        let books: [(id: Int, letter: String, emoji: String, title: KText, color: Color)] = [
            (2, "C", "☁️", KText("Clouds", "云朵"), StorybookTheme.honeyGold),
            (0, "A", "🦁", KText("Animals", "动物"), StorybookTheme.leafGreen),
            (3, "D", "🦖", KText("Dinosaurs", "恐龙"), StorybookTheme.berryPink),
            (1, "B", "⛵", KText("Boats", "小船"), StorybookTheme.skyBlue)
        ]
        return VStack(spacing: 12) {
            if s.libBookSolved {
                HStack(spacing: 14) {
                    if !s.libTasselTaken {
                        KidsItemBadgeView(item: .libBookTassel, size: 46)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(store.t("🎉 Secret Shelf Drawer Opened!", "🎉 书柜暗屉弹开啦！"))
                                .font(.system(size: 14, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.leafGreen)
                            Button(store.t("Collect Golden Tassel!", "拿取金色书签穗！")) {
                                store.collectLibTassel()
                            }
                            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                        }
                        Spacer(minLength: 0)
                    } else {
                        Text(store.t("✅ Books sorted A–D! Golden Tassel collected.", "✅ 绘本已按 A–D 排好！已收下金色书签穗。"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen, lineWidth: 2))
            } else {
                Text(store.t("Tap the 4 storybooks in Alphabetical Order (A → B → C → D)!", "按字母表顺序（A → B → C → D）依次点击 4 本彩色绘本！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 10) {
                ForEach(books, id: \.id) { bk in
                    let done = s.libBookProgress.contains(bk.id) || s.libBookSolved
                    Button {
                        store.tapLibBook(bk.id)
                    } label: {
                        VStack(spacing: 5) {
                            Text(bk.letter)
                                .font(.system(size: 15, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Color.black.opacity(0.22)))
                            Text(bk.emoji).font(.system(size: 32))
                            Text(store.t(bk.title))
                                .font(.system(size: 12, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                            if done {
                                Image(systemName: "checkmark.circle.fill").foregroundColor(.white)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 14).fill(bk.color))
                        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(done ? StorybookTheme.cocoaInk : Color.white, lineWidth: done ? 3 : 2))
                    }
                    .buttonStyle(.plain)
                    .disabled(s.libBookSolved)
                }
            }
        }
    }

    private var libCheckoutView: some View {
        let s = store.state
        return VStack(spacing: 10) {
            if s.libCheckoutSolved {
                Text(store.t("🟣 Stamped! The Arched Oak Courtyard Door latch unlocked!", "🟣 还书盖章成功！1号墙橡木花园门智能锁已松开！"))
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 12).fill(StorybookTheme.leafGreen.opacity(0.12)))
            } else {
                HStack(spacing: 10) {
                    Button(s.libInkInserted ? store.t("🟣 Stamp Ink Ready ✓", "🟣 印章墨盒已装 ✓") : store.t("Load Library Stamp Ink", "装入图书馆印章墨盒")) {
                        store.insertLibInk()
                    }
                    .buttonStyle(KidsBouncyButtonStyle(bg: s.libInkInserted ? StorybookTheme.leafGreen : StorybookTheme.grapePurple, fg: .white))
                    .disabled(s.libInkInserted)
                }
            }

            libOppositeRow(0, KText("🔥 Hot ↔", "🔥 热 ↔"), [KText("❄️ Cold", "❄️ 冷"), KText("☀️ Warm", "☀️ 暖"), KText("⚡ Fast", "⚡ 快")], 0)
            libOppositeRow(1, KText("🦒 Tall ↔", "🦒 高 ↔"), [KText("🐘 Big", "🐘 大"), KText("🐭 Short", "🐭 矮"), KText("🦁 Loud", "🦁 响")], 1)
            libOppositeRow(2, KText("☀️ Day ↔", "☀️ 白天 ↔"), [KText("☁️ Cloud", "☁️ 云"), KText("🌈 Sky", "🌈 天空"), KText("🌙 Night", "🌙 黑夜")], 2)
        }
    }

    private func libOppositeRow(_ rowIdx: Int, _ prompt: KText, _ options: [KText], _ correctIdx: Int) -> some View {
        let picked = store.state.libOppositeChoices[rowIdx]
        return HStack(spacing: 8) {
            Text(store.t(prompt))
                .font(.system(size: 15.5, weight: .black, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)
                .lineLimit(1)
            Spacer(minLength: 4)
            HStack(spacing: 7) {
                ForEach(0..<options.count, id: \.self) { idx in
                    let isSel = picked == idx
                    Button {
                        store.pickLibOpposite(row: rowIdx, choice: idx)
                    } label: {
                        Text(store.t(options[idx]))
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .foregroundColor(StorybookTheme.cocoaInk)
                            .padding(.horizontal, 10)
                            .frame(height: 36)
                            .background(RoundedRectangle(cornerRadius: 10).fill(isSel ? StorybookTheme.honeyGold : Color.white))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .strokeBorder(isSel ? (idx == correctIdx ? StorybookTheme.leafGreen : StorybookTheme.berryPink) : StorybookTheme.woodBorder, lineWidth: 2)
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(store.state.libCheckoutSolved)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 13).fill(StorybookTheme.creamCanvas))
    }

    private var libExitDoorView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            HStack(spacing: 12) {
                kidsCheckPill(label: KText("Checkout Stamp", "还书印章解锁"), ok: s.libCheckoutSolved)
                kidsCheckPill(label: KText("Golden Bookmark Key", "完整金色书签钥匙"), ok: s.backpack.contains(.libKey))
            }
            Button(store.t("🔑 Unlock Oak Door & Join Storytime!", "🔑 打开橡木花园门听故事会！")) {
                store.tryEscapeLibrary()
            }
            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.grapePurple, fg: .white))
        }
    }

    // MARK: - ROOM 5 MODALS (THE SUNNY GREENHOUSE)

    private var grnPetalChartView: some View {
        VStack(spacing: 12) {
            Text(store.t("Count the leaves or petals on each sunlit Greenhouse windowsill pot!", "数一数温室窗台三盆小植物各有几片叶子或花瓣！"))
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)
                .multilineTextAlignment(.center)

            HStack(spacing: 12) {
                plantCountCard(title: KText("Clover", "幸运草"), icon: "🍀", count: 4, bg: StorybookTheme.leafGreen)
                plantCountCard(title: KText("Daisy", "小雏菊"), icon: "🌼", count: 6, bg: StorybookTheme.honeyGold)
                plantCountCard(title: KText("Sprout", "小嫩芽"), icon: "🌱", count: 3, bg: StorybookTheme.skyBlue)
            }
        }
    }

    private func plantCountCard(title: KText, icon: String, count: Int, bg: Color) -> some View {
        VStack(spacing: 8) {
            Text(store.t(title))
                .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Capsule().fill(bg))
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 30))], spacing: 6) {
                ForEach(0..<count, id: \.self) { _ in Text(icon).font(.system(size: 24)) }
            }
            .frame(minHeight: 68)
        }
        .padding(11)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 15).fill(StorybookTheme.creamCanvas))
        .overlay(RoundedRectangle(cornerRadius: 15).strokeBorder(bg, lineWidth: 2.2))
    }

    private var grnSeedlingsView: some View {
        let s = store.state
        return VStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(red: 0.90, green: 0.82, blue: 0.68))
                .frame(height: 98)
                .overlay(Text(s.grnSeedlingsWatered ? "🌱  🌿✨  🌱" : "🪴  🏜️  🪴").font(.system(size: 42)))
            if !s.grnSeedlingsWatered {
                Text(store.t("These tiny pots are super dry! Select your Green Watering Can below to help them sprout.", "这三个小花盆的泥土干巴巴的！选中下方「薄荷绿洒水壶」浇浇水吧。"))
                    .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
                Button(store.t("🚿 Water Seedlings with Watering Can!", "🚿 用小洒水壶给幼苗浇水！")) {
                    store.waterSeedlings()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
            } else {
                Text(store.t("Lush sprouts! Combine Sunflower Ring + Leaf Key Stem in your Backpack!", "发芽啦！去小书包把「向日葵钥匙环」和「绿叶钥匙杆」拼合起来吧！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var grnSeedBoxView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            if !s.grnBoxUnlocked {
                Text(store.t("Enter the Clover · Daisy · Sprout counts from the Wall 1 windowsill!", "输入1号墙窗台 幸运草 · 小雏菊 · 小嫩芽 的数量！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }
            threeDigitLock(digits: s.grnBoxDigits, unlocked: s.grnBoxUnlocked, color: StorybookTheme.hex("1FA389")) { idx, d in
                store.stepGrnBoxDigit(at: idx, delta: d)
            }
            if s.grnBoxUnlocked {
                VStack(spacing: 10) {
                    if !s.grnBoxLootTaken {
                        HStack(spacing: 22) {
                            KidsItemBadgeView(item: .sunKeyRing, size: 50)
                            KidsItemBadgeView(item: .solarCell, size: 50)
                        }
                        Button(store.t("Collect Sunflower Ring & Solar Cell!", "收下向日葵钥匙环与太阳能电池片！")) {
                            store.collectGrnBoxLoot()
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                    } else {
                        Text(store.t("Seed Lockbox emptied!", "青绿色种子密码盒已拿空！"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen.opacity(0.55), lineWidth: 2))
            }
        }
    }

    private var grnLifeCycleView: some View {
        let s = store.state
        let stages: [(id: Int, emoji: String, name: KText)] = [
            (2, "🫛", KText("Chrysalis", "蝶蛹")),
            (0, "🥚", KText("Egg", "蝴蝶卵")),
            (3, "🦋", KText("Butterfly", "成虫蝴蝶")),
            (1, "🐛", KText("Caterpillar", "毛毛虫"))
        ]
        return VStack(spacing: 12) {
            if s.grnCycleSolved {
                HStack(spacing: 14) {
                    if !s.grnValveTaken {
                        KidsItemBadgeView(item: .waterValve, size: 46)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(store.t("🎉 Nature Drawer Popped Open!", "🎉 蝴蝶科普板暗屉打开啦！"))
                                .font(.system(size: 14, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.leafGreen)
                            Button(store.t("Take Brass Water Valve!", "拿取黄铜水管阀门！")) {
                                store.collectWaterValve()
                            }
                            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                        }
                        Spacer(minLength: 0)
                    } else {
                        Text(store.t("✅ Butterfly life cycle mastered! Water Valve collected.", "✅ 蝴蝶成长四阶段完成！已收下黄铜阀门。"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen, lineWidth: 2))
            } else {
                Text(store.t("Tap the 4 Butterfly Life-Cycle stages in real nature order (Stage 1 → 4)!", "按真实自然成长顺序（第 1 → 4 阶段）依次点击蝴蝶蜕变过程！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 10) {
                ForEach(stages, id: \.id) { st in
                    let done = s.grnCycleProgress.contains(st.id) || s.grnCycleSolved
                    Button {
                        store.tapButterflyStage(st.id)
                    } label: {
                        VStack(spacing: 5) {
                            Text(st.emoji).font(.system(size: 32))
                            Text(store.t(st.name))
                                .font(.system(size: 12, weight: .heavy, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                            if done {
                                Image(systemName: "checkmark.circle.fill").foregroundColor(StorybookTheme.leafGreen)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 14).fill(done ? StorybookTheme.leafGreen.opacity(0.18) : StorybookTheme.creamCanvas))
                        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(done ? StorybookTheme.leafGreen : StorybookTheme.hex("1FA389"), lineWidth: 2.2))
                    }
                    .buttonStyle(.plain)
                    .disabled(s.grnCycleSolved)
                }
            }
        }
    }

    private var grnWaterTankView: some View {
        let s = store.state
        let vals = [2, 5, 8, 10]
        let sum = store.currentGrnBucketSum

        return VStack(spacing: 11) {
            if s.grnTankSolved {
                Text(store.t("💧 Exactly 15 L! The Sliding Glass Greenhouse Door is unlocked!", "💧 精确 15 L！1号墙玻璃温室大门的太阳能锁已松开！"))
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 12).fill(StorybookTheme.leafGreen.opacity(0.12)))
            }

            HStack(spacing: 10) {
                Button(s.grnSolarInserted ? store.t("☀️ Solar Cell Ready ✓", "☀️ 太阳能已装 ✓") : store.t("Attach Solar Cell", "装上太阳能电池片")) {
                    store.insertSolarCell()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: s.grnSolarInserted ? StorybookTheme.leafGreen : StorybookTheme.honeyGold, fg: s.grnSolarInserted ? .white : StorybookTheme.cocoaInk))
                .disabled(s.grnSolarInserted)

                Button(s.grnValveInserted ? store.t("⚙️ Water Valve Ready ✓", "⚙️ 阀门已装 ✓") : store.t("Attach Water Valve", "拧上黄铜阀门")) {
                    store.insertWaterValve()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: s.grnValveInserted ? StorybookTheme.leafGreen : StorybookTheme.hex("1FA389"), fg: .white))
                .disabled(s.grnValveInserted)
            }

            HStack(spacing: 12) {
                Text(store.t("Fill Tank to EXACTLY 15 L:", "凑出刚好 15 L 雨水："))
                    .font(.system(size: 14.5, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                Text("\(sum) / 15 L")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(sum == 15 ? StorybookTheme.leafGreen : (sum > 15 ? StorybookTheme.berryPink : StorybookTheme.cocoaInk))
            }

            HStack(spacing: 10) {
                ForEach(0..<4, id: \.self) { i in
                    let on = s.grnBucketsSelected[i]
                    Button {
                        store.toggleGrnBucket(i)
                    } label: {
                        VStack(spacing: 3) {
                            Text("🪣").font(.system(size: 22))
                            Text("+\(vals[i]) L")
                                .font(.system(size: 15, weight: .black, design: .rounded))
                                .foregroundColor(on ? .white : StorybookTheme.cocoaInk)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(RoundedRectangle(cornerRadius: 13).fill(on ? StorybookTheme.hex("1FA389") : StorybookTheme.creamCanvas))
                        .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(StorybookTheme.hex("1FA389"), lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .disabled(s.grnTankSolved)
                }
            }
        }
    }

    private var grnExitDoorView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            HStack(spacing: 12) {
                kidsCheckPill(label: KText("15 L Solar Tank", "15 L 太阳能蓄水"), ok: s.grnTankSolved)
                kidsCheckPill(label: KText("Sunflower Garden Key", "完整向日葵钥匙"), ok: s.backpack.contains(.sunKey))
            }
            Button(store.t("🔑 Slide Open Greenhouse Door to the Orchard!", "🔑 拉开玻璃温室门去看蝴蝶！")) {
                store.tryEscapeGreenhouse()
            }
            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.hex("1FA389"), fg: .white))
        }
    }

    // MARK: - ROOM 6 MODALS (FAMILY ART & MUSIC STUDIO)

    private var artShapeChartView: some View {
        VStack(spacing: 12) {
            Text(store.t("Count how many straight sides each painted geometric shape has!", "数一数画廊三幅几何画里每个图形各有几条边！"))
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)
                .multilineTextAlignment(.center)

            HStack(spacing: 12) {
                shapeCanvasCard(title: KText("Triangle", "三角形"), symbol: "triangle.fill", color: StorybookTheme.berryPink)
                shapeCanvasCard(title: KText("Pentagon", "五边形"), symbol: "pentagon.fill", color: StorybookTheme.hex("1FA389"))
                shapeCanvasCard(title: KText("Hexagon", "六边形"), symbol: "hexagon.fill", color: StorybookTheme.honeyGold)
            }
        }
    }

    private func shapeCanvasCard(title: KText, symbol: String, color: Color) -> some View {
        VStack(spacing: 10) {
            Text(store.t(title))
                .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Capsule().fill(color))
            Image(systemName: symbol)
                .font(.system(size: 52))
                .foregroundColor(color)
                .frame(height: 66)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 15).fill(StorybookTheme.creamCanvas))
        .overlay(RoundedRectangle(cornerRadius: 15).strokeBorder(color, lineWidth: 2.2))
    }

    private var artRibbonTubeView: some View {
        let s = store.state
        return VStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(red: 0.93, green: 0.85, blue: 0.72))
                .frame(height: 98)
                .overlay(Text(s.artRibbonSnipped ? "✨ 🗝️ ✨" : "🎁 🎀 🎁").font(.system(size: 42)))
            if !s.artRibbonSnipped {
                Text(store.t("A red satin ribbon holds the Art Tube shut! Select Craft Scissors below to snip it open.", "一根红丝带把画筒绑得紧紧的！点选下方「儿童手工剪刀」剪开它吧。"))
                    .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
                Button(store.t("✂️ Snip Ribbon with Craft Scissors!", "✂️ 用手工剪刀剪开红丝带！")) {
                    store.snipArtRibbon()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.sunnyOrange, fg: .white))
            } else {
                Text(store.t("Snipped open! Combine Palette Key Head + Brass Key Shaft in your Backpack!", "剪开啦！去小书包把「调色盘钥匙头」和「黄铜钥匙杆」拼合起来吧！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var artPaintBoxView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            if !s.artBoxUnlocked {
                Text(store.t("Enter the side counts for Triangle · Pentagon · Hexagon from Wall 1!", "输入1号墙 三角形 · 五边形 · 六边形 的边数！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }
            threeDigitLock(digits: s.artBoxDigits, unlocked: s.artBoxUnlocked, color: StorybookTheme.skyBlue) { idx, d in
                store.stepArtBoxDigit(at: idx, delta: d)
            }
            if s.artBoxUnlocked {
                VStack(spacing: 10) {
                    if !s.artBoxLootTaken {
                        HStack(spacing: 22) {
                            KidsItemBadgeView(item: .artKeyHead, size: 50)
                            KidsItemBadgeView(item: .goldMosaic, size: 50)
                        }
                        Button(store.t("Collect Palette Head & Gold Mosaic Tile!", "收下调色盘钥匙头与金色马赛克砖！")) {
                            store.collectArtBoxLoot()
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                    } else {
                        Text(store.t("Paint Lockbox emptied!", "天蓝色颜料箱已拿空！"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen.opacity(0.55), lineWidth: 2))
            }
        }
    }

    private var artPianoView: some View {
        let s = store.state
        let keys: [(note: String, solfege: String, color: Color)] = [
            ("C",  "Do", StorybookTheme.berryPink),
            ("D",  "Re", StorybookTheme.sunnyOrange),
            ("E",  "Mi", StorybookTheme.honeyGold),
            ("G",  "Sol", StorybookTheme.leafGreen),
            ("C5", "Do↑", StorybookTheme.skyBlue)
        ]
        return VStack(spacing: 12) {
            if s.artPianoSolved {
                HStack(spacing: 14) {
                    if !s.artPlugTaken {
                        KidsItemBadgeView(item: .studioPlug, size: 46)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(store.t("🎉 Piano Bench Popped Open!", "🎉 琴凳暗格弹开啦！"))
                                .font(.system(size: 14, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.leafGreen)
                            Button(store.t("Take Studio Light Plug!", "拿取画室灯箱插头！")) {
                                store.collectStudioPlug()
                            }
                            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                        }
                        Spacer(minLength: 0)
                    } else {
                        Text(store.t("✅ Melody played! Studio Light Plug collected.", "✅ 旋律弹奏完成！已收下画室灯箱插头。"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen, lineWidth: 2))
            }

            HStack(spacing: 8) {
                Text(store.t("Sheet Music:", "乐谱："))
                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                Text("Do (C) → Mi (E) → Sol (G) → Do↑ (C5)")
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundColor(StorybookTheme.sunnyOrange)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Capsule().fill(StorybookTheme.creamCanvas))

            HStack(spacing: 8) {
                ForEach(0..<keys.count, id: \.self) { i in
                    let lit = s.artPianoProgress.contains(i) || s.artPianoSolved
                    Button {
                        store.tapArtPiano(i)
                    } label: {
                        VStack(spacing: 6) {
                            Spacer()
                            Text(keys[i].solfege)
                                .font(.system(size: 14, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(keys[i].color))
                            Text(keys[i].note)
                                .font(.system(size: 12, weight: .heavy, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                        }
                        .padding(.bottom, 10)
                        .frame(maxWidth: .infinity)
                        .frame(height: 102)
                        .background(RoundedRectangle(cornerRadius: 12).fill(lit ? keys[i].color.opacity(0.22) : Color.white))
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(lit ? StorybookTheme.cocoaInk : keys[i].color, lineWidth: lit ? 3 : 2))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var artSymmetryView: some View {
        let s = store.state
        let leftIcons = ["⭐", "💎", "🌈"]
        let options = ["☀️", "⭐", "💎", "🌈"]

        return VStack(spacing: 11) {
            if s.artMosaicSolved {
                Text(store.t("✨ Perfect Mirror Symmetry! The Studio Balcony Door unlocked!", "✨ 完美镜面对称！1号墙薄荷绿画室门已亮灯解锁！"))
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 12).fill(StorybookTheme.leafGreen.opacity(0.12)))
            }

            HStack(spacing: 10) {
                Button(s.artTileInserted ? store.t("🟨 Gold Tile Ready ✓", "🟨 马赛克砖已装 ✓") : store.t("Place Gold Mosaic Tile", "镶入金色马赛克砖")) {
                    store.insertGoldMosaic()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: s.artTileInserted ? StorybookTheme.leafGreen : StorybookTheme.honeyGold, fg: s.artTileInserted ? .white : StorybookTheme.cocoaInk))
                .disabled(s.artTileInserted)

                Button(s.artPlugInserted ? store.t("🔌 Light Plug Ready ✓", "🔌 灯箱已通电 ✓") : store.t("Connect Light Plug", "插入画室灯箱插头")) {
                    store.insertStudioPlug()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: s.artPlugInserted ? StorybookTheme.leafGreen : StorybookTheme.skyBlue, fg: .white))
                .disabled(s.artPlugInserted)
            }

            if !s.artMosaicSolved {
                Text(store.t("Tap each Right tile to mirror the Left stained-glass side!", "点击右侧马赛克方格，让它和左侧彩绘形成完美镜面对称！"))
                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }

            VStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { row in
                    let curOpt = s.artMirrorTiles[row]
                    let match = curOpt == (row + 1)
                    HStack(spacing: 16) {
                        Text(leftIcons[row])
                            .font(.system(size: 28))
                            .frame(width: 72, height: 48)
                            .background(RoundedRectangle(cornerRadius: 12).fill(StorybookTheme.honeyGold.opacity(0.26)))
                            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(StorybookTheme.honeyGold, lineWidth: 2))

                        Rectangle()
                            .fill(StorybookTheme.sunnyOrange)
                            .frame(width: 4, height: 46)
                            .clipShape(Capsule())

                        Button {
                            store.cycleArtMirrorTile(at: row)
                        } label: {
                            Text(options[curOpt])
                                .font(.system(size: 28))
                                .frame(width: 72, height: 48)
                                .background(RoundedRectangle(cornerRadius: 12).fill(match ? StorybookTheme.leafGreen.opacity(0.22) : Color.white))
                                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(match ? StorybookTheme.leafGreen : StorybookTheme.woodBorder, lineWidth: 2.5))
                        }
                        .buttonStyle(.plain)
                        .disabled(s.artMosaicSolved)
                    }
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
        }
    }

    private var artExitDoorView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            HStack(spacing: 12) {
                kidsCheckPill(label: KText("Mirror Mosaic", "镜面对称彩绘"), ok: s.artMosaicSolved)
                kidsCheckPill(label: KText("Master Artist Key", "完整艺术画室钥匙"), ok: s.backpack.contains(.artKey))
            }
            Button(store.t("🔑 Open Studio Balcony Door for the Art Show!", "🔑 打开画室阳台门参加艺术展！")) {
                store.tryEscapeArtStudio()
            }
            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.hex("F08C00"), fg: .white))
        }
    }

    // MARK: - ROOM 7 MODALS (THE CORNER BAKERY)

    private var bakDisplayCaseView: some View {
        VStack(spacing: 12) {
            Text(store.t("Count each row of freshly baked treats in the glass pastry case!", "数一数玻璃甜品橱窗里三层点心各有多少个！"))
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)
                .multilineTextAlignment(.center)

            HStack(spacing: 12) {
                plantCountCard(title: KText("Pink Donuts", "粉甜甜圈"), icon: "🍩", count: 5, bg: StorybookTheme.berryPink)
                plantCountCard(title: KText("Cupcakes", "樱桃蛋糕"), icon: "🧁", count: 3, bg: StorybookTheme.woodBorder)
                plantCountCard(title: KText("Croissants", "黄金可颂"), icon: "🥐", count: 6, bg: StorybookTheme.sunnyOrange)
            }
        }
    }

    private var bakFlourBoardView: some View {
        let s = store.state
        return VStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(red: 0.96, green: 0.91, blue: 0.82))
                .frame(height: 100)
                .overlay(
                    Group {
                        if s.bakBoardBrushed {
                            VStack(spacing: 5) {
                                Text("🍰 " + store.t("Cake Stand: 2/8 → 8/8 (1 Whole Cake)", "蛋糕拼盘：2/8 补满到 8/8（1整个蛋糕）"))
                                    .font(.system(size: 14, weight: .black, design: .rounded))
                                    .foregroundColor(StorybookTheme.cocoaInk)
                                Text("🪙 " + store.t("Cash Register Total: 45¢", "收银机收款金额：45¢"))
                                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                                    .foregroundColor(StorybookTheme.hex("E65A8C"))
                            }
                        } else {
                            Text("☁️  ⭐  ☁️").font(.system(size: 40))
                        }
                    }
                )
            if !s.bakBoardBrushed {
                Text(store.t("White baking flour covers the prep board! Select your Blue Pastry Brush below to dust it off.", "白面粉盖住了案板上的烘焙笔记！先选中下方「蓝色硅胶烘焙刷」扫开吧。"))
                    .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
                Button(store.t("🖌️ Dust Flour Off with Pastry Brush!", "🖌️ 用蓝色烘焙刷刷开面粉！")) {
                    store.brushBakeryBoard()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.hex("E65A8C"), fg: .white))
            } else {
                Text(store.t("Clue saved to your Clue Stickers! Check the Cake Stand on Wall 3 & Register on Wall 4.", "线索已贴进贴纸本！快去3号墙拼蛋糕、4号墙收银机吧！"))
                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var bakRecipeBoxView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            if !s.bakBoxUnlocked {
                Text(store.t("Enter the Donuts · Cupcakes · Croissants counts from Wall 1's Pastry Case!", "输入1号墙甜品橱窗 甜甜圈 · 樱桃蛋糕 · 可颂 的数量！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }
            threeDigitLock(digits: s.bakBoxDigits, unlocked: s.bakBoxUnlocked, color: StorybookTheme.hex("E65A8C")) { idx, d in
                store.stepBakBoxDigit(at: idx, delta: d)
            }
            if s.bakBoxUnlocked {
                VStack(spacing: 10) {
                    if !s.bakBoxLootTaken {
                        HStack(spacing: 22) {
                            KidsItemBadgeView(item: .pretzelRing, size: 50)
                            KidsItemBadgeView(item: .receiptRoll, size: 50)
                        }
                        Button(store.t("Collect Pretzel Bow & Receipt Roll!", "收下椒盐钥匙头与粉色纸卷！")) {
                            store.collectBakBoxLoot()
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                    } else {
                        Text(store.t("Pink Recipe Lockbox emptied!", "粉色配方密码盒已拿空！"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen.opacity(0.55), lineWidth: 2))
            }
        }
    }

    private var bakCakeFractionView: some View {
        let s = store.state
        let sliceVals = [1, 2, 3, 5]
        let cur = store.currentBakEighths
        return VStack(spacing: 11) {
            if s.bakCakeSolved {
                HStack(spacing: 14) {
                    if !s.bakStemTaken {
                        KidsItemBadgeView(item: .brassStem, size: 46)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(store.t("🎉 8/8 = 1 Whole Cake! Drawer Opened!", "🎉 8/8 = 1 整个大蛋糕！暗屉弹开啦！"))
                                .font(.system(size: 14, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.leafGreen)
                            Button(store.t("Collect Brass Key Blade!", "拿取黄铜钥匙齿！")) {
                                store.collectBakStem()
                            }
                            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                        }
                        Spacer(minLength: 0)
                    } else {
                        Text(store.t("✅ Whole 8/8 cake complete! Brass Key Blade collected.", "✅ 8/8 完整蛋糕已拼好！已收下黄铜钥匙齿。"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen, lineWidth: 2))
            } else {
                Text(store.t("The stand starts with 2/8 of a cake — tap slice plates to build exactly 8/8 (1 Whole Cake)!", "蛋糕盘已有 2/8 块蛋糕 — 点选下方蛋糕片拼满正好 8/8（1 整个蛋糕）！"))
                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 14) {
                HStack(spacing: 4) {
                    ForEach(0..<8, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 4)
                            .fill(i < min(cur, 8) ? (cur == 8 ? StorybookTheme.leafGreen : StorybookTheme.hex("E65A8C")) : StorybookTheme.woodBorder.opacity(0.22))
                            .frame(width: 24, height: 26)
                    }
                }
                Text("\(cur) / 8")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundColor(cur == 8 ? StorybookTheme.leafGreen : (cur > 8 ? StorybookTheme.berryPink : StorybookTheme.cocoaInk))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 14).fill(StorybookTheme.creamCanvas))

            HStack(spacing: 10) {
                ForEach(0..<4, id: \.self) { idx in
                    let sel = s.bakSlicesSelected[idx]
                    Button {
                        store.toggleBakSlice(idx)
                    } label: {
                        VStack(spacing: 3) {
                            Text("🍰").font(.system(size: 24))
                            Text("+\(sliceVals[idx])/8")
                                .font(.system(size: 16, weight: .black, design: .rounded))
                                .foregroundColor(sel ? .white : StorybookTheme.cocoaInk)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(RoundedRectangle(cornerRadius: 13).fill(sel ? StorybookTheme.hex("E65A8C") : StorybookTheme.creamCanvas))
                        .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(StorybookTheme.hex("E65A8C"), lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .disabled(s.bakCakeSolved)
                }
            }
        }
    }

    private var bakRegisterView: some View {
        let s = store.state
        return VStack(spacing: 11) {
            if s.bakRegisterSolved {
                Text(store.t("🪙 Cha-ching! 45¢ paid — the Mint Bakery Door bolt unlocked!", "🪙 叮当！正好 45¢ 收银完成，1号墙薄荷绿店门门栓已松开！"))
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 12).fill(StorybookTheme.leafGreen.opacity(0.12)))
            } else {
                HStack(spacing: 10) {
                    Button(s.bakReceiptInserted ? store.t("🧾 Receipt Roll Loaded ✓", "🧾 收银纸卷已装 ✓") : store.t("Load Pink Receipt Roll", "装入粉色收银纸卷")) {
                        store.insertReceiptRoll()
                    }
                    .buttonStyle(KidsBouncyButtonStyle(bg: s.bakReceiptInserted ? StorybookTheme.leafGreen : StorybookTheme.hex("E65A8C"), fg: .white))
                    .disabled(s.bakReceiptInserted)

                    Button(store.t("↺ Clear Coins", "↺ 零钱清零")) {
                        store.clearBakCoins()
                    }
                    .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.creamCanvas, fg: StorybookTheme.cocoaInk))
                    .disabled(s.bakCoinCents == 0)
                }
            }

            HStack(spacing: 16) {
                Text("🪙 \(s.bakCoinCents)¢ / 45¢")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(s.bakCoinCents == 45 ? StorybookTheme.leafGreen : StorybookTheme.cocoaInk)
                Text(s.bakCoinCents == 45 ? store.t("Exact Change!", "金额刚好！") : store.t("Need \(45 - s.bakCoinCents)¢ more", "还差 \(45 - s.bakCoinCents)¢"))
                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                    .foregroundColor(s.bakCoinCents == 45 ? StorybookTheme.leafGreen : StorybookTheme.softCocoa)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 14).fill(StorybookTheme.creamCanvas))

            HStack(spacing: 10) {
                bakCoinButton(cents: 5, label: KText("Nickel · +5¢", "5分硬币 · +5¢"), color: StorybookTheme.skyBlue, disabled: s.bakRegisterSolved)
                bakCoinButton(cents: 10, label: KText("Dime · +10¢", "10分硬币 · +10¢"), color: StorybookTheme.grapePurple, disabled: s.bakRegisterSolved)
                bakCoinButton(cents: 25, label: KText("Quarter · +25¢", "25分硬币 · +25¢"), color: StorybookTheme.sunnyOrange, disabled: s.bakRegisterSolved)
            }
        }
    }

    private func bakCoinButton(cents: Int, label: KText, color: Color, disabled: Bool) -> some View {
        Button {
            store.addBakCoin(cents)
        } label: {
            VStack(spacing: 3) {
                Text("🪙").font(.system(size: 24))
                Text(store.t(label))
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 13).fill(color))
        }
        .buttonStyle(.plain)
        .disabled(disabled)
    }

    private var bakExitDoorView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            HStack(spacing: 12) {
                kidsCheckPill(label: KText("45¢ Coin Register", "45¢ 收银机门栓"), ok: s.bakRegisterSolved)
                kidsCheckPill(label: KText("Golden Pretzel Key", "完整面包店金钥匙"), ok: s.backpack.contains(.bakeryKey))
            }
            Button(store.t("🔑 Unlock Bakery Door & Serve Fresh Croissants!", "🔑 打开薄荷绿面包店大门迎接客人！")) {
                store.tryEscapeCornerBakery()
            }
            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.hex("E65A8C"), fg: .white))
        }
    }

    // MARK: - ROOM 8 MODALS (CHILDREN'S SCIENCE MUSEUM)

    private var musFossilCaseView: some View {
        VStack(spacing: 12) {
            Text(store.t("Count each illuminated shelf inside the Museum Fossil Display Case!", "数一数博物馆恐龙化石展柜三层各有几件珍贵展品！"))
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)
                .multilineTextAlignment(.center)

            HStack(spacing: 12) {
                plantCountCard(title: KText("Dino Eggs", "恐龙蛋"), icon: "🥚", count: 4, bg: StorybookTheme.sunnyOrange)
                plantCountCard(title: KText("Purple Geodes", "紫色晶洞"), icon: "🔮", count: 5, bg: StorybookTheme.grapePurple)
                plantCountCard(title: KText("Golden Amber", "金色琥珀"), icon: "🟠", count: 2, bg: StorybookTheme.honeyGold)
            }
        }
    }

    private var musNotebookView: some View {
        let s = store.state
        return VStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 16)
                .fill(s.musNotebookRevealed ? Color(red: 0.16, green: 0.12, blue: 0.34) : Color(red: 0.96, green: 0.94, blue: 0.87))
                .frame(height: 102)
                .overlay(
                    Group {
                        if s.musNotebookRevealed {
                            VStack(spacing: 5) {
                                Text("⚡ " + store.t("Circuit Switches: 🔴 ON · 🟡 OFF · 🔵 ON", "电路开关密码：🔴红开 · 🟡黄关 · 🔵蓝开"))
                                    .font(.system(size: 14.5, weight: .black, design: .rounded))
                                    .foregroundColor(Color(red: 0.72, green: 0.98, blue: 1.0))
                                Text("🧲 " + store.t("Magnet Tip: Iron & Steel attract! Wood & Rubber do NOT.", "磁铁提示：只有铁和钢会被吸住，木头和橡皮不会！"))
                                    .font(.system(size: 12.5, weight: .bold, design: .rounded))
                                    .foregroundColor(Color.white.opacity(0.9))
                            }
                            .padding(.horizontal, 10)
                        } else {
                            Text("📓  ❓  📓").font(.system(size: 38))
                        }
                    }
                )
            if !s.musNotebookRevealed {
                Text(store.t("The scientist wrote in invisible UV ink! Select your Purple UV Flashlight below.", "科学家用紫外线隐形墨水写的笔记！先选中下方「紫色紫外线手电」照一照吧。"))
                    .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
                Button(store.t("🔦 Shine Purple UV Flashlight!", "🔦 打开紫外线手电照射笔记！")) {
                    store.revealMuseumNotebook()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.grapePurple, fg: .white))
            } else {
                Text(store.t("Blueprint saved to Clue Stickers! Head to Wall 3 (Magnet Lab) & Wall 4 (Circuit Wall).", "图纸已存进贴纸本！快去3号墙做磁铁实验、4号墙接通电路吧！"))
                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var musSpecimenBoxView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            if !s.musBoxUnlocked {
                Text(store.t("Enter Dino Eggs · Purple Geodes · Golden Ambers from Wall 1's Display Case!", "输入1号墙化石展柜 恐龙蛋 · 紫色晶洞 · 金色琥珀 的数量！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }
            threeDigitLock(digits: s.musBoxDigits, unlocked: s.musBoxUnlocked, color: StorybookTheme.hex("3B6EE8")) { idx, d in
                store.stepMusBoxDigit(at: idx, delta: d)
            }
            if s.musBoxUnlocked {
                VStack(spacing: 10) {
                    if !s.musBoxLootTaken {
                        HStack(spacing: 22) {
                            KidsItemBadgeView(item: .dinoBow, size: 50)
                            KidsItemBadgeView(item: .circuitBattery, size: 50)
                        }
                        Button(store.t("Collect Dino Key Head & 9V Battery!", "收下恐龙钥匙头与 9V 电池！")) {
                            store.collectMusBoxLoot()
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                    } else {
                        Text(store.t("Navy Specimen Lockbox emptied!", "蓝金标本密码箱已拿空！"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen.opacity(0.55), lineWidth: 2))
            }
        }
    }

    private var musMagnetLabView: some View {
        let s = store.state
        let items: [(id: Int, emoji: String, name: KText)] = [
            (0, "📎", KText("Paperclip", "回形针")),
            (1, "🟨", KText("Wood Cube", "木方块")),
            (2, "🔩", KText("Steel Bolt", "钢螺栓")),
            (3, "🧽", KText("Eraser", "橡皮擦")),
            (4, "🗝️", KText("Iron Key", "铁钥匙"))
        ]
        return VStack(spacing: 12) {
            if s.musMagnetSolved {
                HStack(spacing: 14) {
                    if !s.musShaftTaken {
                        KidsItemBadgeView(item: .fossilShaft, size: 46)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(store.t("🎉 Exhibit Drawer Popped Open!", "🎉 展品暗屉弹开啦！"))
                                .font(.system(size: 14, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.leafGreen)
                            Button(store.t("Collect Steel Key Shaft!", "拿取精钢钥匙杆！")) {
                                store.collectFossilShaft()
                            }
                            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                        }
                        Spacer(minLength: 0)
                    } else {
                        Text(store.t("✅ Magnetism experiment complete! Steel Key Shaft collected.", "✅ 磁铁实验完成！已收下精钢钥匙杆。"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen, lineWidth: 2))
            } else {
                Text(store.t("🧲 Tap ONLY the 3 objects that will attract to the red Horseshoe Magnet!", "🧲 只点击会被红色马蹄磁铁吸住的 3 件物品！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 8) {
                ForEach(items, id: \.id) { obj in
                    let picked = s.musMagnetPicked[obj.id]
                    Button {
                        store.tapMagnetObject(obj.id)
                    } label: {
                        VStack(spacing: 5) {
                            Text(obj.emoji).font(.system(size: 28))
                            Text(store.t(obj.name))
                                .font(.system(size: 11.5, weight: .heavy, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                                .lineLimit(1)
                            if picked {
                                Image(systemName: "checkmark.circle.fill").foregroundColor(StorybookTheme.leafGreen)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 13).fill(picked ? StorybookTheme.leafGreen.opacity(0.2) : StorybookTheme.creamCanvas))
                        .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(picked ? StorybookTheme.leafGreen : StorybookTheme.hex("3B6EE8"), lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .disabled(s.musMagnetSolved)
                }
            }
        }
    }

    private var musCircuitWallView: some View {
        let s = store.state
        let labels: [(idx: Int, emoji: String, name: KText, color: Color)] = [
            (0, "🔴", KText("Red Switch", "红色开关"), StorybookTheme.berryPink),
            (1, "🟡", KText("Yellow Switch", "黄色开关"), StorybookTheme.honeyGold),
            (2, "🔵", KText("Blue Switch", "蓝色开关"), StorybookTheme.hex("3B6EE8"))
        ]
        return VStack(spacing: 12) {
            if s.musCircuitSolved {
                Text(store.t("⚡ All 7 gallery light bulbs glowing! Museum Exit Door unlocked!", "⚡ 7 盏科普灯泡全亮！1号墙展厅大门已通电解锁！"))
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 12).fill(StorybookTheme.leafGreen.opacity(0.12)))
            } else {
                Button(s.musBatteryInserted ? store.t("🔋 9V Battery Ready ✓", "🔋 9V 电池已装 ✓") : store.t("Snap In 9V Museum Battery", "装入 9V 科学电池")) {
                    store.insertCircuitBattery()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: s.musBatteryInserted ? StorybookTheme.leafGreen : StorybookTheme.hex("3B6EE8"), fg: .white))
                .disabled(s.musBatteryInserted)
            }

            HStack(spacing: 12) {
                ForEach(labels, id: \.idx) { sw in
                    let isOn = s.musSwitches[sw.idx]
                    Button {
                        store.toggleMusSwitch(sw.idx)
                    } label: {
                        VStack(spacing: 6) {
                            Text(isOn ? "💡" : "⚪️").font(.system(size: 24))
                            Text("\(sw.emoji) " + store.t(sw.name))
                                .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                            Text(isOn ? store.t("ON", "开 ON") : store.t("OFF", "关 OFF"))
                                .font(.system(size: 14, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(isOn ? StorybookTheme.leafGreen : StorybookTheme.woodBorder))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 14).fill(isOn ? sw.color.opacity(0.18) : StorybookTheme.creamCanvas))
                        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(sw.color, lineWidth: 2.2))
                    }
                    .buttonStyle(.plain)
                    .disabled(s.musCircuitSolved)
                }
            }
        }
    }

    private var musExitDoorView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            HStack(spacing: 12) {
                kidsCheckPill(label: KText("Electric Circuit", "电路通电解锁"), ok: s.musCircuitSolved)
                kidsCheckPill(label: KText("Golden Dino Key", "完整恐龙博物馆钥匙"), ok: s.backpack.contains(.museumKey))
            }
            Button(store.t("🔑 Unlock Museum Exit for the Dino Parade!", "🔑 打开展厅大门去看恐龙巡游！")) {
                store.tryEscapeScienceMuseum()
            }
            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.hex("3B6EE8"), fg: .white))
        }
    }

    // MARK: - ROOM 9 MODALS (THE COZY PET SHOP)

    private var petToyShelfView: some View {
        VStack(spacing: 12) {
            Text(store.t("Count each row of cheerful pet toys on the oak shelf!", "数一数橡木宠物玩具架三层各有几个小玩具！"))
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)
                .multilineTextAlignment(.center)

            HStack(spacing: 12) {
                plantCountCard(title: KText("Tennis Balls", "黄网球"), icon: "🎾", count: 6, bg: StorybookTheme.leafGreen)
                plantCountCard(title: KText("Dog Bones", "红骨头"), icon: "🦴", count: 2, bg: StorybookTheme.berryPink)
                plantCountCard(title: KText("Plush Fish", "蓝鱼玩偶"), icon: "🐟", count: 5, bg: StorybookTheme.skyBlue)
            }
        }
    }

    private var petPawMatView: some View {
        let s = store.state
        return VStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(red: 0.94, green: 0.87, blue: 0.72))
                .frame(height: 98)
                .overlay(
                    Group {
                        if s.petMatBrushed {
                            VStack(spacing: 4) {
                                Text("⚖️ " + store.t("Golden Pet Treats Bag = 12 g", "金色宠物零食袋 = 12 g"))
                                    .font(.system(size: 16, weight: .black, design: .rounded))
                                    .foregroundColor(StorybookTheme.cocoaInk)
                                Text(store.t("Match 12 g on the Brass Balance Scale (Wall 4)!", "去4号墙用黄铜砝码配平 12 g 吧！"))
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .foregroundColor(StorybookTheme.hex("E57038"))
                            }
                        } else {
                            Text("🐾  🏜️  🐾").font(.system(size: 40))
                        }
                    }
                )
            if !s.petMatBrushed {
                Text(store.t("Sand & fluffy fur cover the woven paw mat! Select your Soft Pet Brush below.", "沙子和毛茸茸的绒毛盖住了草垫！先选中下方「柔软宠物梳」刷干净吧。"))
                    .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
                Button(store.t("🪮 Brush Paw Mat Clean!", "🪮 用宠物软梳刷净草垫！")) {
                    store.brushPawMat()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.hex("E57038"), fg: .white))
            } else {
                Text(store.t("Weight clue saved to Clue Stickers! Head to Wall 4's Brass Balance Scale.", "重量线索已贴进贴纸本！快去4号墙配平黄铜天平吧！"))
                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var petTreatBoxView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            if !s.petBoxUnlocked {
                Text(store.t("Enter Tennis Balls · Red Bones · Blue Fish from Wall 1's Pet Toy Shelf!", "输入1号墙萌宠玩具架 黄网球 · 红骨头 · 蓝鱼玩偶 的数量！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }
            threeDigitLock(digits: s.petBoxDigits, unlocked: s.petBoxUnlocked, color: StorybookTheme.hex("E57038")) { idx, d in
                store.stepPetBoxDigit(at: idx, delta: d)
            }
            if s.petBoxUnlocked {
                VStack(spacing: 10) {
                    if !s.petBoxLootTaken {
                        HStack(spacing: 22) {
                            KidsItemBadgeView(item: .pawBow, size: 50)
                            KidsItemBadgeView(item: .scalePin, size: 50)
                        }
                        Button(store.t("Collect Golden Paw Head & Scale Pointer!", "收下爪印钥匙头与天平指针！")) {
                            store.collectPetBoxLoot()
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                    } else {
                        Text(store.t("Coral Paw Lockbox emptied!", "珊瑚橘爪印箱已拿空！"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.leafGreen.opacity(0.55), lineWidth: 2))
            }
        }
    }

    private var petSnackBarView: some View {
        let s = store.state
        return VStack(spacing: 9) {
            if s.petSnackSolved {
                HStack(spacing: 14) {
                    if !s.petShaftTaken {
                        KidsItemBadgeView(item: .collarShaft, size: 44)
                        VStack(alignment: .leading, spacing: 5) {
                            Text(store.t("🎉 Happy Pets! Snack Drawer Opened!", "🎉 小动物吃得超开心！暗屉打开啦！"))
                                .font(.system(size: 13.5, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.leafGreen)
                            Button(store.t("Collect Silver Key Blade!", "拿取银色项圈钥匙齿！")) {
                                store.collectCollarShaft()
                            }
                            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                        }
                        Spacer(minLength: 0)
                    } else {
                        Text(store.t("✅ All 4 pets fed! Silver Key Blade collected.", "✅ 四只萌宠都吃饱啦！已收下银色项圈钥匙齿。"))
                            .font(.system(size: 13.5, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(10)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 15).fill(StorybookTheme.creamCanvas))
                .overlay(RoundedRectangle(cornerRadius: 15).strokeBorder(StorybookTheme.leafGreen, lineWidth: 2))
            } else {
                Text(store.t("Match each friendly pet with their healthy favorite treat!", "给每只可爱的小动物选出最爱的健康零食吧！"))
                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
            }

            petDietRow(0, KText("🐶 Puppy", "🐶 小狗"), 0)
            petDietRow(1, KText("🐱 Kitty", "🐱 小猫"), 1)
            petDietRow(2, KText("🐰 Bunny", "🐰 小兔"), 2)
            petDietRow(3, KText("🦜 Parrot", "🦜 鹦鹉"), 3)
        }
    }

    private func petDietRow(_ rowIdx: Int, _ pet: KText, _ correctIdx: Int) -> some View {
        let picked = store.state.petDietChoices[rowIdx]
        let foods: [KText] = [
            KText("🦴 Bone", "🦴 骨头"),
            KText("🐟 Fish", "🐟 小鱼"),
            KText("🥕 Carrot", "🥕 萝卜"),
            KText("🌻 Seeds", "🌻 瓜子")
        ]
        return HStack(spacing: 6) {
            Text(store.t(pet))
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)
                .frame(width: 92, alignment: .leading)
            HStack(spacing: 6) {
                ForEach(0..<4, id: \.self) { idx in
                    let isSel = picked == idx
                    Button {
                        store.pickPetDiet(row: rowIdx, choice: idx)
                    } label: {
                        Text(store.t(foods[idx]))
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundColor(StorybookTheme.cocoaInk)
                            .frame(maxWidth: .infinity)
                            .frame(height: 32)
                            .background(RoundedRectangle(cornerRadius: 9).fill(isSel ? StorybookTheme.honeyGold : Color.white))
                            .overlay(
                                RoundedRectangle(cornerRadius: 9)
                                    .strokeBorder(isSel ? (idx == correctIdx ? StorybookTheme.leafGreen : StorybookTheme.berryPink) : StorybookTheme.woodBorder, lineWidth: 1.8)
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(store.state.petSnackSolved)
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(RoundedRectangle(cornerRadius: 12).fill(StorybookTheme.creamCanvas))
    }

    private var petBalanceScaleView: some View {
        let s = store.state
        let vals = [2, 3, 5, 7]
        let sum = store.currentPetGrams
        let status: KText = sum == 12
            ? KText("⚖️ Perfectly Balanced!", "⚖️ 完美平衡！")
            : (sum < 12 ? KText("Left Pan Too Light (Need +\(12 - sum) g)", "左盘太轻（还差 +\(12 - sum) g）") : KText("Left Pan Too Heavy (-\(sum - 12) g)", "左盘太重（超出 \(sum - 12) g）"))

        return VStack(spacing: 11) {
            if s.petScaleSolved {
                Text(store.t("⚖️ 12 g Balanced! The Yellow Park Dutch Door unlocked!", "⚖️ 12 g 完美平衡！1号墙黄色公园花园门已松开！"))
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 12).fill(StorybookTheme.leafGreen.opacity(0.12)))
            } else {
                Button(s.petPinInserted ? store.t("📍 Scale Pointer Inserted ✓", "📍 天平指针已插好 ✓") : store.t("Insert Brass Scale Pointer", "插上黄铜天平指针")) {
                    store.insertScalePin()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: s.petPinInserted ? StorybookTheme.leafGreen : StorybookTheme.hex("E57038"), fg: .white))
                .disabled(s.petPinInserted)
            }

            HStack(spacing: 14) {
                VStack(spacing: 2) {
                    Text(store.t("Left Pan", "左盘砝码"))
                        .font(.system(size: 11.5, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.softCocoa)
                    Text("\(sum) g")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundColor(sum == 12 ? StorybookTheme.leafGreen : (sum > 12 ? StorybookTheme.berryPink : StorybookTheme.cocoaInk))
                }
                Text("⚖️").font(.system(size: 28))
                VStack(spacing: 2) {
                    Text(store.t("Right Pan", "右盘零食袋"))
                        .font(.system(size: 11.5, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.softCocoa)
                    Text("12 g")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundColor(StorybookTheme.hex("E57038"))
                }
                Spacer(minLength: 4)
                Text(store.t(status))
                    .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                    .foregroundColor(sum == 12 ? StorybookTheme.leafGreen : StorybookTheme.softCocoa)
                    .multilineTextAlignment(.trailing)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 14).fill(StorybookTheme.creamCanvas))

            HStack(spacing: 10) {
                ForEach(0..<4, id: \.self) { idx in
                    let sel = s.petWeightsSelected[idx]
                    Button {
                        store.togglePetWeight(idx)
                    } label: {
                        VStack(spacing: 3) {
                            Text("🏋️").font(.system(size: 22))
                            Text("\(vals[idx]) g")
                                .font(.system(size: 16, weight: .black, design: .rounded))
                                .foregroundColor(sel ? .white : StorybookTheme.cocoaInk)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(RoundedRectangle(cornerRadius: 13).fill(sel ? StorybookTheme.hex("E57038") : StorybookTheme.creamCanvas))
                        .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(StorybookTheme.hex("E57038"), lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .disabled(s.petScaleSolved)
                }
            }
        }
    }

    private var petExitDoorView: some View {
        let s = store.state
        return VStack(spacing: 14) {
            HStack(spacing: 12) {
                kidsCheckPill(label: KText("12 g Balance Scale", "12 g 天平配平"), ok: s.petScaleSolved)
                kidsCheckPill(label: KText("Golden Paw-Tag Key", "完整金色爪印钥匙"), ok: s.backpack.contains(.petKey))
            }
            Button(store.t("🔑 Open Yellow Park Door for Puppy Playtime!", "🔑 推开黄色花园大门去阳光公园玩吧！")) {
                store.tryEscapePetShop()
            }
            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.hex("E57038"), fg: .white))
        }
    }

    private func kidsCheckPill(label: KText, ok: Bool) -> some View {
        VStack(spacing: 4) {
            Text(store.t(label))
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)
            Label(ok ? store.t("Ready!", "已就绪！") : store.t("Not Yet", "还差一步"), systemImage: ok ? "checkmark.circle.fill" : "clock.fill")
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundColor(ok ? StorybookTheme.leafGreen : StorybookTheme.sunnyOrange)
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 14).fill(StorybookTheme.creamCanvas))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(ok ? StorybookTheme.leafGreen : StorybookTheme.honeyGold, lineWidth: 2))
    }
}
