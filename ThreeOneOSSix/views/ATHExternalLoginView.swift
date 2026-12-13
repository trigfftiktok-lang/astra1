import SwiftUI

struct ATHExternalLoginView: View {
    @ObservedObject var manager: LicenseManager
    @State private var key = ""
    @FocusState private var keyFocused: Bool

    private var canSubmit: Bool {
        !key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !manager.isBusy
    }

    var body: some View {
        ZStack {
            AppTheme.pageBackground
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer(minLength: 52)

                    Image("ATHExternalLogo")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 82, height: 82)
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .stroke(Color(uiColor: .separator).opacity(0.45), lineWidth: 1)
                        }
                        .shadow(color: AppTheme.accent.opacity(0.18), radius: 16, y: 6)

                    Text("ASTRA IOS")
                        .font(.system(size: 30, weight: .black, design: .monospaced))
                        .tracking(2.2)
                        .foregroundStyle(.primary)
                        .padding(.top, 12)

                    Text("SECURE ACCESS // LICENSE GATE")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .tracking(1.5)
                        .foregroundStyle(.secondary)
                        .padding(.top, 10)

                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(AppTheme.accent.opacity(0.12))
                                    .frame(width: 42, height: 42)
                                Circle()
                                    .stroke(AppTheme.accent.opacity(0.55), lineWidth: 1)
                                    .frame(width: 34, height: 34)
                                Image(systemName: manager.isBusy ? "arrow.triangle.2.circlepath" : "lock.fill")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(AppTheme.accent)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text("WELCOME BACK")
                                    .font(.system(size: 15, weight: .bold, design: .rounded))
                                    .tracking(1.0)
                                    .foregroundStyle(.primary)
                                Text(manager.isBusy ? "Checking secure access..." : "Enter your license key to continue")
                                    .font(.system(size: 12, weight: .medium, design: .rounded))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Circle()
                                .fill(manager.isBusy ? Color.orange : Color.green)
                                .frame(width: 8, height: 8)
                        }
                        .padding(.bottom, 24)

                        Text("LICENSE KEY")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .tracking(1.5)
                            .foregroundStyle(.secondary)
                            .padding(.bottom, 8)

                        HStack(spacing: 12) {
                            Image(systemName: "key.horizontal.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(AppTheme.accent)
                            TextField("Paste your access key", text: $key)
                                .focused($keyFocused)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .submitLabel(.done)
                                .onSubmit { activate() }
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(.primary)
                                .tint(AppTheme.accent)
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 54)
                        .background(Color(uiColor: .secondarySystemFill), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 15, style: .continuous)
                                .stroke(keyFocused ? AppTheme.accent : Color(uiColor: .separator), lineWidth: keyFocused ? 1.4 : 0.8)
                        }

                        HStack {
                            Image(systemName: manager.rememberKey ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(AppTheme.accent)
                            Text("Remember this device")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(.secondary)
                            Spacer()
                            Toggle("", isOn: $manager.rememberKey)
                                .labelsHidden()
                                .tint(AppTheme.accent)
                                .scaleEffect(0.82)
                        }
                        .padding(.top, 14)

                        Button(action: activate) {
                            HStack(spacing: 10) {
                                Image(systemName: manager.isBusy ? "arrow.triangle.2.circlepath" : "arrow.right.circle.fill")
                                Text(manager.isBusy ? "VERIFYING..." : "CONTINUE")
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .tracking(1.2)
                            }
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(AppTheme.accent, in: Capsule())
                            .overlay { Capsule().stroke(Color.black.opacity(0.12), lineWidth: 0.8) }
                        }
                        .buttonStyle(.plain)
                        .disabled(!canSubmit)
                        .opacity(canSubmit ? 1 : 0.45)
                        .padding(.top, 20)

                        if let message = manager.message {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "exclamationmark.circle.fill")
                                Text(message)
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .foregroundStyle(Color.red)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay { RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.red.opacity(0.22), lineWidth: 1) }
                            .padding(.top, 14)
                        }
                    }
                    .padding(22)
                    .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .stroke(Color(uiColor: .separator).opacity(0.55), lineWidth: 1)
                    }
                    .shadow(color: Color.black.opacity(0.10), radius: 22, y: 10)
                    .padding(.horizontal, 24)
                    .padding(.top, 34)

                    HStack(spacing: 12) {
                        Rectangle().fill(Color(uiColor: .separator)).frame(height: 1)
                        Text("ASTRA IOS / V2.0")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .tracking(1.2)
                            .foregroundStyle(.tertiary)
                        Rectangle().fill(Color(uiColor: .separator)).frame(height: 1)
                    }
                    .padding(.horizontal, 28)
                    .padding(.top, 26)
                    Spacer(minLength: 42)
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 28)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .preferredColorScheme(.light)
    }

    private func activate() {
        keyFocused = false
        manager.activate(key: key)
    }
}
