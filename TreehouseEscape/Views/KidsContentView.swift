import SwiftUI

struct KidsContentView: View {
    @EnvironmentObject var store: TreehouseStore

    var body: some View {
        Group {
            switch store.route {
            case .title:
                KidsTitleView()
            case .map:
                KidsMapView()
            case .playing:
                KidsGameView()
            case .doorsMap:
                HundredDoorsMapView()
            case .doorsPlaying:
                HundredDoorsPlayView()
            }
        }
        .animation(.easeInOut(duration: 0.25), value: store.route)
    }
}
