import SwiftUI

struct KidsRoomWallView: View {
    @EnvironmentObject var store: TreehouseStore
    @State private var floatUp = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                roomBackground(w: w, h: h)

                switch (store.activeRoom, store.state.wall) {
                case (.treehouse, .front): treeFrontWall(w: w, h: h)
                case (.treehouse, .right): treeRightWall(w: w, h: h)
                case (.treehouse, .back):  treeBackWall(w: w, h: h)
                case (.treehouse, .left):  treeLeftWall(w: w, h: h)

                case (.bakery, .front):    bakeryFrontWall(w: w, h: h)
                case (.bakery, .right):    bakeryRightWall(w: w, h: h)
                case (.bakery, .back):     bakeryBackWall(w: w, h: h)
                case (.bakery, .left):     bakeryLeftWall(w: w, h: h)

                case (.dinoLab, .front):   dinoFrontWall(w: w, h: h)
                case (.dinoLab, .right):   dinoRightWall(w: w, h: h)
                case (.dinoLab, .back):    dinoBackWall(w: w, h: h)
                case (.dinoLab, .left):    dinoLeftWall(w: w, h: h)
                }
            }
            .clipped()
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 44)
                    .onEnded { val in
                        if abs(val.translation.width) > abs(val.translation.height) * 1.2 {
                            if val.translation.width < -44 { store.turnRight() }
                            else if val.translation.width > 44 { store.turnLeft() }
                        }
                    }
            )
            .onAppear {
                withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                    floatUp = true
                }
            }
        }
    }

    // MARK: - Cheerful Illustrated Room Backdrops

    @ViewBuilder
    private func roomBackground(w: CGFloat, h: CGFloat) -> some View {
        ZStack {
            switch store.activeRoom {
            case .treehouse:
                LinearGradient(
                    colors: [Color(red: 0.99, green: 0.93, blue: 0.78), Color(red: 0.95, green: 0.85, blue: 0.64)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            case .bakery:
                LinearGradient(
                    colors: [Color(red: 1.00, green: 0.93, blue: 0.95), Color(red: 0.99, green: 0.87, blue: 0.91)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            case .dinoLab:
                LinearGradient(
                    colors: [Color(red: 0.85, green: 0.93, blue: 1.00), Color(red: 0.76, green: 0.86, blue: 0.99)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }

            Canvas { ctx, size in
                let floorY = size.height * 0.76

                switch store.activeRoom {
                case .treehouse:
                    // Cozy honey-oak wood planks
                    var y: CGFloat = 46
                    while y < floorY {
                        var p = Path()
                        p.move(to: CGPoint(x: 0, y: y))
                        p.addLine(to: CGPoint(x: size.width, y: y))
                        ctx.stroke(p, with: .color(Color(red: 0.65, green: 0.45, blue: 0.24).opacity(0.22)), lineWidth: 1.6)
                        y += 52
                    }
                    // Decorative colorful bunting banner across top
                    let colors: [Color] = [StorybookTheme.berryPink, StorybookTheme.honeyGold, StorybookTheme.skyBlue, StorybookTheme.leafGreen]
                    let count = 12
                    let step = size.width / CGFloat(count)
                    for i in 0..<count {
                        var tri = Path()
                        let x0 = CGFloat(i) * step
                        tri.move(to: CGPoint(x: x0 + 4, y: 0))
                        tri.addLine(to: CGPoint(x: x0 + step - 4, y: 0))
                        tri.addLine(to: CGPoint(x: x0 + step * 0.5, y: 26))
                        tri.closeSubpath()
                        ctx.fill(tri, with: .color(colors[i % colors.count].opacity(0.82)))
                    }

                case .bakery:
                    // Pastel candy stripes
                    let stripeW: CGFloat = 58
                    var x: CGFloat = 0
                    var idx = 0
                    while x < size.width {
                        if idx % 2 == 0 {
                            ctx.fill(Path(CGRect(x: x, y: 0, width: stripeW, height: floorY)), with: .color(Color.white.opacity(0.35)))
                        }
                        x += stripeW
                        idx += 1
                    }

                case .dinoLab:
                    // Playful lab blueprint dots & pastel stars
                    var gx: CGFloat = 32
                    while gx < size.width {
                        var gy: CGFloat = 32
                        while gy < floorY {
                            ctx.fill(Path(ellipseIn: CGRect(x: gx, y: gy, width: 4, height: 4)), with: .color(StorybookTheme.skyBlue.opacity(0.22)))
                            gy += 48
                        }
                        gx += 48
                    }
                }

                // Bright wooden / tiled floor
                let floorColor: Color = {
                    switch store.activeRoom {
                    case .treehouse: return Color(red: 0.80, green: 0.60, blue: 0.36)
                    case .bakery:    return Color(red: 0.96, green: 0.84, blue: 0.72)
                    case .dinoLab:   return Color(red: 0.65, green: 0.78, blue: 0.95)
                    }
                }()
                ctx.fill(Path(CGRect(x: 0, y: floorY, width: size.width, height: size.height - floorY)), with: .color(floorColor))

                var trim = Path()
                trim.move(to: CGPoint(x: 0, y: floorY))
                trim.addLine(to: CGPoint(x: size.width, y: floorY))
                ctx.stroke(trim, with: .color(Color.white.opacity(0.75)), lineWidth: 4)
            }
        }
    }

    // MARK: - Big Kid-Friendly Hotspot Wrapper

    @ViewBuilder
    private func kidsSpot<Content: View>(
        label: KText,
        solved: Bool = false,
        x: CGFloat,
        y: CGFloat,
        w: CGFloat,
        h: CGFloat,
        action: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) -> some View {
        Button(action: action) {
            ZStack(alignment: .bottom) {
                content()
                    .frame(width: w, height: h)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(
                                store.sparkleScan
                                ? StorybookTheme.sunnyOrange
                                : (solved ? StorybookTheme.leafGreen : Color.clear),
                                lineWidth: store.sparkleScan ? 3.5 : 2.2
                            )
                            .shadow(color: store.sparkleScan ? StorybookTheme.honeyGold.opacity(0.85) : .clear, radius: 10)
                    )

                HStack(spacing: 4) {
                    if solved {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                    Text(store.t(label))
                        .font(.system(size: 12.5, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.cocoaInk)
                        .lineLimit(1)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(
                    Capsule()
                        .fill(Color.white.opacity(0.95))
                        .overlay(Capsule().strokeBorder(StorybookTheme.honeyGold, lineWidth: 1.8))
                        .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
                )
                .offset(y: 14)
            }
        }
        .buttonStyle(.plain)
        .position(x: x, y: y)
    }

    // MARK: - ROOM 1: THE SUNNY TREEHOUSE

    @ViewBuilder
    private func treeFrontWall(w: CGFloat, h: CGFloat) -> some View {
        let s = store.state
        // Birdhouse Window
        kidsSpot(
            label: KText("Birdhouse Window", "小鸟窗户"),
            solved: s.chestUnlocked,
            x: w * 0.28, y: h * 0.39, w: min(w * 0.34, 260), h: min(h * 0.40, 210),
            action: { store.openModal(.treeBirdWindow) }
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: 22)
                    .fill(LinearGradient(colors: [Color(red: 0.58, green: 0.86, blue: 1.0), Color(red: 0.78, green: 0.94, blue: 1.0)], startPoint: .top, endPoint: .bottom))
                    .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(StorybookTheme.woodBorder, lineWidth: 6))
                VStack(spacing: 8) {
                    Text("☀️  ☁️")
                        .font(.system(size: 24))
                    HStack(spacing: 16) {
                        Text("🏠🔴").font(.system(size: 22))
                        Text("🏠🔵").font(.system(size: 22))
                        Text("🏠🟡").font(.system(size: 22))
                    }
                    Text(store.t("Tap to count birds!", "点击数小鸟！"))
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.cocoaInk)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.white.opacity(0.85)))
                }
            }
        }

        // Treehouse Trapdoor Hatch
        kidsSpot(
            label: s.rainbowSolved ? KText("Trapdoor (Ready!)", "活板门（已解锁！）") : KText("Rope Ladder Trapdoor", "绳梯活板门"),
            solved: s.escaped,
            x: w * 0.72, y: h * 0.56, w: min(w * 0.30, 235), h: min(h * 0.44, 230),
            action: { store.openModal(.treeTrapdoor) }
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(LinearGradient(colors: [StorybookTheme.skyBlue, Color(red: 0.16, green: 0.48, blue: 0.82)], startPoint: .top, endPoint: .bottom))
                    .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(StorybookTheme.woodBorder, lineWidth: 6))
                VStack(spacing: 10) {
                    Text(s.rainbowSolved ? "🌈✨" : "🔒")
                        .font(.system(size: 30))
                    Text("🌰🔑")
                        .font(.system(size: 38))
                    Text(s.rainbowSolved ? store.t("Use Acorn Key!", "用金橡果钥匙！") : store.t("Lights Off", "彩灯未亮"))
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
            }
        }
    }

    @ViewBuilder
    private func treeRightWall(w: CGFloat, h: CGFloat) -> some View {
        let s = store.state
        // Color Mixing Art Easel
        kidsSpot(
            label: KText("Color Mixing Easel", "混色画架"),
            solved: s.stickers.contains(where: { $0.id == "colors" }),
            x: w * 0.28, y: h * 0.43, w: min(w * 0.30, 230), h: min(h * 0.46, 235),
            action: { store.openModal(.treeEasel) }
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white)
                    .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(StorybookTheme.woodBorder, lineWidth: 5))
                VStack(spacing: 8) {
                    Text("🎨").font(.system(size: 38))
                    Text("🔴 + 🟡 = 🟠").font(.system(size: 16, weight: .bold))
                    Text("🔵 + 🟡 = 🟢").font(.system(size: 16, weight: .bold))
                    Text("🔴 + 🔵 = 🟣").font(.system(size: 16, weight: .bold))
                }
            }
        }

        // Collectible Magnet Wand
        if !s.magnetTaken {
            kidsSpot(
                label: KText("Magnet Wand", "磁铁小魔棒"),
                x: w * 0.53, y: h * 0.65, w: 92, h: 86,
                action: { store.pickupMagnetWand() }
            ) {
                KidsItemBadgeView(item: .magnetWand, size: 64)
                    .offset(y: floatUp ? -4 : 4)
            }
        }

        // 3-Number Toy Chest
        kidsSpot(
            label: s.chestUnlocked ? KText("Toy Chest (Open)", "玩具宝箱（已开）") : KText("Number Toy Chest", "数字玩具宝箱"),
            solved: s.chestLootTaken,
            x: w * 0.77, y: h * 0.56, w: min(w * 0.30, 238), h: min(h * 0.36, 185),
            action: { store.openModal(.treeToyChest) }
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(LinearGradient(colors: [StorybookTheme.sunnyOrange, Color(red: 0.85, green: 0.38, blue: 0.14)], startPoint: .top, endPoint: .bottom))
                    .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(StorybookTheme.honeyGold, lineWidth: 5))
                VStack(spacing: 10) {
                    Text("🧸").font(.system(size: 34))
                    HStack(spacing: 8) {
                        ForEach(0..<3, id: \.self) { i in
                            Text("\(s.chestDigits[i])")
                                .font(.system(size: 20, weight: .black, design: .rounded))
                                .foregroundColor(s.chestUnlocked ? StorybookTheme.leafGreen : StorybookTheme.cocoaInk)
                                .frame(width: 38, height: 42)
                                .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func treeBackWall(w: CGFloat, h: CGFloat) -> some View {
        let s = store.state
        kidsSpot(
            label: KText("Pattern Puzzle Shelf", "找规律玩具架"),
            solved: s.plugTaken,
            x: w * 0.50, y: h * 0.47, w: min(w * 0.58, 440), h: min(h * 0.52, 265),
            action: { store.openModal(.treePatternShelf) }
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: 22)
                    .fill(StorybookTheme.warmCard)
                    .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(StorybookTheme.woodBorder, lineWidth: 6))
                VStack(spacing: 14) {
                    Text("⭐ 🟢 🔺 ⭐ 🟢 ❓").font(.system(size: 24))
                    Text("🍎 🍌 🍎 🍌 ❓").font(.system(size: 24))
                    Text("2 · 4 · 6 · ❓")
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundColor(StorybookTheme.grapePurple)
                    Text(s.patternSolved ? store.t("Solved! Secret Cubby Open!", "全对啦！暗格已打开！") : store.t("Tap to solve 3 fun patterns!", "点击挑战 3 道找规律！"))
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(s.patternSolved ? StorybookTheme.leafGreen : StorybookTheme.softCocoa)
                }
            }
        }
    }

    @ViewBuilder
    private func treeLeftWall(w: CGFloat, h: CGFloat) -> some View {
        let s = store.state
        // Tree Knot-Hole
        kidsSpot(
            label: KText("Secret Knot-Hole", "神秘小树洞"),
            solved: s.knotHoleFished,
            x: w * 0.27, y: h * 0.47, w: min(w * 0.26, 200), h: min(h * 0.40, 210),
            action: { store.openModal(.treeKnotHole) }
        ) {
            ZStack {
                Circle()
                    .fill(Color(red: 0.30, green: 0.19, blue: 0.11))
                    .overlay(Circle().strokeBorder(StorybookTheme.woodBorder, lineWidth: 8))
                VStack(spacing: 8) {
                    Text(s.knotHoleFished ? "✨" : "🌰✨")
                        .font(.system(size: 40))
                    Text(s.knotHoleFished ? store.t("Empty", "已拿走") : store.t("Something shiny!", "里面亮晶晶！"))
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.honeyGold)
                }
            }
        }

        // Rainbow Lantern Mixer Box
        kidsSpot(
            label: KText("Rainbow Lantern Box", "彩虹灯混色盒"),
            solved: s.rainbowSolved,
            x: w * 0.70, y: h * 0.48, w: min(w * 0.38, 300), h: min(h * 0.44, 225),
            action: { store.openModal(.treeRainbowBox) }
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: 22)
                    .fill(StorybookTheme.warmCard)
                    .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(StorybookTheme.skyBlue, lineWidth: 5))
                VStack(spacing: 12) {
                    HStack(spacing: 14) {
                        ForEach(0..<3, id: \.self) { i in
                            Circle()
                                .fill(lanternDisplayColor(s.lanternColors[i]))
                                .frame(width: 48, height: 48)
                                .overlay(Circle().strokeBorder(StorybookTheme.cocoaInk.opacity(0.25), lineWidth: 2))
                        }
                    }
                    HStack(spacing: 12) {
                        Label(s.batteryInserted ? "🔋✓" : "🔋?", systemImage: s.batteryInserted ? "checkmark.circle.fill" : "plus.circle")
                            .foregroundColor(s.batteryInserted ? StorybookTheme.leafGreen : StorybookTheme.softCocoa)
                        Label(s.plugInserted ? "🌈✓" : "🌈?", systemImage: s.plugInserted ? "checkmark.circle.fill" : "plus.circle")
                            .foregroundColor(s.plugInserted ? StorybookTheme.leafGreen : StorybookTheme.softCocoa)
                    }
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                }
            }
        }
    }

    // MARK: - ROOM 2: THE CANDY BAKERY

    @ViewBuilder
    private func bakeryFrontWall(w: CGFloat, h: CGFloat) -> some View {
        let s = store.state
        kidsSpot(
            label: KText("Bakery Math Menu", "甜品加法价目板"),
            solved: s.regUnlocked,
            x: w * 0.28, y: h * 0.40, w: min(w * 0.34, 260), h: min(h * 0.42, 215),
            action: { store.openModal(.bakeMenuBoard) }
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(red: 0.16, green: 0.28, blue: 0.24))
                    .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(StorybookTheme.woodBorder, lineWidth: 6))
                VStack(spacing: 8) {
                    Text("🧁 = 4   🍩 = 3   🍪 = 5")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text("🧁+🍩  ·  🍪+🍩  ·  🧁+🍪")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.honeyGold)
                    Text(store.t("Tap to read clues!", "点开看加法谜题！"))
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.85))
                }
                .padding(12)
            }
        }

        kidsSpot(
            label: s.mixerSolved ? KText("Gingerbread Door (Ready!)", "姜饼大门（已解锁！）") : KText("Gingerbread Door", "姜饼甜品屋大门"),
            solved: s.escaped,
            x: w * 0.72, y: h * 0.50, w: min(w * 0.30, 230), h: min(h * 0.54, 275),
            action: { store.openModal(.bakeExitDoor) }
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: 28)
                    .fill(LinearGradient(colors: [Color(red: 0.78, green: 0.48, blue: 0.24), Color(red: 0.62, green: 0.35, blue: 0.15)], startPoint: .top, endPoint: .bottom))
                    .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(Color.white, style: StrokeStyle(lineWidth: 6, dash: [10, 6])))
                VStack(spacing: 12) {
                    Text(s.mixerSolved ? "⭐✨" : "🍬🔒")
                        .font(.system(size: 46))
                    Text(s.mixerSolved ? store.t("Place Star Cookie!", "放入星星饼干！") : store.t("Frosting Locked", "糖霜锁住啦"))
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
            }
        }
    }

    @ViewBuilder
    private func bakeryRightWall(w: CGFloat, h: CGFloat) -> some View {
        let s = store.state
        kidsSpot(
            label: KText("Toy Cash Register", "复古小收银机"),
            solved: s.regLootTaken,
            x: w * 0.35, y: h * 0.50, w: min(w * 0.38, 290), h: min(h * 0.42, 215),
            action: { store.openModal(.bakeCashRegister) }
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: 22)
                    .fill(StorybookTheme.berryPink)
                    .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(Color.white, lineWidth: 4))
                VStack(spacing: 12) {
                    HStack(spacing: 10) {
                        ForEach(0..<3, id: \.self) { i in
                            Text("\(s.regDigits[i])")
                                .font(.system(size: 24, weight: .black, design: .rounded))
                                .foregroundColor(s.regUnlocked ? StorybookTheme.leafGreen : StorybookTheme.cocoaInk)
                                .frame(width: 46, height: 48)
                                .background(RoundedRectangle(cornerRadius: 12).fill(Color.white))
                        }
                    }
                    Text(s.regUnlocked ? store.t("DRAWER OPEN!", "抽屉弹开啦！") : store.t("ADDITION CODE", "甜品加法密码"))
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                }
            }
        }

        if !s.whiskTaken {
            kidsSpot(
                label: KText("Bakery Whisk", "打蛋搅拌棒"),
                x: w * 0.76, y: h * 0.56, w: 96, h: 90,
                action: { store.pickupWhisk() }
            ) {
                KidsItemBadgeView(item: .whisk, size: 68)
                    .offset(y: floatUp ? -4 : 4)
            }
        }
    }

    @ViewBuilder
    private func bakeryBackWall(w: CGFloat, h: CGFloat) -> some View {
        let s = store.state
        kidsSpot(
            label: KText("Rainbow Candy Bells", "彩虹糖果音乐铃"),
            solved: s.frostingTaken,
            x: w * 0.50, y: h * 0.48, w: min(w * 0.62, 460), h: min(h * 0.46, 240),
            action: { store.openModal(.bakeCandyBells) }
        ) {
            let bellCols: [Color] = [StorybookTheme.berryPink, StorybookTheme.skyBlue, StorybookTheme.honeyGold, StorybookTheme.leafGreen, StorybookTheme.grapePurple]
            ZStack {
                RoundedRectangle(cornerRadius: 22)
                    .fill(StorybookTheme.warmCard)
                    .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(StorybookTheme.berryPink, lineWidth: 5))
                VStack(spacing: 14) {
                    Text("🎵 🩷 → 💛 → 💚 → 💙")
                        .font(.system(size: 20, weight: .bold))
                    HStack(spacing: 14) {
                        ForEach(0..<5, id: \.self) { i in
                            Circle()
                                .fill(bellCols[i])
                                .frame(width: 48, height: 48)
                                .overlay(Text("🔔").font(.system(size: 22)))
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func bakeryLeftWall(w: CGFloat, h: CGFloat) -> some View {
        let s = store.state
        kidsSpot(
            label: KText("Warm Cookie Oven", "暖呼呼烤箱"),
            solved: s.ovenOpened,
            x: w * 0.27, y: h * 0.50, w: min(w * 0.30, 228), h: min(h * 0.44, 225),
            action: { store.openModal(.bakeCookieOven) }
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(StorybookTheme.warmCard)
                    .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(StorybookTheme.sunnyOrange, lineWidth: 5))
                VStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(s.ovenOpened ? Color(white: 0.92) : StorybookTheme.honeyGold.opacity(0.65))
                        .frame(width: 140, height: 104)
                        .overlay(Text(s.ovenOpened ? "✨" : "🔥 🌓").font(.system(size: 34)))
                    Text(s.ovenOpened ? store.t("All Baked!", "已取出！") : store.t("Hot! Wear Mitt!", "好烫！戴手套！"))
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.sunnyOrange)
                }
            }
        }

        kidsSpot(
            label: KText("11-Scoop Mixer", "11勺糖珠搅拌机"),
            solved: s.mixerSolved,
            x: w * 0.72, y: h * 0.49, w: min(w * 0.36, 275), h: min(h * 0.46, 235),
            action: { store.openModal(.bakeMixer) }
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: 22)
                    .fill(StorybookTheme.warmCard)
                    .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(StorybookTheme.leafGreen, lineWidth: 5))
                VStack(spacing: 10) {
                    Text("🥣").font(.system(size: 46))
                    Text("\(store.currentScoopSum) / 11 " + store.t("Scoops", "勺"))
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundColor(store.currentScoopSum == 11 ? StorybookTheme.leafGreen : StorybookTheme.cocoaInk)
                }
            }
        }
    }

    // MARK: - ROOM 3: THE DINO SPACE LAB

    @ViewBuilder
    private func dinoFrontWall(w: CGFloat, h: CGFloat) -> some View {
        let s = store.state
        kidsSpot(
            label: KText("Solar System Poster", "太阳系科普图"),
            solved: s.planetsSolved,
            x: w * 0.28, y: h * 0.38, w: min(w * 0.34, 265), h: min(h * 0.38, 195),
            action: { store.openModal(.dinoPlanetBanner) }
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(red: 0.12, green: 0.16, blue: 0.36))
                    .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(StorybookTheme.honeyGold, lineWidth: 4))
                VStack(spacing: 10) {
                    Text("☀️  ☿  🌍  🔴  🪐")
                        .font(.system(size: 26))
                    Text("1 · 3 · 4 · 6")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.honeyGold)
                }
            }
        }

        kidsSpot(
            label: s.codingSolved ? KText("Rocket Hatch (Powered!)", "火箭门（已通电！）") : KText("Rocket Launch Hatch", "火箭发射舱门"),
            solved: s.escaped,
            x: w * 0.72, y: h * 0.49, w: min(w * 0.32, 245), h: min(h * 0.50, 250),
            action: { store.openModal(.dinoRocketHatch) }
        ) {
            ZStack {
                Circle()
                    .fill(s.codingSolved ? StorybookTheme.skyBlue : Color(red: 0.30, green: 0.38, blue: 0.55))
                    .overlay(Circle().strokeBorder(Color.white, lineWidth: 6))
                VStack(spacing: 8) {
                    Text(s.codingSolved ? "🚀✨" : "🔒")
                        .font(.system(size: 48))
                    Text(s.codingSolved ? store.t("Use Rocket Key!", "用火箭总钥匙！") : store.t("Needs Dino Power", "等待恐龙通电"))
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
            }
        }
    }

    @ViewBuilder
    private func dinoRightWall(w: CGFloat, h: CGFloat) -> some View {
        let s = store.state
        kidsSpot(
            label: KText("Dino Fossil Sandbox", "恐龙化石沙盘"),
            solved: s.sandBrushed,
            x: w * 0.30, y: h * 0.50, w: min(w * 0.34, 265), h: min(h * 0.40, 205),
            action: { store.openModal(.dinoSandbox) }
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(red: 0.96, green: 0.86, blue: 0.65))
                    .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(StorybookTheme.woodBorder, lineWidth: 5))
                VStack(spacing: 8) {
                    Text(s.sandBrushed ? "🐾  🐾  🐾" : "🏖️ ❓ 🏖️")
                        .font(.system(size: 36))
                    Text(s.sandBrushed ? "3 · 5 · 4 " + store.t("Toes!", "个脚趾！") : store.t("Brush the sand!", "用刷子扫沙！"))
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.cocoaInk)
                }
            }
        }

        if !s.brushTaken {
            kidsSpot(
                label: KText("Fossil Brush", "化石小毛刷"),
                x: w * 0.54, y: h * 0.66, w: 92, h: 86,
                action: { store.pickupFossilBrush() }
            ) {
                KidsItemBadgeView(item: .fossilBrush, size: 64)
                    .offset(y: floatUp ? -4 : 4)
            }
        }

        kidsSpot(
            label: KText("Space Gear Locker", "太空数字密码柜"),
            solved: s.lockerLootTaken,
            x: w * 0.78, y: h * 0.49, w: min(w * 0.28, 222), h: min(h * 0.46, 232),
            action: { store.openModal(.dinoLocker) }
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(StorybookTheme.skyBlue)
                    .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Color.white, lineWidth: 4))
                VStack(spacing: 12) {
                    Text(s.lockerUnlocked ? "🔓" : "🔐").font(.system(size: 36))
                    HStack(spacing: 6) {
                        ForEach(0..<3, id: \.self) { i in
                            Text("\(s.lockerDigits[i])")
                                .font(.system(size: 20, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                                .frame(width: 38, height: 42)
                                .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func dinoBackWall(w: CGFloat, h: CGFloat) -> some View {
        let s = store.state
        kidsSpot(
            label: KText("Planet Order Console", "行星排序控制台"),
            solved: s.crystalTaken,
            x: w * 0.50, y: h * 0.48, w: min(w * 0.60, 445), h: min(h * 0.46, 235),
            action: { store.openModal(.dinoPlanetConsole) }
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: 22)
                    .fill(Color(red: 0.14, green: 0.19, blue: 0.40))
                    .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(StorybookTheme.skyBlue, lineWidth: 5))
                VStack(spacing: 12) {
                    Text("🌍   🪐   ☿   🔴").font(.system(size: 38))
                    Text(s.planetsSolved ? store.t("Star Capsule Open!", "星光胶囊已开！") : store.t("Order planets from the Sun!", "按离太阳远近排行星！"))
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(s.planetsSolved ? StorybookTheme.leafGreen : StorybookTheme.honeyGold)
                }
            }
        }
    }

    @ViewBuilder
    private func dinoLeftWall(w: CGFloat, h: CGFloat) -> some View {
        let s = store.state
        kidsSpot(
            label: KText("Robo-Dino Coding Grid", "恐龙编程格子板"),
            solved: s.codingSolved,
            x: w * 0.50, y: h * 0.47, w: min(w * 0.56, 420), h: min(h * 0.52, 265),
            action: { store.openModal(.dinoCodingGrid) }
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: 22)
                    .fill(StorybookTheme.warmCard)
                    .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(StorybookTheme.grapePurple, lineWidth: 5))
                VStack(spacing: 10) {
                    Text("🦕  ➡️  ⭐")
                        .font(.system(size: 46))
                    Text(s.codingSolved ? store.t("Power Star Collected!", "能量星星已收集！") : (s.chipInserted ? store.t("Steer Robo-Dino to the Star!", "指挥恐龙走向星星！") : store.t("Insert Power Chip!", "请插入能量芯片！")))
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(s.codingSolved ? StorybookTheme.leafGreen : StorybookTheme.grapePurple)
                }
            }
        }
    }

    private func lanternDisplayColor(_ v: Int) -> Color {
        switch v {
        case 1: return StorybookTheme.sunnyOrange
        case 2: return StorybookTheme.leafGreen
        case 3: return StorybookTheme.grapePurple
        default: return StorybookTheme.berryPink
        }
    }
}
