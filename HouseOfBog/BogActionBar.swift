import SwiftUI

/// Keep/Send controls for one bog. Self-contained — owns its own
/// PostcardViewModel, so each place this appears (Browse, Luck, Detail) has
/// its own independent share/save state. Once a choice is made for a given
/// bog it's shown as locked from then on; see BogDecisions.
struct BogActionBar: View {
    let bog: BogImage
    let width: CGFloat

    @State private var vm = PostcardViewModel()
    @State private var decisions = BogDecisions.shared

    private var decision: CardChoice? { decisions.decision(for: bog.id) }

    var body: some View {
        VStack(spacing: 6) {
            if let decision {
                Label(
                    decision == .kept ? "Kept" : "Sent",
                    systemImage: decision == .kept ? "checkmark.circle.fill" : "paperplane.fill"
                )
                .font(.subheadline.bold())
                .foregroundStyle(decision == .kept ? .green : .blue)
                .padding(.vertical, 6)
                .accessibilityLabel(decision == .kept ? "You kept this one" : "You sent this one")
            } else {
                HStack(spacing: 12) {
                    Button {
                        vm.impactMedium()
                        Task {
                            await vm.saveToPhotos(bog: bog, width: width)
                            if vm.saveResult == .success {
                                decisions.recordDecision(.kept, for: bog.id)
                            }
                        }
                    } label: {
                        Label("Keep", systemImage: "square.and.arrow.down")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(vm.isSaving)
                    .accessibilityLabel("Keep this bog for yourself")
                    .accessibilityHint("Saves it to your Photos. You won't be able to send this one after.")

                    Button {
                        vm.impactMedium()
                        Task {
                            await vm.prepareAndShare(bog: bog, width: width)
                        }
                    } label: {
                        Label("Send", systemImage: "paperplane")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityLabel("Send this bog to a friend")
                    .accessibilityHint("You won't be able to keep this one after.")
                }

                if vm.saveResult == .deniedPermission {
                    Text("Allow Photos access in Settings to keep this one.")
                        .font(.caption)
                        .foregroundStyle(.red)
                } else if vm.saveResult == .failed {
                    Text("Couldn't save — try again.")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .sheet(
            isPresented: $vm.isSharing,
            onDismiss: {
                if vm.lastShareCompleted {
                    decisions.recordDecision(.sent, for: bog.id)
                    GameState.shared.recordSend(bogID: bog.id)
                }
            }
        ) {
            if let items = vm.shareItems {
                ShareSheet(items: items) { completed in
                    vm.lastShareCompleted = completed
                }
            }
        }
    }
}
