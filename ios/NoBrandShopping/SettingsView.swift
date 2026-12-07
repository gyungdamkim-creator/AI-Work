import SwiftUI
import UIKit

struct SettingsView: View {
    @Environment(Store.self) private var store
    @State private var importMessage: String?
    @State private var confirmResetPrices = false
    @State private var confirmSample = false
    @FocusState private var budgetFocused: Bool

    var body: some View {
        @Bindable var store = store

        NavigationStack {
            Form {
                Section {
                    DatePicker("가격 확인일", selection: $store.data.priceDate, displayedComponents: .date)
                    HStack {
                        Text("예산")
                        Spacer()
                        TextField("0", value: $store.data.budget, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .focused($budgetFocused)
                            .frame(maxWidth: 140)
                        Text("원").foregroundStyle(.secondary)
                    }
                } header: {
                    Text("장보기")
                } footer: {
                    Text("가격 확인일은 마지막으로 매장 가격표를 본 날이에요. 목록 보내기에 같이 적혀요.")
                }

                Section("가격") {
                    LabeledContent("직접 고친 가격", value: "\(store.editedCount)개")
                    LabeledContent("직접 추가한 상품", value: "\(store.data.customProducts.count)개")
                    Button("모든 가격을 기준가로 되돌리기", role: .destructive) { confirmResetPrices = true }
                        .disabled(store.editedCount == 0)
                }

                Section {
                    ShareLink(item: store.exportJSON(), subject: Text("노브랜드 장보기 백업")) {
                        Label("백업 내보내기", systemImage: "square.and.arrow.up")
                    }
                    Button {
                        let text = UIPasteboard.general.string ?? ""
                        importMessage = store.importJSON(text)
                            ? "불러왔어요."
                            : "클립보드에 백업 내용이 없어요. 백업한 글자 전체를 복사한 뒤 다시 누르세요."
                    } label: {
                        Label("클립보드에서 불러오기", systemImage: "doc.on.clipboard")
                    }
                } header: {
                    Text("백업")
                } footer: {
                    Text(importMessage ?? "고친 가격, 추가한 상품, 목록을 글자로 내보내요. 메모나 메신저에 저장해 두었다가 복사해서 불러오면 돼요.")
                }

                Section {
                    Button("예시 데이터로 초기화", role: .destructive) { confirmSample = true }
                } footer: {
                    Text("앱의 기준가는 노브랜드 매장 가격대를 참고한 예시 값이에요. 실제 가격은 매장마다, 시기마다 다를 수 있어요.")
                }
            }
            .navigationTitle("설정")
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("완료") { budgetFocused = false }
                }
            }
            .confirmationDialog("모든 가격을 기준가로 되돌릴까요?", isPresented: $confirmResetPrices, titleVisibility: .visible) {
                Button("되돌리기", role: .destructive) { store.resetAllPrices() }
            }
            .confirmationDialog("고친 가격과 목록이 모두 예시로 바뀝니다.", isPresented: $confirmSample, titleVisibility: .visible) {
                Button("초기화", role: .destructive) { store.resetToSample() }
            }
        }
    }
}
