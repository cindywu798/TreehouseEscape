import SwiftUI

struct KidsTitleView: View {
    @EnvironmentObject var store: TreehouseStore

    var body: some View {
        GeometryReader { geo in
            let isWide = geo.size.width > 740
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.99, green: 0.96, blue: 0.89),
                        StorybookTheme.creamCanvas,
                        Color(red: 0.90, green: 0.96, blue: 1.00)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    HStack {
                        HStack(spacing: 6) {
                            Text("🏡")
                            Text(store.t("AGES 6–12 · 9 REAL-WORLD KIDS ESCAPE ROOMS", "小学生真实房间 · 9 大益智密室逃脱"))
                                .font(.system(size: 12, weight: .heavy, design: .rounded))
                                .foregroundColor(StorybookTheme.leafGreen)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(Color.white.opacity(0.92)))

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
                        HStack(spacing: 38) {
                            roomPreviewShowcase
                                .frame(maxWidth: 440)
                            heroCopy(align: .leading)
                                .frame(maxWidth: 440)
                        }
                        .padding(.horizontal, 34)
                    } else {
                        VStack(spacing: 22) {
                            roomPreviewShowcase
                                .frame(maxWidth: 360)
                            heroCopy(align: .center)
                                .padding(.horizontal, 24)
                        }
                    }

                    Spacer()

                    HStack(spacing: 14) {
                        badgeChip("🏡", KText("9 Real Rooms · 36 Walls", "9 间真实房间 · 36 面实景"))
                        badgeChip("🖍️", KText("Apple Pencil Doodle Pad", "手写彩色算草板"))
                        badgeChip("✨", KText("No Ads · 100% Offline", "无广告 · 纯离线"))
                    }
                    .padding(.bottom, 20)
                }
            }
        }
    }

    private var roomPreviewShowcase: some View {
        VStack(spacing: 10) {
            Image("bed_w1")
                .resizable()
                .aspectRatio(16.0 / 9.0, contentMode: .fill)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Color.white, lineWidth: 5))
                .shadow(color: Color.black.opacity(0.16), radius: 16, y: 8)

            HStack(spacing: 8) {
                miniThumb("lib_w1")
                miniThumb("bak_w1")
                miniThumb("mus_w1")
                miniThumb("pet_w1")
            }
        }
    }

    private func miniThumb(_ name: String) -> some View {
        Image(name)
            .resizable()
            .aspectRatio(16.0 / 9.0, contentMode: .fill)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Color.white, lineWidth: 2.5))
    }

    private func heroCopy(align: HorizontalAlignment) -> some View {
        VStack(alignment: align, spacing: 14) {
            Text(store.t("SunnyRoom Escape", "阳光真实密室屋"))
                .font(.system(size: 40, weight: .black, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)

            Text(store.t("Everyday Room Detective for Kids", "小学生真实生活场景解谜"))
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.sunnyOrange)

            Text(store.t(
                "Explore 9 sunlit real-world rooms — Bedroom, Classroom, Kitchen, Library, Greenhouse, Art Studio, Corner Bakery, Science Museum, and Cozy Pet Shop! Solve math, fractions, magnets, circuits, clocks, and balance clues to escape!",
                "探索 9 间阳光真实生活场景：卧室、小学教室、温馨客厅、社区图书馆、植物温室、艺术画室、街角面包店、儿童科学博物馆与阳光萌宠店！用数学、分数、磁铁、电路、时钟和天平推理通关吧！"
            ))
            .font(.system(size: 15, weight: .medium, design: .rounded))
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
                        Text(store.t("All 9 Rooms", "选择 9 间房间"))
                    }
                    .padding(.horizontal, 6)
                }
                .buttonStyle(KidsBouncyButtonStyle(bg: StorybookTheme.leafGreen, fg: .white))

                Button {
                    store.enterRoom(.treehouse)
                } label: {
                    Text(store.t("Play Room 1!", "开始第 1 关！"))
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
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(StorybookTheme.cocoaInk)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Capsule().fill(Color.white.opacity(0.9)))
    }
}

struct KidsMapView: View {
    @EnvironmentObject var store: TreehouseStore

    var body: some View {
        GeometryReader { geo in
            let colsCount = geo.size.width > 940 ? 3 : (geo.size.width > 600 ? 2 : 1)
            let columns = Array(repeating: GridItem(.flexible(), spacing: 16, alignment: .top), count: colsCount)

            ZStack {
                StorybookTheme.creamCanvas.ignoresSafeArea()

                VStack(spacing: 14) {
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
                            Text(store.t("SUNNYROOM DETECTIVE MAP · 9 ROOMS", "阳光真实房间地图 · 共 9 关"))
                                .font(.system(size: 11, weight: .heavy, design: .rounded))
                                .foregroundColor(StorybookTheme.sunnyOrange)
                            Text(store.t("Pick Any Real Room to Explore!", "任选一间真实房间开始探险吧！"))
                                .font(.system(size: 21, weight: .black, design: .rounded))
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
                    .padding(.top, 14)

                    ScrollView(showsIndicators: false) {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(KidsRoomID.allCases) { room in roomCard(room) }
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 10)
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

        return VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .topLeading) {
                Image(room.previewImageName)
                    .resizable()
                    .aspectRatio(16.0 / 9.0, contentMode: .fill)
                    .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 15).strokeBorder(accent.opacity(0.6), lineWidth: 2))

                Text(store.t("ROOM \(room.badgeNumber)", "第 \(room.badgeNumber) 关"))
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(accent))
                    .padding(8)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(store.t(room.title))
                    .font(.system(size: 17.5, weight: .black, design: .rounded))
                    .foregroundColor(StorybookTheme.cocoaInk)
                    .lineLimit(1)
                Text(store.t(room.skillTag))
                    .font(.system(size: 11.5, weight: .bold, design: .rounded))
                    .foregroundColor(accent)
                    .lineLimit(1)
            }

            Text(store.t(room.storyIntro))
                .font(.system(size: 12.5, weight: .medium, design: .rounded))
                .foregroundColor(StorybookTheme.softCocoa)
                .lineSpacing(3)
                .lineLimit(3)

            HStack {
                if rec.completed {
                    HStack(spacing: 3) {
                        ForEach(1...3, id: \.self) { i in
                            Image(systemName: i <= rec.bestStars ? "star.fill" : "star")
                                .font(.system(size: 12))
                                .foregroundColor(StorybookTheme.honeyGold)
                        }
                    }
                    if let best = rec.bestSeconds {
                        Text(store.t("Best \(store.formattedTime(best))", "最佳 \(store.formattedTime(best))"))
                            .font(.system(size: 11.5, weight: .bold, design: .rounded))
                            .foregroundColor(StorybookTheme.leafGreen)
                    }
                } else if inProgress {
                    Label(store.t("Exploring · \(store.formattedTime(sess.elapsedSeconds))", "探险中 · \(store.formattedTime(sess.elapsedSeconds))"), systemImage: "hourglass")
                        .font(.system(size: 11.5, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.sunnyOrange)
                } else {
                    Label(store.t("Ready to Explore!", "等待小小侦探！"), systemImage: "sparkles")
                        .font(.system(size: 11.5, weight: .bold, design: .rounded))
                        .foregroundColor(StorybookTheme.softCocoa)
                }
                Spacer()
            }

            HStack(spacing: 8) {
                Button {
                    store.enterRoom(room)
                } label: {
                    Text(inProgress ? store.t("Keep Exploring!", "继续探索！") : (rec.completed ? store.t("Play Again!", "再玩一次！") : store.t("Enter Room!", "进入房间！")))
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
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(accent.opacity(0.45), lineWidth: 2.5))
        .shadow(color: Color.black.opacity(0.08), radius: 10, y: 5)
    }
}
