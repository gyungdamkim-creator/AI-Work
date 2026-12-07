import SwiftUI

/// 숫자만 남겨 정수로 바꾼다. "12,980원" → 12980
func parseWon(_ text: String) -> Int? {
    Int(text.filter { $0.isASCII && $0.isNumber })
}

struct PriceEditSheet: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    let product: Product

    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(alignment: .firstTextBaseline) {
                        TextField("가격", text: $text)
                            .keyboardType(.numberPad)
                            .font(.price(34))
                            .monospacedDigit()
                            .focused($focused)
                        Text("원").font(.title3.bold())
                    }
                } header: {
                    Text("\(product.name) · \(product.unit)")
                } footer: {
                    if let v = parseWon(text), v != product.basePrice {
                        Text("노브랜드 기준가 \(product.basePrice.won)원 · 차이 \((v - product.basePrice).signedWon)원")
                    } else {
                        Text("노브랜드 기준가 \(product.basePrice.won)원")
                    }
                }

                if store.isEdited(product) {
                    Section {
                        Button("기준가 \(product.basePrice.won)원으로 되돌리기") {
                            store.resetPrice(product)
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle("가격 수정")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") {
                        if let v = parseWon(text) { store.setPrice(v, for: product) }
                        dismiss()
                    }
                    .disabled(parseWon(text) == nil)
                }
            }
            .onAppear {
                text = String(store.price(of: product))
                focused = true
            }
        }
    }
}

struct AddProductSheet: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var unit = ""
    @State private var priceText = ""
    @State private var category: Category

    init(defaultCategory: Category) {
        _category = State(initialValue: defaultCategory)
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && parseWon(priceText) != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("상품") {
                    TextField("상품명 (예: 그릭요거트)", text: $name)
                    TextField("용량·단위 (예: 450g)", text: $unit)
                    HStack {
                        TextField("가격", text: $priceText).keyboardType(.numberPad)
                        Text("원").foregroundStyle(.secondary)
                    }
                }
                Section {
                    Picker("카테고리", selection: $category) {
                        ForEach(Category.allCases) { Text($0.rawValue).tag($0) }
                    }
                }
            }
            .navigationTitle("상품 추가")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("취소") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("추가") {
                        if let price = parseWon(priceText) {
                            store.addCustom(
                                name: name.trimmingCharacters(in: .whitespaces),
                                unit: unit.trimmingCharacters(in: .whitespaces),
                                price: price,
                                category: category
                            )
                        }
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }
}
