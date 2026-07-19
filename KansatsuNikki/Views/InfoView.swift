import SwiftUI

struct InfoView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    step("1", "🌱",
                         L("植物をえらぶ", "Choose a plant"),
                         L("朝顔やトマトなどからえらぶか、じぶんで名前を入力します。種まきの日もきめておきます。",
                           "Pick from presets like morning glory, or enter your own. Set the planting date."))
                    step("2", "📷",
                         L("毎日きろくする", "Record every day"),
                         L("写真をとって、天気・気温・草たけ・葉や花の数・きづいたことをのこします。天気と気温は位置情報から自動でとりこめます。",
                           "Take a photo and note the weather, temperature, height, leaf/flower counts, and what you noticed. Weather can auto-fill from your location."))
                    step("3", "📄",
                         L("PDFにして提出", "Export & submit"),
                         L("メニューから「観察日記をPDFにする」をえらぶと、A4の日記になります。印刷して夏休みの宿題に出せます。",
                           "Tap 'Export diary PDF' from the menu to get an A4 diary you can print and hand in."))

                    Divider().padding(.vertical, 4)

                    Text(L("だいじなこと", "Good to know"))
                        .font(.headline).foregroundStyle(Theme.leafDark)
                    Text(L("・きろくと写真はこの端末の中だけにほぞんされます。どこにも送りません。\n・天気の自動取得だけ位置情報をつかいます（ことわってもOK、手で選べます）。\n・観察は自分の目で見て書きましょう。このアプリは記録をきれいにまとめる道具です。",
                           "・Your records and photos stay on this device only. Nothing is uploaded.\n・Location is used only to auto-fill the weather (optional — you can pick it by hand).\n・Please observe with your own eyes. This app just helps you organize your records neatly."))
                        .font(.subheadline).foregroundStyle(Theme.ink)

                    Text(L("かんさつ日記  v1.0", "Observation Diary  v1.0"))
                        .font(.caption).foregroundStyle(Theme.subtle)
                        .frame(maxWidth: .infinity, alignment: .center).padding(.top, 8)
                }
                .padding(20)
            }
            .background(Theme.bg)
            .navigationTitle(L("使い方", "How to use"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("とじる", "Close")) { dismiss() }
                }
            }
        }
    }

    private func step(_ n: String, _ emoji: String, _ title: String, _ body: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle().fill(Theme.leaf.opacity(0.18)).frame(width: 46, height: 46)
                Text(emoji).font(.title2)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline).foregroundStyle(Theme.ink)
                Text(body).font(.subheadline).foregroundStyle(Theme.subtle)
            }
        }
    }
}
