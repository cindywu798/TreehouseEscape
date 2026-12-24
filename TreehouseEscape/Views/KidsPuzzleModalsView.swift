import SwiftUI

struct KidsPuzzleModalOverlay: View {
    @EnvironmentObject var store: TreehouseStore
    let modal: KidsModalID

    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture { store.closeModal() }

            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    Text(store.t(modal.title))
                        .font(.system(size: 20, weight: .heavy, design: .rounded))
                        .foregroundColor(StorybookTheme.cocoaInk)
                        .lineLimit(1)
                    Spacer()

                    if let sel = store.selectedItem {
                        HStack(spacing: 5) {
                            Text(sel.emoji)
                            Text(store.t(sel.name))
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(StorybookTheme.honeyGold.opacity(0.35)))
                    }

                    Button {
                        store.closeModal()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(StorybookTheme.berryPink)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(StorybookTheme.creamCanvas)

                Divider()

                ScrollView(showsIndicators: false) {
                    modalBody
                        .padding(22)
                        .frame(maxWidth: .infinity)
                }
                .background(Color.white)
            }
            .frame(maxWidth: 640, maxHeight: 590)
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .strokeBorder(StorybookTheme.honeyGold, lineWidth: 4)
            )
            .shadow(color: .black.opacity(0.28), radius: 22, y: 10)
            .padding(18)
        }
    }

    @ViewBuilder
    private var modalBody: some View {
        switch modal {
        case .treeBirdWindow:    treeBirdWindowView
        case .treeEasel:         treeEaselView
        case .treeToyChest:      treeToyChestView
        case .treePatternShelf:  treePatternShelfView
        case .treeKnotHole:      treeKnotHoleView
        case .treeRainbowBox:    treeRainbowBoxView
        case .treeTrapdoor:      treeTrapdoorView

        case .bakeMenuBoard:     bakeMenuBoardView
        case .bakeCashRegister:  bakeCashRegisterView
        case .bakeCandyBells:    bakeCandyBellsView
        case .bakeCookieOven:    bakeCookieOvenView
        case .bakeMixer:         bakeMixerView
        case .bakeExitDoor:      bakeExitDoorView

        case .dinoPlanetBanner:  dinoPlanetBannerView
        case .dinoSandbox:       dinoSandboxView
        case .dinoLocker:        dinoLockerView
        case .dinoPlanetConsole: dinoPlanetConsoleView
        case .dinoCodingGrid:    dinoCodingGridView
        case .dinoRocketHatch:   dinoRocketHatchView
        }
    }

    // MARK: - Reusable 3-Digit Kid Roller Lock

    private func threeDigitLock(digits: [Int], unlocked: Bool, color: Color, onStep: @escaping (Int, Int) -> Void) -> some View {
        HStack(spacing: 18) {
            ForEach(0..<3, id: \.self) { idx in
                VStack(spacing: 8) {
                    Button { onStep(idx, 1) } label: {
                        Image(systemName: "chevron.up")
                            .font(.system(size: 18, weight: .black))
                            .foregroundColor(.white)
                            .frame(width: 64, height: 38)
                            .background(RoundedRectangle(cornerRadius: 12).fill(color))
                    }
                    .disabled(unlocked)

                    Text("\(digits[idx])")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundColor(unlocked ? StorybookTheme.leafGreen : StorybookTheme.cocoaInk)
                        .frame(width: 68, height: 74)
                        .background(RoundedRectangle(cornerRadius: 14).fill(StorybookTheme.creamCanvas))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .strokeBorder(unlocked ? StorybookTheme.leafGreen : color, lineWidth: 3)
                        )

                    Button { onStep(idx, -1) } label: {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 18, weight: .black))
                            .foregroundColor(.white)
                            .frame(width: 64, height: 38)
                            .background(RoundedRectangle(cornerRadius: 12).fill(color))
                    }
                    .disabled(unlocked)
                }
            }
        }
    }

    // MARK: - ROOM 1 MODALS (SUNNY TREEHOUSE)

    private var treeBirdWindowView: some View {
        VStack(spacing: 18) {
            Text(store.t("Count how many friendly birds sit on each colored birdhouse!", "数一数每种颜色的小鸟屋上停了几只可爱小鸟！"))
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)

            HStack(spacing: 14) {
                birdHouseCard(title: KText("Red House", "红鸟屋"), bg: StorybookTheme.berryPink, count: 3)
                birdHouseCard(title: KText("Blue House", "蓝鸟屋"), bg: StorybookTheme.skyBlue, count: 5)
                birdHouseCard(title: KText("Yellow House", "黄鸟屋"), bg: StorybookTheme.honeyGold, count: 2)
            }
        }
    }

    private func birdHouseCard(title: KText, bg: Color, count: Int) -> some View {
        VStack(spacing: 10) {
            Text(store.t(title))
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Capsule().fill(bg))

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 34))], spacing: 6) {
                ForEach(0..<count, id: \.self) { _ in
                    Text("🐦").font(.system(size: 28))
                }
            }
            .frame(minHeight: 82)
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 18).fill(StorybookTheme.creamCanvas))
        .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(bg, lineWidth: 2.5))
    }

    private var treeEaselView: some View {
        VStack(spacing: 16) {
            Text(store.t("Pip's Color Mixing Magic!", "皮普的色彩混合魔法！"))
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)

            colorRecipeRow(a: "🔴", b: "🟡", resultColor: StorybookTheme.sunnyOrange, name: KText("ORANGE", "橙色"))
            colorRecipeRow(a: "🔵", b: "🟡", resultColor: StorybookTheme.leafGreen,   name: KText("GREEN", "绿色"))
            colorRecipeRow(a: "🔴", b: "🔵", resultColor: StorybookTheme.grapePurple, name: KText("PURPLE", "紫色"))
        }
    }

    private func colorRecipeRow(a: String, b: String, resultColor: Color, name: KText) -> some View {
        HStack(spacing: 14) {
            Text(a).font(.system(size: 32))
            Text("+").font(.system(size: 22, weight: .black))
            Text(b).font(.system(size: 32))
            Text("=").font(.system(size: 22, weight: .black))
            Text(store.t(name))
                .font(.system(size: 16, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Capsule().fill(resultColor))
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
    }

    private var treeToyChestView: some View {
        let s = store.state
        return VStack(spacing: 18) {
            Text(store.t("Enter the Red · Blue · Yellow bird counts from the Window!", "输入小鸟窗户里 红 · 蓝 · 黄 鸟屋的小鸟数量！"))
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)

            threeDigitLock(digits: s.chestDigits, unlocked: s.chestUnlocked, color: StorybookTheme.sunnyOrange) { idx, d in
                store.stepChestDigit(at: idx, delta: d)
            }

            if s.chestUnlocked {
                VStack(spacing: 12) {
                    if !s.chestLootTaken {
                        HStack(spacing: 24) {
                            KidsItemBadgeView(item: .acornTop, size: 54)
                            KidsItemBadgeView(item: .toyBattery, size: 54)
                        }
                        Button(store.t("Put Both in Backpack!", "全部收进小书包！")) {
                            store.collectChestLoot()
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                    } else {
                        Text(store.t("All treasures collected!", "宝箱里的宝物都拿走啦！"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 18).fill(StorybookTheme.creamCanvas))
            }
        }
    }

    private var treePatternShelfView: some View {
        let s = store.state
        return VStack(spacing: 16) {
            Text(store.t("Complete all 3 fun patterns to open the secret toy cubby!", "补全下面 3 排找规律，打开隐藏玩具暗格！"))
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)

            patternRow(rowIdx: 0, prompt: "⭐  🟢  🔺  ⭐  🟢  ❓", options: ["⭐", "🟢", "🔺"], correctIdx: 2)
            patternRow(rowIdx: 1, prompt: "🍎  🍌  🍎  🍌  ❓", options: ["🍎", "🍌", "🍇"], correctIdx: 0)
            patternRow(rowIdx: 2, prompt: "2   ·   4   ·   6   ·   ❓", options: ["7", "8", "9"], correctIdx: 1)

            if s.patternSolved {
                VStack(spacing: 10) {
                    if !s.plugTaken {
                        KidsItemBadgeView(item: .rainbowPlug, size: 56)
                        Button(store.t("Take Rainbow Plug!", "拿取彩虹插头！")) {
                            store.collectRainbowPlug()
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                    } else {
                        Text(store.t("Pattern Master!", "找规律小大师！"))
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
            }
        }
    }

    private func patternRow(rowIdx: Int, prompt: String, options: [String], correctIdx: Int) -> some View {
        let picked = store.state.patternChoices[rowIdx]
        return VStack(spacing: 8) {
            Text(prompt)
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)
            HStack(spacing: 12) {
                ForEach(0..<options.count, id: \.self) { idx in
                    let isSel = picked == idx
                    Button {
                        store.pickPatternAnswer(row: rowIdx, choice: idx)
                    } label: {
                        Text(options[idx])
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .frame(width: 66, height: 48)
                            .background(RoundedRectangle(cornerRadius: 12).fill(isSel ? StorybookTheme.honeyGold : Color.white))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(isSel ? (idx == correctIdx ? StorybookTheme.leafGreen : StorybookTheme.berryPink) : StorybookTheme.woodBorder, lineWidth: 2.5)
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(store.state.patternSolved)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
    }

    private var treeKnotHoleView: some View {
        let s = store.state
        return VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(Color(red: 0.28, green: 0.17, blue: 0.10))
                    .frame(width: 170, height: 170)
                    .overlay(Circle().strokeBorder(StorybookTheme.woodBorder, lineWidth: 8))
                Text(s.knotHoleFished ? "✨" : "🌰✨")
                    .font(.system(size: 56))
            }
            if !s.knotHoleFished {
                Text(store.t("There's an Acorn Nut deep inside! Use your Magnet Wand to fish it out.", "深深的树洞里卡着半颗橡果！用「磁铁小魔棒」把它吸出来吧。"))
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
                Button(store.t("Fish Out with Magnet Wand", "用磁铁小魔棒吸出来！")) {
                    store.fishKnotHole()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.skyBlue, fg: .white))
            } else {
                Text(store.t("Great catch! Combine Acorn Cap + Acorn Nut in your Backpack!", "太棒了！去小书包里把「橡果帽」和「橡果仁」拼合起来吧！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var treeRainbowBoxView: some View {
        let s = store.state
        let equations = ["🔴 + 🟡", "🔵 + 🟡", "🔴 + 🔵"]
        let colorNames: [KText] = [
            KText("Pink", "粉色"), KText("Orange", "橙色"),
            KText("Green", "绿色"), KText("Purple", "紫色")
        ]
        let palette: [Color] = [StorybookTheme.berryPink, StorybookTheme.sunnyOrange, StorybookTheme.leafGreen, StorybookTheme.grapePurple]

        return VStack(spacing: 16) {
            HStack(spacing: 12) {
                Button(s.batteryInserted ? store.t("🔋 Battery Ready ✓", "🔋 电池已装 ✓") : store.t("Insert Sunny Battery", "装入阳光小电池")) {
                    store.insertTreeBattery()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: s.batteryInserted ? StorybookTheme.leafGreen : StorybookTheme.honeyGold, fg: s.batteryInserted ? .white : StorybookTheme.cocoaInk))
                .disabled(s.batteryInserted)

                Button(s.plugInserted ? store.t("🌈 Plug Ready ✓", "🌈 插头已插 ✓") : store.t("Insert Rainbow Plug", "插入彩虹插头")) {
                    store.insertRainbowPlug()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: s.plugInserted ? StorybookTheme.leafGreen : StorybookTheme.skyBlue, fg: .white))
                .disabled(s.plugInserted)
            }

            Text(store.t("Tap each lantern to match the Color Mixing Easel!", "点击三盏魔法灯，调出画架上对应的混合颜色！"))
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)

            HStack(spacing: 14) {
                ForEach(0..<3, id: \.self) { i in
                    let cv = s.lanternColors[i]
                    Button {
                        store.cycleLanternColor(at: i)
                    } label: {
                        VStack(spacing: 8) {
                            Text(equations[i]).font(.system(size: 18, weight: .bold))
                            Circle()
                                .fill(palette[cv])
                                .frame(width: 68, height: 68)
                                .overlay(Circle().strokeBorder(Color.white, lineWidth: 3))
                                .shadow(color: palette[cv].opacity(0.45), radius: 6)
                            Text(store.t(colorNames[cv]))
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
                    }
                    .buttonStyle(.plain)
                    .disabled(s.rainbowSolved)
                }
            }

            if s.rainbowSolved {
                Text(store.t("🌈 Fairy lights glowing! The Treehouse Trapdoor latch is open!", "🌈 彩虹灯全亮啦！1号墙的活板门锁扣已经松开！"))
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
            }
        }
    }

    private var treeTrapdoorView: some View {
        let s = store.state
        return VStack(spacing: 18) {
            HStack(spacing: 12) {
                kidsCheckPill(label: KText("Rainbow Lights", "彩虹彩灯"), ok: s.rainbowSolved)
                kidsCheckPill(label: KText("Golden Acorn Key", "金橡果钥匙"), ok: s.backpack.contains(.acornKey))
            }
            Button(store.t("🔑 Unlock Trapdoor & Drop Ladder!", "🔑 用金橡果钥匙放下绳梯！")) {
                store.tryEscapeTreehouse()
            }
            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
        }
    }

    // MARK: - ROOM 2 MODALS (CANDY BAKERY)

    private var bakeMenuBoardView: some View {
        VStack(spacing: 14) {
            Text(store.t("Add up the yummy treats to find the 3-digit Cash Register code!", "把甜品价格加起来，就能算出收银机的 3 位密码哦！"))
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)
                .multilineTextAlignment(.center)

            VStack(spacing: 10) {
                Text("🧁 Cupcake = 4    🍩 Donut = 3    🍪 Cookie = 5")
                    .font(.system(size: 17, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                Divider().overlay(Color.white.opacity(0.3))
                Text("1st:  🧁 + 🍩  =  ?").font(.system(size: 18, weight: .bold, design: .rounded)).foregroundColor(StorybookTheme.honeyGold)
                Text("2nd:  🍪 + 🍩  =  ?").font(.system(size: 18, weight: .bold, design: .rounded)).foregroundColor(StorybookTheme.honeyGold)
                Text("3rd:  🧁 + 🍪  =  ?").font(.system(size: 18, weight: .bold, design: .rounded)).foregroundColor(StorybookTheme.honeyGold)
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 18).fill(Color(red: 0.16, green: 0.28, blue: 0.24)))
            .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(StorybookTheme.woodBorder, lineWidth: 5))
        }
    }

    private var bakeCashRegisterView: some View {
        let s = store.state
        return VStack(spacing: 18) {
            Text(store.t("Dial the 3 sums from the Bakery Menu!", "拨入甜品价目板上三道加法的得数！"))
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)

            threeDigitLock(digits: s.regDigits, unlocked: s.regUnlocked, color: StorybookTheme.berryPink) { idx, d in
                store.stepRegisterDigit(at: idx, delta: d)
            }

            if s.regUnlocked {
                VStack(spacing: 12) {
                    if !s.regLootTaken {
                        HStack(spacing: 24) {
                            KidsItemBadgeView(item: .ovenMitt, size: 54)
                            KidsItemBadgeView(item: .starLeft, size: 54)
                        }
                        Button(store.t("Collect Oven Mitt & Star Cookie (Left)!", "收下隔热手套与左半星星饼干！")) {
                            store.collectRegisterLoot()
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                    } else {
                        Text(store.t("Cash drawer emptied!", "收银机抽屉已拿空！"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 18).fill(StorybookTheme.creamCanvas))
            }
        }
    }

    private var bakeCandyBellsView: some View {
        let s = store.state
        let bells: [(color: Color, label: KText)] = [
            (StorybookTheme.berryPink,   KText("Pink", "粉")),
            (StorybookTheme.skyBlue,     KText("Blue", "蓝")),
            (StorybookTheme.honeyGold,   KText("Yellow", "黄")),
            (StorybookTheme.leafGreen,   KText("Mint", "绿")),
            (StorybookTheme.grapePurple, KText("Purple", "紫"))
        ]
        return VStack(spacing: 18) {
            HStack(spacing: 8) {
                Text(store.t("Song Card:", "甜品乐谱："))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                Text("🩷  →  💛  →  💚  →  💙")
                    .font(.system(size: 22))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Capsule().fill(StorybookTheme.creamCanvas))

            HStack(spacing: 12) {
                ForEach(0..<5, id: \.self) { i in
                    let lit = s.bellProgress.contains(i) || s.bellsSolved
                    Button {
                        store.tapCandyBell(i)
                    } label: {
                        VStack(spacing: 6) {
                            Circle()
                                .fill(bells[i].color)
                                .frame(width: 62, height: 62)
                                .overlay(Text("🔔").font(.system(size: 28)))
                                .overlay(Circle().strokeBorder(lit ? Color.white : Color.clear, lineWidth: 4))
                                .shadow(color: bells[i].color.opacity(0.45), radius: lit ? 10 : 3)
                            Text(store.t(bells[i].label))
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }

            if s.bellsSolved {
                VStack(spacing: 10) {
                    if !s.frostingTaken {
                        KidsItemBadgeView(item: .frostingBag, size: 54)
                        Button(store.t("Take Frosting Bag!", "拿取彩色糖霜袋！")) {
                            store.collectFrostingBag()
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                    } else {
                        Text(store.t("Sweet song played!", "美妙曲子演奏完成！"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
            }
        }
    }

    private var bakeCookieOvenView: some View {
        let s = store.state
        return VStack(spacing: 18) {
            Text(s.ovenOpened ? "✨🍪✨" : "🔥 🌓 🔥")
                .font(.system(size: 56))
            if !s.ovenOpened {
                Text(store.t("A freshly baked Star Cookie half is inside! Equip your Oven Mitt to safely pull out the tray.", "烤盘里有刚烤好的半块星星饼干！记得先戴上「隔热小手套」再拿哦！"))
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
                Button(store.t("🧤 Pull Out Tray Safely!", "🧤 戴手套安全取出烤盘！")) {
                    store.openCookieOven()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.sunnyOrange, fg: .white))
            } else {
                Text(store.t("Combine both Star Cookie halves in your Backpack!", "快去小书包把两半星星饼干拼成完整金饼干吧！"))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
            }
        }
    }

    private var bakeMixerView: some View {
        let s = store.state
        let vals = [2, 4, 5, 7]
        let sum = store.currentScoopSum

        return VStack(spacing: 16) {
            HStack(spacing: 12) {
                Button(s.whiskAttached ? store.t("🥄 Whisk Ready ✓", "🥄 搅拌棒已装 ✓") : store.t("Attach Whisk", "装上打蛋搅拌棒")) {
                    store.attachWhisk()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: s.whiskAttached ? StorybookTheme.leafGreen : StorybookTheme.honeyGold, fg: s.whiskAttached ? .white : StorybookTheme.cocoaInk))
                .disabled(s.whiskAttached)

                Button(s.frostingAttached ? store.t("🧁 Frosting Ready ✓", "🧁 糖霜袋已装 ✓") : store.t("Attach Frosting Bag", "装上彩色糖霜袋")) {
                    store.attachFrosting()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: s.frostingAttached ? StorybookTheme.leafGreen : StorybookTheme.berryPink, fg: .white))
                .disabled(s.frostingAttached)
            }

            Text(store.t("Pick sprinkle scoops that add up to EXACTLY 11!", "点选糖珠勺子，让总数刚好等于 11 勺！"))
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)

            Text("\(sum) / 11")
                .font(.system(size: 34, weight: .black, design: .rounded))
                .foregroundColor(sum == 11 ? StorybookTheme.leafGreen : (sum > 11 ? StorybookTheme.berryPink : StorybookTheme.cocoaInk))

            HStack(spacing: 12) {
                ForEach(0..<4, id: \.self) { i in
                    let on = s.scoopSelected[i]
                    Button {
                        store.toggleScoop(i)
                    } label: {
                        VStack(spacing: 4) {
                            Text("🍨").font(.system(size: 26))
                            Text("+\(vals[i])")
                                .font(.system(size: 20, weight: .black, design: .rounded))
                                .foregroundColor(on ? .white : StorybookTheme.cocoaInk)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 14).fill(on ? StorybookTheme.berryPink : StorybookTheme.creamCanvas))
                        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(StorybookTheme.berryPink, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .disabled(s.mixerSolved)
                }
            }

            if s.mixerSolved {
                Text(store.t("🎉 11 Scoops Perfect! Gingerbread Door frosting melted!", "🎉 正好 11 勺！1号墙姜饼大门的糖霜锁融化啦！"))
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
            }
        }
    }

    private var bakeExitDoorView: some View {
        let s = store.state
        return VStack(spacing: 18) {
            HStack(spacing: 12) {
                kidsCheckPill(label: KText("11-Scoop Mixer", "11勺搅拌机"), ok: s.mixerSolved)
                kidsCheckPill(label: KText("Golden Star Cookie", "星星金饼干"), ok: s.backpack.contains(.starBadge))
            }
            Button(store.t("⭐ Place Star Cookie & Open Door!", "⭐ 嵌入星星金饼干打开大门！")) {
                store.tryEscapeBakery()
            }
            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.berryPink, fg: .white))
        }
    }

    // MARK: - ROOM 3 MODALS (DINO SPACE LAB)

    private var dinoPlanetBannerView: some View {
        VStack(spacing: 14) {
            Text(store.t("Planets in Order from Closest to the Sun!", "太阳系行星由近到远顺序科普！"))
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)

            VStack(spacing: 10) {
                planetPosterRow(num: "1", emoji: "☿", name: KText("Mercury (Closest!)", "水星（离太阳最近！）"))
                planetPosterRow(num: "3", emoji: "🌍", name: KText("Earth (Our Home!)", "地球（我们的家园！）"))
                planetPosterRow(num: "4", emoji: "🔴", name: KText("Mars (The Red Planet)", "火星（红色星球）"))
                planetPosterRow(num: "6", emoji: "🪐", name: KText("Saturn (Famous Rings!)", "土星（漂亮光环！）"))
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 18).fill(Color(red: 0.12, green: 0.16, blue: 0.36)))
        }
    }

    private func planetPosterRow(num: String, emoji: String, name: KText) -> some View {
        HStack(spacing: 12) {
            Text("#\(num)")
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)
                .frame(width: 34, height: 34)
                .background(Circle().fill(StorybookTheme.honeyGold))
            Text(emoji).font(.system(size: 28))
            Text(store.t(name))
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.08)))
    }

    private var dinoSandboxView: some View {
        let s = store.state
        return VStack(spacing: 18) {
            if !s.sandBrushed {
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color(red: 0.96, green: 0.85, blue: 0.62))
                    .frame(height: 140)
                    .overlay(Text("🏖️  ❓  🏖️").font(.system(size: 46)))
                Button(store.t("🖌️ Brush Away Sand!", "🖌️ 用化石小毛刷扫开细沙！")) {
                    store.brushDinoSandbox()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.sunnyOrange, fg: .white))
            } else {
                Text(store.t("Count the dino toes from Left to Right!", "从左到右数一数每只恐龙脚印有几个脚趾！"))
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                HStack(spacing: 14) {
                    dinoPrintCard(name: KText("T-Rex", "霸王龙"), toes: 3)
                    dinoPrintCard(name: KText("Bronto", "雷龙"), toes: 5)
                    dinoPrintCard(name: KText("Stego", "剑龙"), toes: 4)
                }
            }
        }
    }

    private func dinoPrintCard(name: KText, toes: Int) -> some View {
        VStack(spacing: 8) {
            Text(store.t(name))
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)
            HStack(spacing: 4) {
                ForEach(0..<toes, id: \.self) { _ in
                    Capsule()
                        .fill(StorybookTheme.sunnyOrange)
                        .frame(width: 11, height: 22)
                }
            }
            Circle()
                .fill(StorybookTheme.woodBorder)
                .frame(width: 44, height: 34)
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(red: 0.97, green: 0.90, blue: 0.72)))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(StorybookTheme.woodBorder, lineWidth: 2))
    }

    private var dinoLockerView: some View {
        let s = store.state
        return VStack(spacing: 18) {
            Text(store.t("Enter the 3 Dino Toe counts from the Fossil Sandbox!", "输入化石沙盘从左到右的恐龙脚趾数量！"))
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)

            threeDigitLock(digits: s.lockerDigits, unlocked: s.lockerUnlocked, color: StorybookTheme.skyBlue) { idx, d in
                store.stepLockerDigit(at: idx, delta: d)
            }

            if s.lockerUnlocked {
                VStack(spacing: 12) {
                    if !s.lockerLootTaken {
                        HStack(spacing: 24) {
                            KidsItemBadgeView(item: .rocketRing, size: 54)
                            KidsItemBadgeView(item: .powerChip, size: 54)
                        }
                        Button(store.t("Collect Rocket Ring & Power Chip!", "收下火箭钥匙环与恐龙能量芯片！")) {
                            store.collectLockerLoot()
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                    } else {
                        Text(store.t("Locker emptied!", "密码柜已拿空！"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 18).fill(StorybookTheme.creamCanvas))
            }
        }
    }

    private var dinoPlanetConsoleView: some View {
        let s = store.state
        // Shuffled display order so kids think about real Solar System order!
        let cards: [(id: Int, emoji: String, name: KText)] = [
            (2, "🔴", KText("Mars", "火星")),
            (0, "☿",  KText("Mercury", "水星")),
            (3, "🪐", KText("Saturn", "土星")),
            (1, "🌍", KText("Earth", "地球"))
        ]
        return VStack(spacing: 16) {
            Text(store.t("Tap the 4 planets in order from CLOSEST to FARTHEST from the Sun!", "按离太阳由近到远的顺序，依次点击这 4 颗行星！"))
                .font(.system(size: 14.5, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)
                .multilineTextAlignment(.center)

            HStack(spacing: 12) {
                ForEach(cards, id: \.id) { card in
                    let done = s.planetProgress.contains(card.id) || s.planetsSolved
                    Button {
                        store.tapPlanetButton(card.id)
                    } label: {
                        VStack(spacing: 8) {
                            Text(card.emoji).font(.system(size: 38))
                            Text(store.t(card.name))
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                            if done {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(StorybookTheme.leafGreen)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(RoundedRectangle(cornerRadius: 16).fill(done ? Color(red: 0.16, green: 0.34, blue: 0.32) : Color(red: 0.15, green: 0.20, blue: 0.42)))
                        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(done ? StorybookTheme.leafGreen : StorybookTheme.skyBlue, lineWidth: 2.5))
                    }
                    .buttonStyle(.plain)
                    .disabled(s.planetsSolved)
                }
            }

            if s.planetsSolved {
                VStack(spacing: 10) {
                    if !s.crystalTaken {
                        KidsItemBadgeView(item: .rocketCrystal, size: 54)
                        Button(store.t("Collect Star Crystal!", "拿取星光能量晶石！")) {
                            store.collectStarCrystal()
                        }
                        .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))
                    } else {
                        Text(store.t("Solar System Pro!", "太阳系小专家！"))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(StorybookTheme.creamCanvas))
            }
        }
    }

    private var dinoCodingGridView: some View {
        let s = store.state
        return VStack(spacing: 16) {
            if !s.chipInserted {
                Text(store.t("Insert the Dino Power Chip to wake up Robo-Dino!", "插入「恐龙能量芯片」唤醒机械小恐龙！"))
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                Button(store.t("⚡ Insert Dino Power Chip!", "⚡ 插入恐龙能量芯片！")) {
                    store.insertPowerChip()
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.grapePurple, fg: .white))
            } else {
                Text(store.t("Tap the arrow buttons to steer Robo-Dino around Moon Rocks to the Gold Star!", "点击方向箭头，指挥机械恐龙绕开月球石头走到右上角金色星星！"))
                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 24) {
                // 4x4 Interactive Grid
                VStack(spacing: 6) {
                    ForEach(0..<4, id: \.self) { r in
                        HStack(spacing: 6) {
                            ForEach(0..<4, id: \.self) { c in
                                let isDino = (r == s.dinoRow && c == s.dinoCol)
                                let isStar = (r == 0 && c == 3)
                                let isRock = TreehouseStore.dinoRocks.contains(r * 4 + c)
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(isDino ? StorybookTheme.skyBlue.opacity(0.35) : (isStar ? StorybookTheme.honeyGold.opacity(0.35) : StorybookTheme.creamCanvas))
                                        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(StorybookTheme.skyBlue.opacity(0.45), lineWidth: 1.5))
                                    if isDino {
                                        Text("🦕").font(.system(size: 30))
                                    } else if isStar {
                                        Text("⭐").font(.system(size: 28))
                                    } else if isRock {
                                        Text("🪨").font(.system(size: 26))
                                    }
                                }
                                .frame(width: 56, height: 56)
                            }
                        }
                    }
                }

                // Big Kid D-Pad Arrow Controls
                VStack(spacing: 8) {
                    arrowBtn("arrow.up", dr: -1, dc: 0)
                    HStack(spacing: 8) {
                        arrowBtn("arrow.left", dr: 0, dc: -1)
                        arrowBtn("arrow.down", dr: 1, dc: 0)
                        arrowBtn("arrow.right", dr: 0, dc: 1)
                    }
                    if !s.codingSolved && s.chipInserted {
                        Button(store.t("Reset", "回到起点")) {
                            store.resetRoboDino()
                        }
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.softCocoa)
                        .padding(.top, 6)
                    }
                }
            }

            if s.codingSolved {
                Text(store.t("🌟 Awesome Coding! Rocket Launch Hatch is powered up!", "🌟 编程太棒啦！1号墙火箭发射舱门已通电！"))
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(StorybookTheme.leafGreen)
            }
        }
    }

    private func arrowBtn(_ icon: String, dr: Int, dc: Int) -> some View {
        Button {
            store.moveRoboDino(dr: dr, dc: dc)
        } label: {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .black))
                .foregroundColor(.white)
                .frame(width: 50, height: 50)
                .background(RoundedRectangle(cornerRadius: 14).fill(StorybookTheme.grapePurple))
        }
        .disabled(!store.state.chipInserted || store.state.codingSolved)
        .opacity((!store.state.chipInserted || store.state.codingSolved) ? 0.4 : 1.0)
    }

    private var dinoRocketHatchView: some View {
        let s = store.state
        return VStack(spacing: 18) {
            HStack(spacing: 12) {
                kidsCheckPill(label: KText("Robo-Dino Power", "机械恐龙供能"), ok: s.codingSolved)
                kidsCheckPill(label: KText("Rocket Launch Key", "火箭发射总钥匙"), ok: s.backpack.contains(.rocketKey))
            }
            Button(store.t("🚀 Insert Rocket Key & BLAST OFF!", "🚀 插入火箭总钥匙 · 倒计时发射！")) {
                store.tryEscapeDinoLab()
            }
            .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.skyBlue, fg: .white))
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
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 14).fill(StorybookTheme.creamCanvas))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(ok ? StorybookTheme.leafGreen : StorybookTheme.honeyGold, lineWidth: 2))
    }
}
