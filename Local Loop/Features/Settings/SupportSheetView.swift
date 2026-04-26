import StoreKit
import SwiftUI

struct SupportSheetView: View {
    @Bindable var supportStore: SupportStore
    @Environment(\.dismiss) private var dismiss

    @State private var purchaseStatusMessage: String?
    @State private var selectedTipProductID: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if supportStore.isLoadingProducts,
                        supportStore.tipProducts.isEmpty,
                        supportStore.subscriptionProducts.isEmpty
                    {
                        ProgressView("Loading support options…")
                            .localLoopTextStyle(.body, color: LLColor.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.top, 64)
                    } else {
                        tipSection
                        monthlySupportSection
                    }
                }
                .padding(.horizontal, 16)
            }
            .background(LLColor.surfaceBase.ignoresSafeArea())
            .safeAreaInset(edge: .top, spacing: 0) {
                ScreenHeader(title: "Support Local Loop") {
                    Button(action: {
                        dismiss()
                    }, label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(LLColor.textTertiary)
                    })
                    .buttonStyle(.plain)
                    .accessibilityLabel("Close support options")
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if let purchaseStatusMessage {
                    Text(purchaseStatusMessage)
                        .localLoopTextStyle(.footnote, color: LLColor.textTertiary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(LLColor.surfaceBase)
                        .overlay(
                            Rectangle()
                                .fill(LLColor.borderSubtle)
                                .frame(height: 1),
                            alignment: .top
                        )
                }
            }
            .task {
                await supportStore.loadProducts()
                await supportStore.refreshSubscriptionStatus()
                selectDefaultTipIfNeeded()
            }
            .onChange(of: supportStore.tipProducts.map(\.id)) {
                selectDefaultTipIfNeeded()
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var tipSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "One-Time Donations")

            Text("Choose a one-time tip to support local journalism in Omaha.")
                .localLoopTextStyle(.body, color: LLColor.textSecondary)
                .padding(.bottom, 8)

            if supportStore.tipProducts.isEmpty {
                Text("Tip options are unavailable right now.")
                    .localLoopTextStyle(.footnote, color: LLColor.textTertiary)
                    .padding(.vertical, 14)
            } else {
                Picker("Tip Amount", selection: selectedTipBinding) {
                    ForEach(supportStore.tipProducts, id: \.id) { product in
                        Text(product.displayPrice)
                            .tag(Optional(product.id))
                    }
                }
                .pickerStyle(.segmented)
                .padding(.vertical, 8)

                Button {
                    guard let selectedTipProduct else { return }
                    purchaseStatusMessage = nil
                    Task {
                        await purchase(selectedTipProduct)
                    }
                } label: {
                    if let selectedTipProduct, supportStore.purchaseInFlightProductID == selectedTipProduct.id {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("Send Donation")
                            .localLoopTextStyle(.headline, color: .white)
                            .frame(maxWidth: .infinity)
                    }
                }
                .frame(minHeight: 50)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(LLColor.accentPrimary)
                )
                .buttonStyle(.plain)
                .disabled(selectedTipProduct == nil || supportStore.purchaseInFlightProductID != nil)
                .padding(.bottom, 14)
            }

            Rectangle()
                .fill(LLColor.borderSubtle)
                .frame(height: 1)
        }
    }

    private var monthlySupportSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Monthly Support")

            Text("Become a monthly supporter and keep Local Loop ad-free.")
                .localLoopTextStyle(.body, color: LLColor.textSecondary)
                .padding(.bottom, 8)

            if supportStore.subscriptionProducts.isEmpty {
                Text("Monthly support is unavailable right now.")
                    .localLoopTextStyle(.footnote, color: LLColor.textTertiary)
                    .padding(.vertical, 4)
            } else {
                ForEach(supportStore.subscriptionProducts, id: \.id) { product in
                    subscriptionRow(for: product)

                    Rectangle()
                        .fill(LLColor.borderSubtle)
                        .frame(height: 1)
                }
            }
        }
    }

    @ViewBuilder
    private func subscriptionRow(for product: Product) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(product.displayName)
                    .localLoopTextStyle(.headline, color: LLColor.textPrimary)

                Spacer()

                Text(product.displayPrice)
                    .localLoopTextStyle(.headline, color: LLColor.accentPrimary)
            }

            Text(product.description)
                .localLoopTextStyle(.footnote, color: LLColor.textTertiary)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                purchaseStatusMessage = nil
                Task {
                    await purchase(product)
                }
            } label: {
                if supportStore.purchaseInFlightProductID == product.id {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                } else {
                    Text("Subscribe")
                        .localLoopTextStyle(.headline, color: .white)
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(minHeight: 50)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(LLColor.accentPrimary)
            )
            .buttonStyle(.plain)
            .disabled(supportStore.purchaseInFlightProductID != nil)
        }
        .padding(.vertical, 14)
    }

    private var selectedTipBinding: Binding<String?> {
        Binding(
            get: { selectedTipProductID },
            set: { newValue in
                selectedTipProductID = newValue
            }
        )
    }

    private var selectedTipProduct: Product? {
        guard let selectedTipProductID else {
            return nil
        }

        return supportStore.tipProducts.first(where: { $0.id == selectedTipProductID })
    }

    private func selectDefaultTipIfNeeded() {
        let availableTipIDs = Set(supportStore.tipProducts.map(\.id))

        if let selectedTipProductID, availableTipIDs.contains(selectedTipProductID) {
            return
        }

        if availableTipIDs.contains(SupportStore.tipMediumProductID) {
            self.selectedTipProductID = SupportStore.tipMediumProductID
            return
        }

        selectedTipProductID = supportStore.tipProducts.first?.id
    }

    private func purchase(_ product: Product) async {
        let result = await supportStore.purchase(product)

        switch result {
        case .success:
            purchaseStatusMessage = "Thanks for supporting Local Loop."
        case .pending:
            purchaseStatusMessage = "Purchase is pending approval."
        case .cancelled:
            purchaseStatusMessage = "Purchase cancelled."
        case .failed:
            purchaseStatusMessage = "Purchase failed. Please try again."
        }
    }
}

#Preview {
    SupportSheetView(supportStore: SupportStore())
}
