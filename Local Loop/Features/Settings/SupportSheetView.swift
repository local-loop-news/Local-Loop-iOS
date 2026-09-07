import StoreKit
import SwiftUI

struct SupportSheetView: View {
    @Bindable var supportStore: SupportStore
    @Environment(\.dismiss) private var dismiss

    @State private var purchaseStatusMessage: String?
    @State private var selectedDonationProductID: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if supportStore.isLoadingProducts,
                        supportStore.donationProducts.isEmpty,
                        supportStore.subscriptionProducts.isEmpty
                    {
                        ProgressView("Loading support options…")
                            .localLoopTextStyle(.body, color: LLColor.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.top, 64)
                    } else {
                        missionSection
                        donationSection
                        monthlySupportSection
                        restorePurchasesSection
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
                .padding(.top, 16)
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
                selectDefaultDonationIfNeeded()
            }
            .onChange(of: supportStore.donationProducts.map(\.id)) {
                selectDefaultDonationIfNeeded()
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var missionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Built to serve Omaha readers.")
                .localLoopTextStyle(.articleHeadline, color: LLColor.textPrimary)

            Text("We built Local Loop to make local journalism easier to follow: one place for trusted sources, presented without algorithms.")
                .localLoopTextStyle(.body, color: LLColor.textSecondary)

            Text("Donations directly support development, maintenance, and a calm reading experience free from ad-driven design.")
                .localLoopTextStyle(.body, color: LLColor.textSecondary)
                .padding(.bottom, 8)
        }
        .padding(.top, 16)
    }

    private var donationSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "One-Time Donations")

//            Text("Support Local Loop with a one-time donation.")
//                .localLoopTextStyle(.body, color: LLColor.textSecondary)
//                .padding(.bottom, 8)

            if supportStore.donationProducts.isEmpty {
                Text("Donation options are unavailable right now.")
                    .localLoopTextStyle(.footnote, color: LLColor.textTertiary)
                    .padding(.vertical, 14)
            } else {
                Picker("Donation Amount", selection: selectedDonationBinding) {
                    ForEach(supportStore.donationProducts, id: \.id) { product in
                        Text(product.displayPrice)
                            .tag(Optional(product.id))
                    }
                }
                .pickerStyle(.segmented)
                .padding(.vertical, 8)

                Button {
                    guard let selectedDonationProduct else { return }
                    purchaseStatusMessage = nil
                    Task {
                        await purchase(selectedDonationProduct)
                    }
                } label: {
                    if let selectedDonationProduct, supportStore.purchaseInFlightProductID == selectedDonationProduct.id {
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
                .disabled(selectedDonationProduct == nil || isSupportActionInFlight)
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

            Text("Become a monthly supporter to help keep Local Loop sustainable long-term.")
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
            .disabled(isSupportActionInFlight)
        }
        .padding(.vertical, 14)
    }

    private var restorePurchasesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Already supporting Local Loop?")
                .localLoopTextStyle(.footnote, color: LLColor.textTertiary)

            Button {
                purchaseStatusMessage = nil
                Task {
                    await restorePurchases()
                }
            } label: {
                if supportStore.isRestoringPurchases {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                } else {
                    Text("Restore Purchases")
                        .localLoopTextStyle(.headline, color: LLColor.accentPrimary)
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(minHeight: 50)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(LLColor.accentPrimary, lineWidth: 1)
            )
            .buttonStyle(.plain)
            .disabled(isSupportActionInFlight)
            .accessibilityLabel("Restore purchases")
            .accessibilityHint("Checks this App Store account for an active Local Loop subscription")
        }
        .padding(.top, 20)
        .padding(.bottom, 16)
    }

    private var selectedDonationBinding: Binding<String?> {
        Binding(
            get: { selectedDonationProductID },
            set: { newValue in
                selectedDonationProductID = newValue
            }
        )
    }

    private var selectedDonationProduct: Product? {
        guard let selectedDonationProductID else {
            return nil
        }

        return supportStore.donationProducts.first(where: { $0.id == selectedDonationProductID })
    }

    private var isSupportActionInFlight: Bool {
        supportStore.purchaseInFlightProductID != nil || supportStore.isRestoringPurchases
    }

    private func selectDefaultDonationIfNeeded() {
        let availableDonationIDs = Set(supportStore.donationProducts.map(\.id))

        if let selectedDonationProductID, availableDonationIDs.contains(selectedDonationProductID) {
            return
        }

        if availableDonationIDs.contains(SupportStore.donationMediumProductID) {
            self.selectedDonationProductID = SupportStore.donationMediumProductID
            return
        }

        selectedDonationProductID = supportStore.donationProducts.first?.id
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

    private func restorePurchases() async {
        let result = await supportStore.restorePurchases()

        switch result {
        case .restored:
            purchaseStatusMessage = "Your monthly support has been restored. Thank you."
        case .noActiveSubscription:
            purchaseStatusMessage = "No active Local Loop subscription was found for this App Store account."
        case .failed:
            purchaseStatusMessage = "We couldn't restore purchases. Please try again."
        }
    }
}

#Preview {
    SupportSheetView(supportStore: SupportStore())
}
