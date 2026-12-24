import SwiftUI

/// Renders each room's bespoke Pixar-3D sunlit real interior photo in a crisp 16:9 viewport
/// with invisible/translucent precision hotspots aligned directly over the real furniture!
struct KidsRoomWallView: View {
    @EnvironmentObject var store: TreehouseStore
    @State private var pulse = false

    var body: some View {
        GeometryReader { outer in
            // Preserve exact 16:9 framing so every furniture hotspot lands dead-center on all iPads & iPhones
            let targetAspect: CGFloat = 16.0 / 9.0
            let fitWidth = min(outer.size.width, outer.size.height * targetAspect)
            let fitHeight = fitWidth / targetAspect

            ZStack {
                StorybookTheme.creamCanvas

                ZStack {
                    Image(store.state.wall.imageName(for: store.activeRoom))
                        .resizable()
                        .scaledToFill()
                        .frame(width: fitWidth, height: fitHeight)
                        .clipped()

                    hotspotsOverlay(w: fitWidth, h: fitHeight)
                }
                .frame(width: fitWidth, height: fitHeight)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(StorybookTheme.woodBorder.opacity(0.45), lineWidth: 2)
                )
                .shadow(color: Color.black.opacity(0.14), radius: 12, y: 4)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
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
                withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }
        }
        .padding(8)
    }

    @ViewBuilder
    private func hotspotsOverlay(w: CGFloat, h: CGFloat) -> some View {
        let s = store.state
        switch (store.activeRoom, s.wall) {
        // MARK: ROOM 1 — MY SUNNY BEDROOM
        case (.treehouse, .front): // bed_w1: Window (left), Blue Bedroom Door (right)
            realSpot(KText("Window Birdhouses", "窗外鸟屋"), solved: s.chestUnlocked,
                     x: 0.245, y: 0.46, rw: 0.26, rh: 0.56, w: w, h: h) {
                store.openModal(.treeBirdWindow)
            }
            realSpot(s.rainbowSolved ? KText("Bedroom Door (Ready!)", "卧室门（已解锁！）") : KText("Bedroom Door", "天蓝色卧室门"),
                     solved: s.escaped, x: 0.785, y: 0.51, rw: 0.21, rh: 0.66, w: w, h: h) {
                store.openModal(.treeTrapdoor)
            }

        case (.treehouse, .right): // bed_w2: Art Poster (top-left), Magnet on desk (mid-left), Orange Toy Chest (right)
            realSpot(KText("Color Art Poster", "混色海报"), solved: s.stickers.contains(where: { $0.id == "colors" }),
                     x: 0.325, y: 0.31, rw: 0.16, rh: 0.34, w: w, h: h) {
                store.openModal(.treeEasel)
            }
            if !s.magnetTaken {
                pickupGlowSpot(KText("Toy Magnet", "小磁铁"), emoji: "🧲",
                               x: 0.38, y: 0.54, w: w, h: h) {
                    store.pickupMagnetWand()
                }
            }
            realSpot(s.chestUnlocked ? KText("Toy Chest (Open)", "玩具箱（已开）") : KText("Wooden Toy Chest", "玩具宝箱"),
                     solved: s.chestLootTaken, x: 0.82, y: 0.72, rw: 0.26, rh: 0.32, w: w, h: h) {
                store.openModal(.treeToyChest)
            }

        case (.treehouse, .back): // bed_w3: Under the Bed (bottom-left glint), Bookshelf Cubby (right)
            realSpot(KText("Under the Bed", "床底亮光"), solved: s.knotHoleFished,
                     x: 0.41, y: 0.79, rw: 0.34, rh: 0.19, w: w, h: h) {
                store.openModal(.treeKnotHole)
            }
            realSpot(KText("Bookshelf Puzzle", "书架找规律"), solved: s.plugTaken,
                     x: 0.835, y: 0.45, rw: 0.25, rh: 0.72, w: w, h: h) {
                store.openModal(.treePatternShelf)
            }

        case (.treehouse, .left): // bed_w4: Rainbow Night-Light Box above dresser (right)
            realSpot(KText("Rainbow Night-Light", "彩虹夜灯盒"), solved: s.rainbowSolved,
                     x: 0.73, y: 0.36, rw: 0.26, rh: 0.28, w: w, h: h) {
                store.openModal(.treeRainbowBox)
            }

        // MARK: ROOM 2 — THE SUNNY CLASSROOM
        case (.bakery, .front): // cls_w1: Green Chalkboard (left), Wooden Hallway Door (right)
            realSpot(KText("Chalkboard Math", "黑板加法题"), solved: s.regUnlocked,
                     x: 0.35, y: 0.40, rw: 0.48, rh: 0.48, w: w, h: h) {
                store.openModal(.bakeMenuBoard)
            }
            realSpot(s.mixerSolved ? KText("Hallway Door (Ready!)", "教室门（已解锁！）") : KText("Hallway Door", "教室大门"),
                     solved: s.escaped, x: 0.78, y: 0.50, rw: 0.22, rh: 0.72, w: w, h: h) {
                store.openModal(.bakeExitDoor)
            }

        case (.bakery, .right): // cls_w2: Coral Supply Box on desk (left-center), Wooden Spoon in cubby (right)
            realSpot(s.regUnlocked ? KText("Supply Box (Open)", "密码盒（已开）") : KText("Supply Lockbox", "粉色密码盒"),
                     solved: s.regLootTaken, x: 0.365, y: 0.54, rw: 0.16, rh: 0.19, w: w, h: h) {
                store.openModal(.bakeCashRegister)
            }
            if !s.whiskTaken {
                pickupGlowSpot(KText("Stir Spoon", "搅拌勺"), emoji: "🥄",
                               x: 0.695, y: 0.70, w: w, h: h) {
                    store.pickupWhisk()
                }
            }

        case (.bakery, .back): // cls_w3: Rainbow Xylophone & Music Stand on table (center)
            realSpot(KText("Rainbow Xylophone", "彩虹木琴"), solved: s.frostingTaken,
                     x: 0.51, y: 0.62, rw: 0.44, rh: 0.30, w: w, h: h) {
                store.openModal(.bakeCandyBells)
            }

        case (.bakery, .left): // cls_w4: Warm Science Cabinet (left), 11 mL Beaker Station (right)
            realSpot(KText("Warm Science Cabinet", "科学恒温箱"), solved: s.ovenOpened,
                     x: 0.24, y: 0.48, rw: 0.24, rh: 0.32, w: w, h: h) {
                store.openModal(.bakeCookieOven)
            }
            realSpot(KText("11 mL Beaker Station", "11 mL 科学量杯"), solved: s.mixerSolved,
                     x: 0.71, y: 0.55, rw: 0.32, rh: 0.28, w: w, h: h) {
                store.openModal(.bakeMixer)
            }

        // MARK: ROOM 3 — FAMILY KITCHEN & LIVING ROOM
        case (.dinoLab, .front): // hom_w1: Solar System Poster (left), French Glass Patio Door (right)
            realSpot(KText("Solar System Poster", "太阳系海报"), solved: s.planetsSolved,
                     x: 0.315, y: 0.38, rw: 0.30, rh: 0.34, w: w, h: h) {
                store.openModal(.dinoPlanetBanner)
            }
            realSpot(s.codingSolved ? KText("Patio Door (Ready!)", "后院门（已解锁！）") : KText("Backyard Patio Door", "法式玻璃后院门"),
                     solved: s.escaped, x: 0.735, y: 0.51, rw: 0.22, rh: 0.68, w: w, h: h) {
                store.openModal(.dinoRocketHatch)
            }

        case (.dinoLab, .right): // hom_w2: Flour Cutting Board (left), Pastry Brush (mid-left), Blue Key Safe (right)
            realSpot(KText("Flour Cutting Board", "撒粉木案板"), solved: s.sandBrushed,
                     x: 0.235, y: 0.64, rw: 0.32, rh: 0.20, w: w, h: h) {
                store.openModal(.dinoSandbox)
            }
            if !s.brushTaken {
                pickupGlowSpot(KText("Pastry Brush", "小毛刷"), emoji: "🖌️",
                               x: 0.435, y: 0.65, w: w, h: h) {
                    store.pickupFossilBrush()
                }
            }
            realSpot(KText("Kitchen Key Safe", "蓝色钥匙盒"), solved: s.lockerLootTaken,
                     x: 0.745, y: 0.37, rw: 0.14, rh: 0.26, w: w, h: h) {
                store.openModal(.dinoLocker)
            }

        case (.dinoLab, .back): // hom_w3: 3D Solar System Wooden Plaque on Living Room Cabinet (center)
            realSpot(KText("3D Planet Plaque", "立体行星木板"), solved: s.crystalTaken,
                     x: 0.50, y: 0.45, rw: 0.36, rh: 0.36, w: w, h: h) {
                store.openModal(.dinoPlanetConsole)
            }

        case (.dinoLab, .left): // hom_w4: Living Room 4x4 Checkered Play Rug & Red RC Toy Car (lower center)
            realSpot(KText("Play Rug & Red RC Car", "地毯遥控车跑道"), solved: s.codingSolved,
                     x: 0.50, y: 0.80, rw: 0.68, rh: 0.28, w: w, h: h) {
                store.openModal(.dinoCodingGrid)
            }
        }
    }

    // MARK: - Subtle Translucent Furniture Hotspot

    private func realSpot(
        _ label: KText,
        solved: Bool,
        x: CGFloat,
        y: CGFloat,
        rw: CGFloat,
        rh: CGFloat,
        w: CGFloat,
        h: CGFloat,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(store.sparkleScan ? StorybookTheme.honeyGold.opacity(0.22) : Color.white.opacity(0.01))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(
                                store.sparkleScan
                                ? StorybookTheme.sunnyOrange
                                : (solved ? StorybookTheme.leafGreen.opacity(0.65) : Color.white.opacity(0.32)),
                                style: StrokeStyle(lineWidth: store.sparkleScan ? 3.2 : 1.5, dash: store.sparkleScan ? [] : [6, 5])
                            )
                    )
                    .frame(width: w * rw, height: h * rh)

                HStack(spacing: 4) {
                    if solved {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 11))
                            .foregroundColor(StorybookTheme.leafGreen)
                    } else {
                        Circle()
                            .fill(StorybookTheme.honeyGold)
                            .frame(width: 7, height: 7)
                    }
                    Text(store.t(label))
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundColor(StorybookTheme.cocoaInk)
                        .lineLimit(1)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(Color.white.opacity(0.92))
                        .overlay(Capsule().strokeBorder(solved ? StorybookTheme.leafGreen : StorybookTheme.honeyGold, lineWidth: 1.5))
                        .shadow(color: .black.opacity(0.18), radius: 5, y: 2)
                )
                .offset(y: 12)
            }
        }
        .buttonStyle(.plain)
        .position(x: w * x, y: h * y)
    }

    private func pickupGlowSpot(
        _ label: KText,
        emoji: String,
        x: CGFloat,
        y: CGFloat,
        w: CGFloat,
        h: CGFloat,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 3) {
                ZStack {
                    Circle()
                        .fill(StorybookTheme.honeyGold.opacity(pulse ? 0.42 : 0.18))
                        .frame(width: 52, height: 52)
                    Circle()
                        .fill(Color.white.opacity(0.92))
                        .overlay(Circle().strokeBorder(StorybookTheme.sunnyOrange, lineWidth: 2.5))
                        .frame(width: 38, height: 38)
                        .overlay(Text(emoji).font(.system(size: 20)))
                }
                Text(store.t(label))
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundColor(StorybookTheme.cocoaInk)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Color.white.opacity(0.94)))
                    .shadow(color: .black.opacity(0.16), radius: 4, y: 2)
            }
        }
        .buttonStyle(.plain)
        .position(x: w * x, y: h * y)
    }
}
