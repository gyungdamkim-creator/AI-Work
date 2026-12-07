import SwiftUI

struct CatalogView: View {
    @Environment(Store.self) private var store
    @State private var query = ""
    @State private var category: Category?
    @State private var editing: Product?
    @State private var showAdd = false

    private let columns = [GridItem(.adaptive(minimum: 158), spacing: 12)]

    private var filtered: [Product] {
        store.allProducts.filter { p in
            (category == nil || p.category == category)
                && (query.isEmpty
                    || p.name.localizedCaseInsensitiveContains(query)
                    || p.unit.localizedCaseInsensitiveContains(query))
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                CategoryChips(selection: $category)
                    .padding(.bottom, 4)

                if filtered.isEmpty {
                    ContentUnavailableView {
                        Label("상품이 없어요", systemImage: "magnifyingglass")
                    } description: {
                        Text("오른쪽 위 + 버튼으로 직접 추가할 수 있어요.")
                    }
                    .padding(.top, 40)
                } else {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(filtered) { p in
                            PriceTagCard(product: p) { editing = p }
                        }
                    }
                    .padding(.horizontal)
                }

                Text("기본 가격은 노브랜드 매장 기준의 예시 값이에요. 노란 가격 칸을 눌러 매장 가격으로 고치세요. 길게 누르면 기준가로 되돌리기가 있어요.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("노브랜드 장보기")
            .searchable(text: $query, prompt: "상품 검색 (예: 계란, 우유)")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showAdd = true } label: { Label("상품 추가", systemImage: "plus") }
                }
            }
            .sheet(item: $editing) { p in
                PriceEditSheet(product: p)
                    .presentationDetents([.medium])
            }
            .sheet(isPresented: $showAdd) {
                AddProductSheet(defaultCategory: category ?? .produce)
            }
        }
    }
}

struct CategoryChips: View {
    @Binding var selection: Category?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip("전체", selected: selection == nil) { selection = nil }
                ForEach(Category.allCases) { c in
                    chip(c.rawValue, selected: selection == c) { selection = c }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 6)
        }
    }

    private func chip(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 14)
                .frame(minHeight: 36)
                .foregroundStyle(selected ? Color(.systemBackground) : Color.primary)
                .background(selected ? Color.primary : Color(.secondarySystemGroupedBackground), in: Capsule())
                .overlay(Capsule().strokeBorder(Color(.separator), lineWidth: selected ? 0 : 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct PriceTagCard: View {
    @Environment(Store.self) private var store
    let product: Product
    var onEdit: () -> Void

    var body: some View {
        let price = store.price(of: product)
        let edited = store.isEdited(product)
        let inList = store.qtyInList(product.id)

        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text(product.name)
                    .font(.subheadline.bold())
                    .lineLimit(2)
                Text(product.unit)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 58, alignment: .topLeading)
            .padding(10)

            Button(action: onEdit) {
                VStack(alignment: .leading, spacing: 1) {
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text(price.won)
                            .font(.price(26))
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Text("원").font(.subheadline.bold())
                        Spacer(minLength: 0)
                        Image(systemName: "pencil")
                            .font(.caption.bold())
                            .opacity(0.55)
                    }
                    .foregroundStyle(edited ? Color.edited : Color.tagInk)

                    Group {
                        if edited {
                            Text("기준가 \(Text(product.basePrice.won).strikethrough()) · \((price - product.basePrice).signedWon)")
                        } else {
                            Text(product.isCustom ? "직접 추가" : "노브랜드 기준가")
                        }
                    }
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(Color.tagInk)
                    .lineLimit(1)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.tag)
                .overlay(alignment: .top) { Rectangle().fill(Color.tagInk).frame(height: 2) }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(product.name) 가격 \(price.won)원")
            .accessibilityHint("눌러서 가격 수정")

            Button {
                withAnimation(.snappy) { store.add(product) }
            } label: {
                Text(inList > 0 ? "담음 \(inList) · 하나 더" : "+ 담기")
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .sensoryFeedback(.increase, trigger: inList)
        }
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(inList > 0 ? Color.primary : Color(.separator), lineWidth: inList > 0 ? 2 : 1)
        )
        .contextMenu {
            Button("가격 수정", systemImage: "pencil", action: onEdit)
            if edited {
                Button("기준가로 되돌리기", systemImage: "arrow.uturn.backward") { store.resetPrice(product) }
            }
            if product.isCustom {
                Button("상품 삭제", systemImage: "trash", role: .destructive) { store.deleteCustom(product) }
            }
        }
    }
}
