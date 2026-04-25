import SwiftUI

struct KeioSportsClub: Identifiable {
    let id = UUID()
    let name: String
    let url: String
    let website: String?
    let sport: String?
    let founded: String?
    let joined: String?
    let members: String?
    let location: String?
    let frequency: String?
    let instagram: String?
    let instagramHandle: String?
}

struct KeioSportsClubsView: View {
    @State private var searchText = ""
    @State private var selectedCategory: ClubCategory = .all
    @State private var selectedClub: KeioSportsClub? = nil

    enum ClubCategory: String, CaseIterable {
        case all = "すべて"
        case martial = "武道・格闘技"
        case water = "水泳・水上"
        case ball = "球技"
        case outdoor = "アウトドア"
        case track = "陸上・競技"
        case other = "その他"

        var icon: String {
            switch self {
            case .all: return "square.grid.2x2"
            case .martial: return "figure.martial.arts"
            case .water: return "figure.pool.swim"
            case .ball: return "figure.baseball"
            case .outdoor: return "figure.hiking"
            case .track: return "figure.run"
            case .other: return "sparkles"
            }
        }
    }

    var filteredClubs: [KeioSportsClub] {
        let base: [KeioSportsClub]
        switch selectedCategory {
        case .all:
            base = clubs
        case .martial:
            base = clubs.filter {
                ["柔道", "剣道", "弓道", "相撲", "空手", "少林寺拳法", "日本拳法", "合気道", "ボクシング", "レスリング", "フェンシング"].contains(where: $0.sport?.contains ?? { _ in false }) ||
                $0.name.contains("柔道") || $0.name.contains("剣道") || $0.name.contains("弓術") || $0.name.contains("相撲") || $0.name.contains("空手") || $0.name.contains("少林寺拳法") || $0.name.contains("拳法部") || $0.name.contains("合氣道") || $0.name.contains("ボクシング") || $0.name.contains("レスリング") || $0.name.contains("フェンシング")
            }
        case .water:
            base = clubs.filter {
                $0.name.contains("水泳") || $0.name.contains("飛込") || $0.name.contains("水球") || $0.name.contains("ボート") || $0.name.contains("カヌー") || $0.name.contains("ヨット") || $0.name.contains("水上スキー")
            }
        case .ball:
            base = clubs.filter {
                $0.name.contains("野球") || $0.name.contains("サッカー") || $0.name.contains("テニス") || $0.name.contains("バスケ") || $0.name.contains("バレー") || $0.name.contains("ラグビー") || $0.name.contains("ホッケー") || $0.name.contains("ハンドボール") || $0.name.contains("ソフトテニス") || $0.name.contains("バドミントン") || $0.name.contains("アメリカンフットボール") || $0.name.contains("ラクロス")
            }
        case .outdoor:
            base = clubs.filter {
                $0.name.contains("山岳") || $0.name.contains("スキー") || $0.name.contains("自動車") || $0.name.contains("航空") || $0.name.contains("ゴルフ") || $0.name.contains("馬術")
            }
        case .track:
            base = clubs.filter {
                $0.name.contains("陸上") || $0.name.contains("競走") || $0.name.contains("体操") || $0.name.contains("スケート") || $0.name.contains("重量挙") || $0.name.contains("自転車")
            }
        case .other:
            var categorized: [KeioSportsClub] = []
            categorized += clubs.filter {
                ["柔道", "剣道", "弓道", "相撲", "空手", "少林寺拳法", "日本拳法", "合気道", "ボクシング", "レスリング", "フェンシング"].contains(where: $0.sport?.contains ?? { _ in false }) ||
                $0.name.contains("柔道") || $0.name.contains("剣道") || $0.name.contains("弓術") || $0.name.contains("相撲") || $0.name.contains("空手") || $0.name.contains("少林寺拳法") || $0.name.contains("拳法部") || $0.name.contains("合氣道") || $0.name.contains("ボクシング") || $0.name.contains("レスリング") || $0.name.contains("フェンシング")
            }
            categorized += clubs.filter { $0.name.contains("水泳") || $0.name.contains("飛込") || $0.name.contains("水球") || $0.name.contains("ボート") || $0.name.contains("カヌー") || $0.name.contains("ヨット") || $0.name.contains("水上スキー") }
            categorized += clubs.filter { $0.name.contains("野球") || $0.name.contains("サッカー") || $0.name.contains("テニス") || $0.name.contains("バスケ") || $0.name.contains("バレー") || $0.name.contains("ラグビー") || $0.name.contains("ホッケー") || $0.name.contains("ハンドボール") || $0.name.contains("ソフトテニス") || $0.name.contains("バドミントン") || $0.name.contains("アメリカンフットボール") || $0.name.contains("ラクロス") }
            categorized += clubs.filter { $0.name.contains("山岳") || $0.name.contains("スキー") || $0.name.contains("自動車") || $0.name.contains("航空") || $0.name.contains("ゴルフ") || $0.name.contains("馬術") }
            categorized += clubs.filter { $0.name.contains("陸上") || $0.name.contains("競走") || $0.name.contains("体操") || $0.name.contains("スケート") || $0.name.contains("重量挙") || $0.name.contains("自転車") }
            let categorizedIds = Set(categorized.map { $0.id })
            base = clubs.filter { !categorizedIds.contains($0.id) }
        }
        if searchText.isEmpty { return base }
        return base.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            ($0.sport?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.location?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(ClubCategory.allCases, id: \.self) { cat in
                            CategoryButton(cat: cat, isSelected: selectedCategory == cat) {
                                selectedCategory = cat
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }

                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredClubs) { club in
                            ClubCard(club: club)
                                .onTapGesture {
                                    selectedClub = club
                                }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("慶應体育会")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "部活を検索")
            .sheet(item: $selectedClub) { club in
                ClubDetailView(club: club)
            }
        }
    }
}

struct CategoryButton: View {
    let cat: KeioSportsClubsView.ClubCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: cat.icon)
                    .font(.system(size: 14))
                Text(cat.rawValue)
                    .font(.system(size: 13, weight: .semibold))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? Color.red : Color(.secondarySystemGroupedBackground))
            .foregroundColor(isSelected ? .white : .primary)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct ClubCard: View {
    let club: KeioSportsClub

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(accentColor.opacity(0.15))
                Image(systemName: iconName)
                    .font(.system(size: 24))
                    .foregroundColor(accentColor)
            }
            .frame(width: 56, height: 56)

            VStack(alignment: .leading, spacing: 4) {
                Text(club.name)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.primary)

                if let sport = club.sport {
                    Text(sport)
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }

                if let members = club.members {
                    HStack(spacing: 4) {
                        Image(systemName: "person.2.fill")
                            .font(.system(size: 10))
                        Text(members)
                            .font(.system(size: 12))
                    }
                    .foregroundColor(.secondary)
                }
            }

            Spacer()

            if club.instagram != nil {
                Image(systemName: "link.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.pink)
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.secondary)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    var accentColor: Color {
        let sport = club.sport ?? club.name
        if sport.contains("水泳") || sport.contains("飛込") || sport.contains("水球") || sport.contains("ボート") || sport.contains("カヌー") || sport.contains("ヨット") || sport.contains("水上") {
            return .blue
        } else if sport.contains("野球") || sport.contains("サッカー") || sport.contains("テニス") || sport.contains("バスケ") || sport.contains("バレー") || sport.contains("ラグビー") || sport.contains("ホッケー") || sport.contains("ハンド") || sport.contains("ソフトテニス") || sport.contains("バドミントン") || sport.contains("ラクロス") {
            return .green
        } else if sport.contains("柔道") || sport.contains("剣道") || sport.contains("弓道") || sport.contains("空手") || sport.contains("相撲") || sport.contains("ボクシング") || sport.contains("レスリング") || sport.contains("合気道") || sport.contains("拳法") || sport.contains("フェンシング") {
            return .red
        } else if sport.contains("陸上") || sport.contains("競走") || sport.contains("体操") || sport.contains("スケート") || sport.contains("重量挙") || sport.contains("自転車") {
            return .orange
        } else if sport.contains("山岳") || sport.contains("スキー") || sport.contains("自動車") || sport.contains("航空") || sport.contains("ゴルフ") || sport.contains("馬術") {
            return .purple
        }
        return .indigo
    }

    var iconName: String {
        let sport = club.sport ?? club.name
        if sport.contains("水泳") || sport.contains("飛込") || sport.contains("水球") { return "figure.pool.swim" }
        if sport.contains("ボート") || sport.contains("カヌー") { return "figure.rower" }
        if sport.contains("ヨット") { return "sailboat.fill" }
        if sport.contains("柔道") { return "figure.martial.arts" }
        if sport.contains("剣道") { return "figure.fencing" }
        if sport.contains("弓道") || sport.contains("洋弓") { return "arrow.turn.right.up" }
        if sport.contains("野球") || sport.contains("軟式") || sport.contains("準硬") { return "figure.baseball" }
        if sport.contains("サッカー") { return "figure.soccer" }
        if sport.contains("テニス") || sport.contains("ソフトテニス") { return "figure.tennis" }
        if sport.contains("バスケ") { return "figure.basketball" }
        if sport.contains("バレー") { return "figure.volleyball" }
        if sport.contains("ラグビー") || sport.contains("アメリカンフットボール") { return "figure.american.football" }
        if sport.contains("ホッケー") { return "figure.hockey" }
        if sport.contains("ハンドボール") { return "figure.handball" }
        if sport.contains("バドミントン") { return "figure.badminton" }
        if sport.contains("ラクロス") { return "figure.lacrosse" }
        if sport.contains("陸上") || sport.contains("競走") { return "figure.run" }
        if sport.contains("スケート") { return "figure.ice.skating" }
        if sport.contains("体操") { return "figure.gymnastics" }
        if sport.contains("山岳") { return "figure.hiking" }
        if sport.contains("スキー") { return "figure.skiing" }
        if sport.contains("自動車") { return "car.fill" }
        if sport.contains("航空") { return "airplane" }
        if sport.contains("ゴルフ") { return "figure.golf" }
        if sport.contains("馬術") { return "horse" }
        if sport.contains("重量挙") { return "dumbbell.fill" }
        if sport.contains("自転車") { return "bicycle" }
        if sport.contains("ボクシング") || sport.contains("空手") || sport.contains("合気道") || sport.contains("相撲") || sport.contains("拳法") || sport.contains("レスリング") || sport.contains("フェンシング") { return "figure.boxing" }
        if sport.contains("水上スキー") { return "figure.water.fitness" }
        if sport.contains("応援") || sport.contains("応援指導") { return "megaphone.fill" }
        if sport.contains("射撃") { return "target" }
        if sport.contains("卓球") { return "table.furniture.fill" }
        return "sportscourt.fill"
    }
}

struct ClubDetailView: View {
    let club: KeioSportsClub
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerSection

                    if let sport = club.sport {
                        infoRow(icon: "sportscourt.fill", title: "種目", value: sport)
                    }
                    if let founded = club.founded {
                        infoRow(icon: "calendar", title: "創部", value: founded)
                    }
                    if let joined = club.joined {
                        infoRow(icon: "checkmark.shield", title: "体育会加入", value: joined)
                    }
                    if let members = club.members {
                        infoRow(icon: "person.2.fill", title: "部員数", value: members)
                    }
                    if let location = club.location {
                        infoRow(icon: "mappin.and.ellipse", title: "活動場所", value: location)
                    }
                    if let frequency = club.frequency {
                        infoRow(icon: "clock.fill", title: "練習頻度", value: frequency)
                    }

                    if let website = club.website, let url = URL(string: website) {
                        Link(destination: url) {
                            HStack {
                                Image(systemName: "globe")
                                Text("公式サイト")
                                Spacer()
                                Image(systemName: "arrow.up.right.square")
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.indigo)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }

                    if let instagram = club.instagram, let handle = club.instagramHandle, let url = URL(string: instagram) {
                        Link(destination: url) {
                            HStack {
                                Image(systemName: "camera.fill")
                                Text("Instagram: \(handle)")
                                Spacer()
                                Image(systemName: "arrow.up.right.square")
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .padding()
                            .background(
                                LinearGradient(colors: [.purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }

                    if let url = URL(string: club.url) {
                        Link(destination: url) {
                            HStack {
                                Image(systemName: "link")
                                Text("体育会公式ページ")
                                Spacer()
                                Image(systemName: "arrow.up.right.square")
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                            .padding()
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                            )
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
            .navigationTitle(club.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
            .background(Color(.systemGroupedBackground))
        }
    }

    var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "sportscourt.fill")
                .font(.system(size: 48))
                .foregroundColor(.red)
            Text(club.name)
                .font(.system(size: 24, weight: .bold))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    func infoRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.red)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.primary)
            }

            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
}

// MARK: - Data

let clubs: [KeioSportsClub] = [
    KeioSportsClub(name: "柔道部", url: "https://www.uaa.keio.ac.jp/club/judo/index.html", website: "http://keiojudo.net/athletic/", sport: "柔道", founded: "1877年", joined: "1892年", members: "男子22名 / 女子7名 / 合計29名", location: "日吉柔道場、三田綱町柔道場", frequency: "週6回", instagram: "https://www.instagram.com/keio_judo/", instagramHandle: "@keio_judo"),
    KeioSportsClub(name: "剣道部", url: "https://www.uaa.keio.ac.jp/club/kendo/index.html", website: "http://keiokendo.jp/", sport: "剣道", founded: "1878年", joined: "1892年", members: "85名", location: "日吉記念館別館内剣道場", frequency: "週5-6回", instagram: "https://www.instagram.com/keio_kendo_1878/", instagramHandle: "@keio_kendo_1878"),
    KeioSportsClub(name: "弓術部", url: "https://www.uaa.keio.ac.jp/club/kyudo/index.html", website: "https://keio-japanese-archery.site/", sport: "弓道", founded: "1892年", joined: "1892年", members: "男子31名 / 女子12名 / 合計43名", location: "志正弓道場(日吉蝮谷)、正己弓道場(三田綱町武道館2F)", frequency: "週6回", instagram: "https://www.instagram.com/keio.kyudo.kqc/", instagramHandle: "@keio.kyudo.kqc"),
    KeioSportsClub(name: "端艇部（ボート）", url: "https://www.uaa.keio.ac.jp/club/rowing/index.html", website: "http://www.keiorowing.com/", sport: "ボート", founded: "1889年", joined: "1892年", members: "男子41名 / 女子9名 / 合計50名", location: "戸田オリンピックボートコース（戸田公園）、荒川", frequency: "週11回", instagram: "https://www.instagram.com/keio_rowing/", instagramHandle: "@keio_rowing"),
    KeioSportsClub(name: "端艇部（カヌー）", url: "https://www.uaa.keio.ac.jp/club/canoe/index.html", website: "https://keiocanoe.wixsite.com/keio-canoe-team", sport: "カヌー", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_canoe/", instagramHandle: "@keio_canoe"),
    KeioSportsClub(name: "水泳部（競泳部門）", url: "https://www.uaa.keio.ac.jp/club/swimming_race/index.html", website: "http://www.keioswim.jp", sport: "競泳", founded: "1902年", joined: "1902年", members: "男子20名 / 女子8名 / 合計28名", location: "日吉協生館プール", frequency: "週10回", instagram: "https://www.instagram.com/keioswim/", instagramHandle: "@keioswim"),
    KeioSportsClub(name: "水泳部（飛込部門）", url: "https://www.uaa.keio.ac.jp/club/diving/index.html", website: "http://keiodivingteam.wixsite.com/official", sport: "飛込", founded: "1902年", joined: "1902年", members: "合計1名", location: "日吉協生館プール", frequency: "週6回", instagram: nil, instagramHandle: nil),
    KeioSportsClub(name: "水泳部（水球部門）", url: "https://www.uaa.keio.ac.jp/club/water_polo/index.html", website: "https://www.keiowaterpolo.club", sport: "水球", founded: "1902年（水泳部1915年創部）", joined: "1902年", members: "男子23名 / 女子5名 / 合計28名", location: "日吉協生館プール", frequency: "週6回", instagram: "https://www.instagram.com/keio_wp/", instagramHandle: "@keio_wp"),
    KeioSportsClub(name: "野球部", url: "https://www.uaa.keio.ac.jp/club/baseball/index.html", website: "http://baseball.sfc.keio.ac.jp/", sport: "硬式野球", founded: "1888年", joined: "1892年", members: "男子147名 / 女子14名 / 合計161名", location: "下田野球場", frequency: "週6回", instagram: "https://www.instagram.com/keiobbcofficial/", instagramHandle: "@keiobbcofficial"),
    KeioSportsClub(name: "蹴球部", url: "https://www.uaa.keio.ac.jp/club/rugby_football/index.html", website: "https://keiorugby.com", sport: "ラグビー", founded: "1899年", joined: "1903年", members: "男子93名 / 女子10名 / 合計103名", location: "日吉・下田ラグビーグラウンド", frequency: "週6回", instagram: "https://www.instagram.com/keio_rugby_1899/", instagramHandle: "@keio_rugby_1899"),
    KeioSportsClub(name: "庭球部（男子）", url: "https://www.uaa.keio.ac.jp/club/tennis_men/index.html", website: "https://www.keiotennis.com", sport: "硬式テニス", founded: "1901年", joined: "1901年", members: "男子37名 / 合計56名", location: "蝮谷テニスコート", frequency: "週6回", instagram: "https://www.instagram.com/keio_tennis/", instagramHandle: "@keio_tennis"),
    KeioSportsClub(name: "庭球部（女子）", url: "https://www.uaa.keio.ac.jp/club/tennis_women/index.html", website: nil, sport: "硬式テニス", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_tennis/", instagramHandle: "@keio_tennis"),
    KeioSportsClub(name: "器械体操部", url: "https://www.uaa.keio.ac.jp/club/gymnastics_trampoline/index.html", website: nil, sport: "器械体操・トランポリン", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keiogymnastics_trampoline/", instagramHandle: "@keiogymnastics_trampoline"),
    KeioSportsClub(name: "競走部", url: "https://www.uaa.keio.ac.jp/club/athletics/index.html", website: "http://keio-tf.org/", sport: "陸上競技", founded: "1917年", joined: "1917年", members: "男子114人 / 女子32人 / 合計146人", location: "日吉陸上競技場", frequency: "週5回", instagram: "https://www.instagram.com/keio_tf/", instagramHandle: "@keio_tf"),
    KeioSportsClub(name: "馬術部", url: "https://www.uaa.keio.ac.jp/club/equestrian/index.html", website: nil, sport: "馬術", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_equestrian/", instagramHandle: "@keio_equestrian"),
    KeioSportsClub(name: "ホッケー部（男子）", url: "https://www.uaa.keio.ac.jp/club/hockey_men/index.html", website: nil, sport: "ホッケー", founded: "1906年", joined: "1919年", members: "男子27名 / 女子2名 / 合計29名", location: "日吉下田ホッケーグラウンド", frequency: "週6回", instagram: "https://www.instagram.com/keiohockey_men/", instagramHandle: "@keiohockey_men"),
    KeioSportsClub(name: "ホッケー部（女子）", url: "https://www.uaa.keio.ac.jp/club/hockey_women/index.html", website: nil, sport: "ホッケー", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keiowomenshockey/", instagramHandle: "@keiowomenshockey"),
    KeioSportsClub(name: "相撲部", url: "https://www.uaa.keio.ac.jp/club/sumo/index.html", website: nil, sport: "相撲", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_sumo/", instagramHandle: "@keio_sumo"),
    KeioSportsClub(name: "山岳部", url: "https://www.uaa.keio.ac.jp/club/mountaineering/index.html", website: nil, sport: "山岳", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_alpine_club/", instagramHandle: "@keio_alpine_club"),
    KeioSportsClub(name: "ソッカー部（男子）", url: "https://www.uaa.keio.ac.jp/club/soccer_men/index.html", website: nil, sport: "サッカー", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_soccer_official/", instagramHandle: "@keio_soccer_official"),
    KeioSportsClub(name: "ソッカー部（女子）", url: "https://www.uaa.keio.ac.jp/club/soccer_women/index.html", website: nil, sport: "サッカー", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_womens_soccer/", instagramHandle: "@keio_womens_soccer"),
    KeioSportsClub(name: "スケート部（スピード部門）", url: "https://www.uaa.keio.ac.jp/club/speed_skating/index.html", website: nil, sport: "スピードスケート", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_skate_speed/", instagramHandle: "@keio_skate_speed"),
    KeioSportsClub(name: "スケート部（フィギュア部門）", url: "https://www.uaa.keio.ac.jp/club/figure_skating/index.html", website: nil, sport: "フィギュアスケート", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keiofigureskating/", instagramHandle: "@keiofigureskating"),
    KeioSportsClub(name: "スケート部（ホッケー部門）", url: "https://www.uaa.keio.ac.jp/club/ice_hockey/index.html", website: nil, sport: "アイスホッケー", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio.icehockey/", instagramHandle: "@keio.icehockey"),
    KeioSportsClub(name: "バスケットボール部（男子）", url: "https://www.uaa.keio.ac.jp/club/basketball_men/index.html", website: nil, sport: "バスケットボール", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio.basketball/", instagramHandle: "@keio.basketball"),
    KeioSportsClub(name: "バスケットボール部（女子）", url: "https://www.uaa.keio.ac.jp/club/basketball_women/index.html", website: nil, sport: "バスケットボール", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_womens_unicorns/", instagramHandle: "@keio_womens_unicorns"),
    KeioSportsClub(name: "スキー部", url: "https://www.uaa.keio.ac.jp/club/ski/index.html", website: nil, sport: "スキー", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keioskiteam_official/", instagramHandle: "@keioskiteam_official"),
    KeioSportsClub(name: "空手部", url: "https://www.uaa.keio.ac.jp/club/karate/index.html", website: nil, sport: "空手", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_karate/", instagramHandle: "@keio_karate"),
    KeioSportsClub(name: "卓球部", url: "https://www.uaa.keio.ac.jp/club/table_tennis/index.html", website: nil, sport: "卓球", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_tabletennis_official/", instagramHandle: "@keio_tabletennis_official"),
    KeioSportsClub(name: "ヨット部", url: "https://www.uaa.keio.ac.jp/club/yacht/index.html", website: nil, sport: "ヨット", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_sailingteam/", instagramHandle: "@keio_sailingteam"),
    KeioSportsClub(name: "射撃部", url: "https://www.uaa.keio.ac.jp/club/shooting_sports/index.html", website: nil, sport: "射撃", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: nil, instagramHandle: nil),
    KeioSportsClub(name: "バレーボール部（男子）", url: "https://www.uaa.keio.ac.jp/club/volleyball_men/index.html", website: nil, sport: "バレーボール", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_official_volleyball/", instagramHandle: "@keio_official_volleyball"),
    KeioSportsClub(name: "バレーボール部（女子）", url: "https://www.uaa.keio.ac.jp/club/volleyball_women/index.html", website: nil, sport: "バレーボール", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_women_volley/", instagramHandle: "@keio_women_volley"),
    KeioSportsClub(name: "レスリング部", url: "https://www.uaa.keio.ac.jp/club/wrestling/index.html", website: nil, sport: "レスリング", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_wrestling/", instagramHandle: "@keio_wrestling"),
    KeioSportsClub(name: "ボクシング部", url: "https://www.uaa.keio.ac.jp/club/boxing/index.html", website: nil, sport: "ボクシング", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_boxing/", instagramHandle: "@keio_boxing"),
    KeioSportsClub(name: "アメリカンフットボール部", url: "https://www.uaa.keio.ac.jp/club/football/index.html", website: nil, sport: "アメリカンフットボール", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_unicorns/", instagramHandle: "@keio_unicorns"),
    KeioSportsClub(name: "ハンドボール部（男子）", url: "https://www.uaa.keio.ac.jp/club/handball_men/index.html", website: nil, sport: "ハンドボール", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_handball/", instagramHandle: "@keio_handball"),
    KeioSportsClub(name: "ハンドボール部（女子）", url: "https://www.uaa.keio.ac.jp/club/handball_women/index.html", website: nil, sport: "ハンドボール", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keiogirls_handball/", instagramHandle: "@keiogirls_handball"),
    KeioSportsClub(name: "フェンシング部", url: "https://www.uaa.keio.ac.jp/club/fencing/index.html", website: nil, sport: "フェンシング", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keiofencingram/", instagramHandle: "@keiofencingram"),
    KeioSportsClub(name: "ソフトテニス部（男子）", url: "https://www.uaa.keio.ac.jp/club/soft_tennis_men/index.html", website: nil, sport: "ソフトテニス", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio.stc1/", instagramHandle: "@keio.stc1"),
    KeioSportsClub(name: "ソフトテニス部（女子）", url: "https://www.uaa.keio.ac.jp/club/soft_tennis_women/index.html", website: nil, sport: "ソフトテニス", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio.stc1/", instagramHandle: "@keio.stc1"),
    KeioSportsClub(name: "バドミントン部", url: "https://www.uaa.keio.ac.jp/club/badminton/index.html", website: nil, sport: "バドミントン", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_badminton/", instagramHandle: "@keio_badminton"),
    KeioSportsClub(name: "自動車部", url: "https://www.uaa.keio.ac.jp/club/automobile/index.html", website: nil, sport: "自動車", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_automobile_official/", instagramHandle: "@keio_automobile_official"),
    KeioSportsClub(name: "準硬式野球部", url: "https://www.uaa.keio.ac.jp/club/jyunko_baseball/index.html", website: nil, sport: "準硬式野球", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keiojunkobaseball/", instagramHandle: "@keiojunkobaseball"),
    KeioSportsClub(name: "重量挙部", url: "https://www.uaa.keio.ac.jp/club/weightlifting/index.html", website: nil, sport: "重量挙", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_weightlifting/", instagramHandle: "@keio_weightlifting"),
    KeioSportsClub(name: "航空部", url: "https://www.uaa.keio.ac.jp/club/flight/index.html", website: nil, sport: "航空・グライダー", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_soaring/", instagramHandle: "@keio_soaring"),
    KeioSportsClub(name: "ゴルフ部（男子）", url: "https://www.uaa.keio.ac.jp/club/golf_men/index.html", website: nil, sport: "ゴルフ", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_golf_1922/", instagramHandle: "@keio_golf_1922"),
    KeioSportsClub(name: "ゴルフ部（女子）", url: "https://www.uaa.keio.ac.jp/club/golf_women/index.html", website: nil, sport: "ゴルフ", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keiogolf_72/", instagramHandle: "@keiogolf_72"),
    KeioSportsClub(name: "合氣道部", url: "https://www.uaa.keio.ac.jp/club/aikido/index.html", website: nil, sport: "合気道", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_aikido/", instagramHandle: "@keio_aikido"),
    KeioSportsClub(name: "洋弓部", url: "https://www.uaa.keio.ac.jp/club/archery/index.html", website: nil, sport: "洋弓（アーチェリー）", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_archery/", instagramHandle: "@keio_archery"),
    KeioSportsClub(name: "少林寺拳法部", url: "https://www.uaa.keio.ac.jp/club/shorinji_kempo/index.html", website: nil, sport: "少林寺拳法", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_shorinji/", instagramHandle: "@keio_shorinji"),
    KeioSportsClub(name: "拳法部", url: "https://www.uaa.keio.ac.jp/club/nippon_kempo/index.html", website: nil, sport: "日本拳法", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: nil, instagramHandle: nil),
    KeioSportsClub(name: "ラクロス部（男子）", url: "https://www.uaa.keio.ac.jp/club/lacrosse_men/index.html", website: nil, sport: "ラクロス", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keiomlax/", instagramHandle: "@keiomlax"),
    KeioSportsClub(name: "ラクロス部（女子）", url: "https://www.uaa.keio.ac.jp/club/lacrosse_women/index.html", website: nil, sport: "ラクロス", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keiowlax/", instagramHandle: "@keiowlax"),
    KeioSportsClub(name: "自転車競技部", url: "https://www.uaa.keio.ac.jp/club/bicycle_racing/index.html", website: nil, sport: "自転車競技", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_bicycle_racing/", instagramHandle: "@keio_bicycle_racing"),
    KeioSportsClub(name: "軟式野球部", url: "https://www.uaa.keio.ac.jp/club/rubber_baseball/index.html", website: nil, sport: "軟式野球", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keionanshiki/", instagramHandle: "@keionanshiki"),
    KeioSportsClub(name: "水上スキー部", url: "https://www.uaa.keio.ac.jp/club/water_ski/index.html", website: nil, sport: "水上スキー", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_water_ski_team/", instagramHandle: "@keio_water_ski_team"),
    KeioSportsClub(name: "應援指導部", url: "https://www.uaa.keio.ac.jp/club/ouen/index.html", website: nil, sport: "応援・チア", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_ouen/", instagramHandle: "@keio_ouen"),
    KeioSportsClub(name: "体育会本部", url: "https://www.uaa.keio.ac.jp/", website: nil, sport: "本部", founded: nil, joined: nil, members: nil, location: nil, frequency: nil, instagram: "https://www.instagram.com/keio_ahq/", instagramHandle: "@keio_ahq")
]
