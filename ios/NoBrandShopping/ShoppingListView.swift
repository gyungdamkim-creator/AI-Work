import SwiftUI

struct ShoppingListView: View {
    @Environment(Store.self) private var store

    var body: some View {
        NavigationStack {
            List {
                Section {
                    SummaryCard()
                }

                if store.lines.isEmpty {
                    ContentUnavailableView {
                        Label("담은 상품이 없어요", systemImage: "cart")
                    } description: {
                        Text("가격표 탭에서 + 담기를 누르세요.")
                    }
                } else {
                    Section {
                        ForEach(store.lines) { line in
                            LineRow(line: line)
                                .swipeActions(edge: .trailing) {
                                    Button("빼기", systemImage: "trash", role: .destructive) {
                                        store.remove([line.id])
                                    }
                                }
                                .swipeActions(edge: .leading) {
                                    Button(line.item.done ? "안 샀음" : "샀음", systemImage: "checkmark") {
                                        store.toggle(line.id)
                                    }
                                    .tint(.green)
                                }
                        }
                    } header: {
                        Text("살 것 \(store.remainingKinds)종 남음")
                    } footer: {
                        Text("왼쪽으로 밀면 빼기, 오른쪽으로 밀면 샀음 표시.")
                    }
                }
            }
            .navigationTitle("장보기 목록")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("산 것 지우기") { withAnimation { store.clearDone() } }
                        .disabled(store.lines.isEmpty)
                }
                ToolbarItem(placement: .primaryAction) {
                    ShareLink(item: store.shareText()) {
                        Label("목록 보내기", systemImage: "square.and.arrow.up")
                    }
                    .disabled(store.lines.isEmpty)
                }
            }
        }
    }
}

struct SummaryCard: View {
    @Environment(Store.self) private var store

    var body: some View {
        let total = store.total
        let budget = store.data.budget
        let over = budget > 0 && total > budget
        let diff = total - store.baseTotal

        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("합계").font(.headline)
                Spacer()
                Text("\(store.lines.count)종 \(store.itemCount)개")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(total.won)
                    .font(.price(46))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text("원").font(.title3.bold())
            }
            .animation(.snappy, value: total)

            if budget > 0 {
                ProgressView(value: Double(min(total, budget)), total: Double(budget))
                    .tint(over ? .red : .primary)
                Text(over
                     ? "예산 \(budget.won)원에서 \((total - budget).won)원 초과"
                     : "예산 \(budget.won)원 중 \((budget - total).won)원 남음")
                    .font(.subheadline.weight(over ? .bold : .regular))
                    .foregroundStyle(over ? Color.red : Color.secondary)
            } else {
                Text("설정 탭에서 예산을 넣으면 남은 금액을 보여 줘요.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            if !store.lines.isEmpty {
                Divider().padding(.vertical, 2)
                Grid(alignment: .leading, verticalSpacing: 4) {
                    row("장바구니에 담음", "\(store.doneTotal.won)원")
                    row("아직 안 담음", "\((total - store.doneTotal).won)원")
                    GridRow {
                        Text("기준가 대비").foregroundStyle(.secondary)
                        Text("\(diff.signedWon)원")
                            .bold()
                            .foregroundStyle(diff > 0 ? Color.red : diff < 0 ? Color.green : Color.primary)
                            .gridColumnAlignment(.trailing)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                }
                .font(.subheadline)
            }
        }
        .padding(.vertical, 4)
    }

    private func row(_ label: String, _ value: String) -> some View {
        GridRow {
            Text(label).foregroundStyle(.secondary)
            Text(value).bold().frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
}

struct LineRow: View {
    @Environment(Store.self) private var store
    let line: Store.Line

    var body: some View {
        let done = line.item.done

        HStack(alignment: .top, spacing: 12) {
            Button {
                withAnimation(.snappy) { store.toggle(line.id) }
            } label: {
                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(done ? Color.green : Color.secondary)
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
            .sensoryFeedback(.success, trigger: done)
            .accessibilityLabel(done ? "샀음 표시 해제" : "샀음 표시")

            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(line.product.name)
                            .strikethrough(done)
                            .foregroundStyle(done ? Color.secondary : Color.primary)
                        Text("\(line.product.unit) · \(line.unitPrice.won)원")
                            .font(.caption)
                            .foregroundStyle(store.isEdited(line.product) ? Color.red : Color.secondary)
                    }
                    Spacer(minLength: 8)
                    Text("\(line.subtotal.won)원")
                        .font(.headline)
                        .monospacedDigit()
                        .lineLimit(1)
                }
                HStack {
                    Text("\(line.item.qty)개")
                        .font(.subheadline.bold())
                        .monospacedDigit()
                    Spacer()
                    Stepper("수량", value: Binding(
                        get: { line.item.qty },
                        set: { store.setQty(line.id, $0) }
                    ), in: 1...99)
                    .labelsHidden()
                }
            }
        }
        .padding(.vertical, 2)
    }
}
