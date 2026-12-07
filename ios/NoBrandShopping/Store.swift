import Foundation
import Observation

@Observable
final class Store {
    var data: AppData {
        didSet { save() }
    }

    /// 화면 아래에 잠깐 뜨는 안내. snapshot이 있으면 "되돌리기"가 가능하다.
    struct Toast: Equatable {
        let id = UUID()
        let message: String
        let snapshot: AppData?
    }
    var toast: Toast?

    private static let key = "nb-shop-v1"
    private static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        return e
    }()
    private static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    init() {
        if let raw = UserDefaults.standard.data(forKey: Self.key),
           let saved = try? Self.decoder.decode(AppData.self, from: raw) {
            data = saved
        } else {
            data = .sample
        }
    }

    private func save() {
        if let raw = try? Self.encoder.encode(data) {
            UserDefaults.standard.set(raw, forKey: Self.key)
        }
    }

    // MARK: 안내 / 되돌리기

    func notify(_ message: String, undo before: AppData? = nil) {
        toast = Toast(message: message, snapshot: before)
    }

    func undo() {
        if let s = toast?.snapshot { data = s }
        toast = nil
    }

    // MARK: 상품과 가격

    var allProducts: [Product] { Catalog.base + data.customProducts }

    func product(_ id: String) -> Product? { allProducts.first { $0.id == id } }

    func price(of p: Product) -> Int { data.overrides[p.id] ?? p.basePrice }

    func isEdited(_ p: Product) -> Bool {
        guard let o = data.overrides[p.id] else { return false }
        return o != p.basePrice
    }

    var editedCount: Int { allProducts.filter(isEdited).count }

    func setPrice(_ value: Int, for p: Product) {
        let before = data
        let old = price(of: p)
        if value == p.basePrice { data.overrides[p.id] = nil } else { data.overrides[p.id] = value }
        if value != old { notify("\(p.name) \(value.won)원으로 수정", undo: before) }
    }

    func resetPrice(_ p: Product) {
        let before = data
        data.overrides[p.id] = nil
        notify("\(p.name) 기준가로 되돌림", undo: before)
    }

    func resetAllPrices() {
        let before = data
        data.overrides = [:]
        notify("모든 가격을 기준가로 되돌렸어요", undo: before)
    }

    func addCustom(name: String, unit: String, price: Int, category: Category) {
        let p = Product(id: "c" + UUID().uuidString.prefix(8), category: category,
                        name: name, unit: unit, basePrice: price, isCustom: true)
        data.customProducts.append(p)
        notify("\(name) 추가")
    }

    func deleteCustom(_ p: Product) {
        let before = data
        data.customProducts.removeAll { $0.id == p.id }
        data.list.removeAll { $0.productID == p.id }
        data.overrides[p.id] = nil
        notify("\(p.name) 삭제", undo: before)
    }

    // MARK: 장보기 목록

    struct Line: Identifiable {
        let item: ListItem
        let product: Product
        let unitPrice: Int
        var id: String { item.productID }
        var subtotal: Int { unitPrice * item.qty }
    }

    var lines: [Line] {
        data.list.compactMap { item in
            product(item.productID).map { Line(item: item, product: $0, unitPrice: price(of: $0)) }
        }
    }

    var total: Int { lines.reduce(0) { $0 + $1.subtotal } }
    var doneTotal: Int { lines.filter(\.item.done).reduce(0) { $0 + $1.subtotal } }
    var baseTotal: Int { lines.reduce(0) { $0 + $1.product.basePrice * $1.item.qty } }
    var itemCount: Int { lines.reduce(0) { $0 + $1.item.qty } }
    var remainingKinds: Int { lines.filter { !$0.item.done }.count }

    func qtyInList(_ id: String) -> Int { data.list.first { $0.productID == id }?.qty ?? 0 }

    func add(_ p: Product) {
        if let i = data.list.firstIndex(where: { $0.productID == p.id }) {
            data.list[i].qty += 1
            data.list[i].done = false
        } else {
            data.list.append(ListItem(productID: p.id))
        }
    }

    func toggle(_ id: String) {
        if let i = data.list.firstIndex(where: { $0.productID == id }) { data.list[i].done.toggle() }
    }

    func setQty(_ id: String, _ qty: Int) {
        if let i = data.list.firstIndex(where: { $0.productID == id }) { data.list[i].qty = max(1, qty) }
    }

    func remove(_ ids: [String]) {
        let before = data
        data.list.removeAll { ids.contains($0.productID) }
        notify(ids.count == 1 ? "\(product(ids[0])?.name ?? "상품") 뺌" : "\(ids.count)개 뺌", undo: before)
    }

    func clearDone() {
        guard data.list.contains(where: \.done) else { notify("체크한 상품이 없어요"); return }
        let before = data
        data.list.removeAll(where: \.done)
        notify("산 것을 지웠어요", undo: before)
    }

    func shareText() -> String {
        let date = data.priceDate.formatted(.dateTime.year().month().day().locale(Locale(identifier: "ko_KR")))
        var rows = lines.map { l in
            "\(l.item.done ? "☑" : "☐") \(l.product.name) \(l.product.unit) × \(l.item.qty) = \(l.subtotal.won)원"
        }
        rows.insert("[노브랜드 장보기 \(date)]", at: 0)
        rows.append("합계 \(total.won)원")
        return rows.joined(separator: "\n")
    }

    // MARK: 백업

    func exportJSON() -> String {
        guard let raw = try? Self.encoder.encode(data) else { return "" }
        return String(decoding: raw, as: UTF8.self)
    }

    func importJSON(_ text: String) -> Bool {
        guard let raw = text.data(using: .utf8),
              var d = try? Self.decoder.decode(AppData.self, from: raw) else { return false }
        d.list = d.list.map { var l = $0; l.qty = max(1, l.qty); return l }
        let before = data
        data = d
        notify("백업을 불러왔어요", undo: before)
        return true
    }

    func resetToSample() {
        let before = data
        data = .sample
        notify("예시 데이터로 초기화했어요", undo: before)
    }
}
