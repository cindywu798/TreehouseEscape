import SwiftUI

struct KidsTitleView: View {
    @EnvironmentObject var store: TreehouseStore
    @State private var bounce = false

    var body: some View {
        GeometryReader { geo in
            let isWide = geo.size.width > 740
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.72, green: 0.92, blue: 1.00),
                        StorybookTheme.creamCanvas,
                        Color(red: 0.85, green: 0.97, blue: 0.86)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    HStack {
                        HStack(spacing: 6) {
                            Text("🐿️")
                            Text(store.t("AGES 6–12 · KID-SAFE PUZZLE ADVENTURE", "适合小学生 · 益智密室大冒险"))
                                .font(.system(size: 12, weight: .heavy, design: .rounded))
                                .foregroundColor(StorybookTheme.leafGreen)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(Color.white.opacity(0.9)))

                        Spacer()

                        Button {
                            store.toggleLang()
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "globe")
                                Text(store.lang == .en ? "EN / 中文" : "中文 / EN")
                            }
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.cocoaInk)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(Color.white))
                            .overlay(Capsule().strokeBorder(StorybookTheme.honeyGold, lineWidth: 2))
                        }
                    }
                    .padding(.horizontal, 26)
                    .padding(.top, 18)

                    Spacer()

                    if isWide {
                        HStack(spacing: 42) {
                            mascotMedallion(size: 250)
                            heroCopy(align: .leading)
                                .frame(maxWidth: 460)
                        }
                        .padding(.horizontal, 36)
                    } else {
                        VStack(spacing: 24) {
                            mascotMedallion(size: 184)
                            heroCopy(align: .center)
                                .padding(.horizontal, 24)
                        }
                    }

                    Spacer()

                    HStack(spacing: 18) {
                        badgeChip("🌳", KText("3 Fun Rooms", "3 座奇趣密室"))
                        badgeChip("🖍️", KText("Crayon Sketchpad", "彩色画板草稿纸"))
                        badgeChip("✨", KText("No Ads · 100% Offline", "无广告 · 纯离线"))
                    }
                    .padding(.bottom, 22)
                }
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 1.9).repeatForever(autoreverses: true)) {
                    bounce = true
                }
            }
        }
    }

    private func mascotMedallion(size: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.99, green: 0.91, blue: 0.65), StorybookTheme.honeyGold],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .overlay(Circle().strokeBorder(Color.white, lineWidth: 6))
                .shadow(color: StorybookTheme.sunnyOrange.opacity(0.32), radius: 18, y: 10)

            VStack(spacing: 4) {
                Text("🌳")
                    .font(.system(size: size * 0.36))
                HStack(spacing: 10) {
                    Text("🐿️").font(.system(size: size * 0.24))
                    Text("🔑").font(.system(size: size * 0.20))
                }
            }
            .offset(y: bounce ? -6 : 6)
        }
    }

    private func heroCopy(align: HorizontalAlignment) -> some View {
        VStack(alignment: align, spacing: 14) {
            Text(store.t("TreehouseEscape", "秘密树屋大逃脱"))
                .font(.system(size: 42, weight: .black, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)

            Text(store.t("Pip the Squirrel's Puzzle Adventure", "小松鼠皮普的奇趣解谜之旅"))
                .font(.system(size: 19, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.sunnyOrange)

            Text(store.t(
                "Explore 3 bright storybook rooms! Count birds, mix rainbow colors, solve bakery addition, brush dino fossils, and code Robo-Dino to escape!",
                "探索 3 座阳光绘本密室！数小鸟、玩混色魔法、算甜品加法、挖恐龙化石、编恐龙路线，动动脑筋开心闯关！"
            ))
            .font(.system(size: 15.5, weight: .medium, design: .rounded))
            .foregroundColor(StorybookTheme.softCocoa)
            .multilineTextAlignment(align == .leading ? .leading : .center)
            .lineSpacing(4)

            HStack(spacing: 14) {
                Button {
                    store.route = .map
                    KidsHaptics.shared.pop()
                    MarimbaSoundEngine.shared.playPickupSparkle()
                } label: {
                    HStack(spacing: 8) {
                        Text("🗺️")
                        Text(store.t("Adventure Map", "冒险地图"))
                    }
                    .padding(.horizontal, 6)
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))

                Button {
                    store.enterRoom(.treehouse)
                } label: {
                    Text(store.t("Play Room 1!", "马上玩第1关！"))
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.honeyGold, fg: StorybookTheme.cocoaInk))
            }
            .padding(.top, 6)
        }
    }

    private func badgeChip(_ emoji: String, _ text: KText) -> some View {
        HStack(spacing: 5) {
            Text(emoji)
            Text(store.t(text))
                .font(.system(size: 12.5, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Capsule().fill(Color.white.opacity(0.88)))
    }
}

struct KidsMapView: View {
    @EnvironmentObject var store: TreehouseStore

    var body: some View {
        GeometryReader { geo in
            let isWide = geo.size.width > 800
            ZStack {
                StorybookTheme.creamCanvas.ignoresSafeArea()

                VStack(spacing: 16) {
                    HStack {
                        Button {
                            store.route = .title
                            KidsHaptics.shared.pop()
                        } label: {
                            Label(store.t("Home", "首页"), systemImage: "chevron.left")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(Color.white))
                                .overlay(Capsule().strokeBorder(StorybookTheme.honeyGold, lineWidth: 2))
                        }

                        Spacer()

                        VStack(spacing: 2) {
                            Text(store.t("PIP'S ADVENTURE MAP", "皮普的秘密冒险地图"))
                                .font(.system(size: 11, weight: .heavy, design: .rounded))
                                .foregroundColor(StorybookTheme.sunnyOrange)
                            Text(store.t("Pick a Room to Explore!", "选一座密室开始探险吧！"))
                                .font(.system(size: 22, weight: .black, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                        }

                        Spacer()

                        Button {
                            store.toggleLang()
                        } label: {
                            Text(store.lang.shortLabel)
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(StorybookTheme.cocoaInk)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(Color.white))
                                .overlay(Capsule().strokeBorder(StorybookTheme.honeyGold, lineWidth: 2))
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)

                    ScrollView(showsIndicators: false) {
                        if isWide {
                            HStack(alignment: .top, spacing: 18) {
                                ForEach(KidsRoomID.allCases) { room in
                                    roomCard(room)
                                }
                            }
                            .padding(.horizontal, 24)
                            .padding(.vertical, 10)
                        } else {
                            VStack(spacing: 16) {
                                ForEach(KidsRoomID.allCases) { room in
                                    roomCard(room)
                                }
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                        }
                    }
                }
            }
        }
    }

    private func roomCard(_ room: KidsRoomID) -> some View {
        let rec = store.records[room] ?? KidsRoomRecord()
        let sess = store.sessions[room] ?? KidsRoomState()
        let accent = StorybookTheme.hex(room.accentHex)
        let inProgress = sess.elapsedSeconds > 0 && !sess.escaped

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(store.t("ROOM \(room.badgeNumber)", "第 \(room.badgeNumber) 关"))
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(accent))
                    Text(store.t(room.title))
                        .font(.system(size: 20, weight: .black, design: .rounded))
                        .foregroundColor(StorybookTheme.cocoaInk)
                    Text(store.t(room.skillTag))
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(accent)
                }
                Spacer()
                Text(room.emoji)
                    .font(.system(size: 46))
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 16).fill(accent.opacity(0.14)))

            Text(store.t(room.storyIntro))
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)

            HStack {
                if rec.completed {
                    HStack(spacing: 3) {
                        ForEach(1...3, id: \.self) { i in
                            Image(systemName: i <= rec.bestStars ? "star.fill" : "star")
                                .foregroundColor(StorybookTheme.honeyGold)
                        }
                    }
                    if let best = rec.bestSeconds {
                        Text(store.t("Best \(store.formattedTime(best))", "最佳 \(store.formattedTime(best))"))
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                } else if inProgress {
                    Label(store.t("Exploring · \(store.formattedTime(sess.elapsedSeconds))", "探险中 · \(store.formattedTime(sess.elapsedSeconds))"), systemImage: "hourglass")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.sunnyOrange)
                } else {
                    Label(store.t("Ready to Explore!", "等待小小探险家！"), systemImage: "sparkles")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.softCocoa)
                }
                Spacer()
            }

            HStack(spacing: 10) {
                Button {
                    store.enterRoom(room)
                } label: {
                    Text(inProgress ? store.t("Keep Playing!", "继续探险！") : (rec.completed ? store.t("Play Again!", "再玩一次！") : store.t("Start Room!", "进入密室！")))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: accent, fg: .white))

                if inProgress || sess.escaped {
                    Button {
                        store.resetRoom(room)
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                    }
                    .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.creamCanvas, fg: StorybookTheme.cocoaInk))
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 22).fill(Color.white))
        .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(accent.opacity(0.45), lineWidth: 2.5))
        .shadow(color: Color.black.opacity(0.08), radius: 12, y: 6)
    }
}
