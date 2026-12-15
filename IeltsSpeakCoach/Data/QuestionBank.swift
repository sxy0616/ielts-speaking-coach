import Foundation

enum QuestionBank {
    static let all: [Question] = loadAll()

    static func questions(part: Int) -> [Question] {
        all.filter { $0.part == part }
    }

    /// 按日期轮换，保证每天推荐的题目不同。
    static var suggestedToday: Question? {
        guard !all.isEmpty else { return nil }
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: .now) ?? 1
        return all[dayOfYear % all.count]
    }

    private static func loadAll() -> [Question] {
        guard
            let url = Bundle.main.url(forResource: "Questions", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let questions = try? JSONDecoder().decode([Question].self, from: data)
        else {
            return []
        }
        return questions
    }
}
