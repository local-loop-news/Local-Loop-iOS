import SwiftUI

struct SupportSheetView: View {
    @Bindable var supportStore: SupportStore
    @Environment(\.dismiss) private var dismiss

    @State private var activeAlert: SupportSheetAlert?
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
            .task {
                await supportStore.loadProducts()
                await supportStore.refreshSubscriptionStatus()
                selectDefaultDonationIfNeeded()
            }
            .onChange(of: supportStore.donationProducts.map(\.productID)) {
                selectDefaultDonationIfNeeded()
            }
            .toolbar(.hidden, for: .navigationBar)
            .alert(item: $activeAlert) { alert in
                Alert(
                    title: Text(alert.title),
                    message: Text(alert.message),
                    dismissButton: .default(Text("OK"))
                )
            }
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
                    ForEach(supportStore.donationProducts, id: \.productID) { product in
                        Text(product.displayPrice)
                            .tag(Optional(product.productID))
                    }
                }
                .pickerStyle(.segmented)
                .padding(.vertical, 8)

                Button {
                    guard let selectedDonationProduct else { return }
                    Task {
                        await purchase(selectedDonationProduct)
                    }
                } label: {
                    if let selectedDonationProduct, supportStore.purchaseInFlightProductID == selectedDonationProduct.productID {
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
                ForEach(supportStore.subscriptionProducts, id: \.productID) { product in
                    subscriptionRow(for: product)

                    Rectangle()
                        .fill(LLColor.borderSubtle)
                        .frame(height: 1)
                }
            }
        }
    }

    @ViewBuilder
    private func subscriptionRow(for product: SupportProduct) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(product.displayName)
                    .localLoopTextStyle(.headline, color: LLColor.textPrimary)

                Spacer()

                Text(product.displayPrice)
                    .localLoopTextStyle(.headline, color: LLColor.accentPrimary)
            }

            Text(product.displayDescription)
                .localLoopTextStyle(.footnote, color: LLColor.textTertiary)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                Task {
                    await purchase(product)
                }
            } label: {
                if supportStore.purchaseInFlightProductID == product.productID {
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
            Text("Already a monthly supporter?")
                .localLoopTextStyle(.footnote, color: LLColor.textTertiary)

            Button {
                Task {
                    await restorePurchases()
                }
            } label: {
                if supportStore.isRestoringPurchases {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                } else {
                    Text("Restore Subscription")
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
            .accessibilityLabel("Restore subscription")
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

    private var selectedDonationProduct: SupportProduct? {
        guard let selectedDonationProductID else {
            return nil
        }

        return supportStore.donationProducts.first(where: { $0.productID == selectedDonationProductID })
    }

    private var isSupportActionInFlight: Bool {
        supportStore.purchaseInFlightProductID != nil || supportStore.isRestoringPurchases
    }

    private func selectDefaultDonationIfNeeded() {
        let availableDonationIDs = Set(supportStore.donationProducts.map(\.productID))

        if let selectedDonationProductID, availableDonationIDs.contains(selectedDonationProductID) {
            return
        }

        if availableDonationIDs.contains(SupportStore.donationMediumProductID) {
            self.selectedDonationProductID = SupportStore.donationMediumProductID
            return
        }

        selectedDonationProductID = supportStore.donationProducts.first?.productID
    }

    private func purchase(_ product: SupportProduct) async {
        let result = await supportStore.purchase(product)

        switch result {
        case .success:
            activeAlert = successAlert(for: product)
        case .pending:
            activeAlert = SupportSheetAlert(
                title: "Purchase Pending",
                message: "Your purchase is awaiting approval. Thank you for your support - we'll unlock access as soon as it's confirmed."
            )
        case .cancelled:
            break
        case .failed:
            activeAlert = SupportSheetAlert(
                title: "Payment Didn't Go Through",
                message: "We couldn't complete the purchase this time. If you try again, your support means a lot to us."
            )
        }
    }

    private func restorePurchases() async {
        let result = await supportStore.restorePurchases()

        switch result {
        case .restored:
            activeAlert = SupportSheetAlert(
                title: "Welcome Back",
                message: "Your monthly support is active again. Thank you for continuing to support Local Loop."
            )
        case .noActiveSubscription:
            activeAlert = SupportSheetAlert(
                title: "No Active Subscription",
                message: "We couldn't find an active subscription for this App Store account. If you choose to subscribe, we deeply appreciate your support."
            )
        case .failed:
            activeAlert = SupportSheetAlert(
                title: "Restore Failed",
                message: "We couldn't restore purchases this time. Please try again."
            )
        }
    }

    private func successAlert(for product: SupportProduct) -> SupportSheetAlert {
        switch product.kind {
        case .donation:
            return SupportSheetAlert(
                title: "Thank You So Much",
                message: "Your donation directly supports Local Loop and helps us keep local journalism calm, useful, and independent. We truly appreciate you."
            )
        case .subscription:
            return SupportSheetAlert(
                title: "You're a Supporter - Thank You",
                message: "Your monthly support keeps Local Loop sustainable for Omaha readers. We're genuinely grateful to have you with us."
            )
        case .unknown:
            return SupportSheetAlert(
                title: "Thank You So Much",
                message: "Your support helps keep Local Loop sustainable for Omaha readers. We truly appreciate you."
            )
        }
    }
}

private struct SupportSheetAlert: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}

#Preview {
    SupportSheetView(supportStore: SupportStore(purchasing: MockSupportPurchasing()))
}
