import SwiftUI
import Foundation
import Combine

class StationViewModel: ObservableObject {
    // allStations / latestQuery はメインスレッドからだけ読み書きする
    private var allStations: [Station] = []
    private var latestQuery: String = ""
    @Published var filteredStations: [Station] = []
    @Published var searchText: String = ""

    private var cancellables = Set<AnyCancellable>()

    init() {
        DispatchQueue.global(qos: .userInitiated).async {
            let loadedStations: [Station] = loadJson("custom_station.json")
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.allStations = loadedStations
                // 読み込み完了前に入力された検索語でも結果が出るよう、改めて絞り込む
                self.performFilter(with: self.searchText)
            }
        }
        $searchText
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] text in
                self?.performFilter(with: text)
            }
            .store(in: &cancellables)
    }

    private func performFilter(with text: String) {
        latestQuery = text
        if text.isEmpty {
            filteredStations = []
            return
        }

        // バックグラウンドでは allStations を直接読まず、コピーを渡す（データ競合の防止）
        let stations = allStations
        DispatchQueue.global(qos: .userInteractive).async {
            let query = text.lowercased()
            let kanaQuery = query.applyingTransform(.hiraganaToKatakana, reverse: true) ?? query
            let result = stations.filter { station in
                station.name.localizedCaseInsensitiveContains(query) ||
                station.nameKana.localizedCaseInsensitiveContains(kanaQuery)
            }

            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                // 古い検索の結果が後から届いて、新しい検索の結果を上書きしないようにする
                guard self.latestQuery == text else { return }
                self.filteredStations = Array(result.prefix(50))
            }
        }
    }
}
