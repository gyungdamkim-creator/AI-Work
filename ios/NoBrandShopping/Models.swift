import Foundation

enum Category: String, CaseIterable, Codable, Identifiable {
    case produce = "과일·채소"
    case meat = "정육·계란"
    case dairy = "유제품"
    case meal = "간편식·면"
    case snack = "과자·음료"
    case living = "생활용품"

    var id: String { rawValue }
}

struct Product: Identifiable, Codable, Hashable {
    var id: String
    var category: Category
    var name: String
    var unit: String
    var basePrice: Int
    var isCustom: Bool = false
}

struct ListItem: Identifiable, Codable, Hashable {
    var productID: String
    var qty: Int = 1
    var done: Bool = false

    var id: String { productID }
}

/// 기기에 저장되는 전체 상태. 백업/불러오기도 이 구조 그대로 JSON으로 주고받는다.
struct AppData: Codable, Equatable {
    var overrides: [String: Int] = [:]      // 상품 id → 직접 고친 가격
    var customProducts: [Product] = []
    var list: [ListItem] = []
    var budget: Int = 60000
    var priceDate: Date = .now

    static let sample = AppData(
        overrides: ["m1": 7480, "d1": 4780],
        customProducts: [],
        list: [
            ListItem(productID: "m1", qty: 1, done: true),
            ListItem(productID: "d1", qty: 2),
            ListItem(productID: "v1", qty: 1),
            ListItem(productID: "r1", qty: 1),
            ListItem(productID: "h2", qty: 1),
            ListItem(productID: "s2", qty: 3, done: true),
        ],
        budget: 60000,
        priceDate: .now
    )
}

/// 노브랜드 매장 가격대를 참고한 예시 기준가. 매장 가격표를 보고 앱에서 수정해서 쓴다.
enum Catalog {
    static let base: [Product] = [
        p("v1", .produce, "바나나", "1송이 약 1.2kg", 3480),
        p("v2", .produce, "양파", "1.5kg", 3980),
        p("v3", .produce, "감자", "1kg", 3480),
        p("v4", .produce, "당근", "1kg", 2980),
        p("v5", .produce, "대파", "1단", 2480),
        p("v6", .produce, "냉동 블루베리", "1kg", 9980),
        p("v7", .produce, "방울토마토", "750g", 5980),
        p("m1", .meat, "신선란", "30구", 6980),
        p("m2", .meat, "대패 삼겹살", "1kg", 12980),
        p("m3", .meat, "닭가슴살", "1kg", 8980),
        p("m4", .meat, "훈제 오리", "400g", 6980),
        p("d1", .dairy, "우유", "2.3L", 4980),
        p("d2", .dairy, "체다 슬라이스 치즈", "20매 400g", 4280),
        p("d3", .dairy, "플레인 요거트", "1kg", 3480),
        p("d4", .dairy, "무염 버터", "450g", 8980),
        p("r1", .meal, "고기 물만두", "1.2kg", 6980),
        p("r2", .meal, "즉석밥", "210g×12", 9980),
        p("r3", .meal, "라면", "120g×5", 2980),
        p("r4", .meal, "치즈 핫도그", "800g", 6980),
        p("r5", .meal, "떡볶이 떡", "1kg", 2980),
        p("s1", .snack, "감자칩", "110g", 980),
        p("s2", .snack, "콜라", "1.25L", 1380),
        p("s3", .snack, "탄산수 레몬", "500ml×20", 7980),
        p("s4", .snack, "버터쿠키", "400g", 3980),
        p("s5", .snack, "아메리카노 커피믹스", "100T", 11980),
        p("h1", .living, "물티슈", "100매×10", 7980),
        p("h2", .living, "키친타월", "150매×6롤", 3980),
        p("h3", .living, "3겹 화장지", "30m×30롤", 12980),
        p("h4", .living, "주방세제", "1.2L", 2980),
        p("h5", .living, "지퍼백 대", "50매", 2480),
    ]

    private static func p(_ id: String, _ c: Category, _ name: String, _ unit: String, _ price: Int) -> Product {
        Product(id: id, category: c, name: name, unit: unit, basePrice: price)
    }
}

enum Fmt {
    static let number: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.locale = Locale(identifier: "ko_KR")
        return f
    }()
}

extension Int {
    /// 12,980 처럼 쉼표가 들어간 금액 문자열
    var won: String { Fmt.number.string(from: NSNumber(value: self)) ?? String(self) }
    /// +500 / -280 처럼 부호가 붙은 차액
    var signedWon: String { self > 0 ? "+" + won : won }
}
