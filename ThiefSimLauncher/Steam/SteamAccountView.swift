// SPDX-License-Identifier: GPL-3.0-or-later

import SwiftUI

struct SteamAccountView: View {
    @ObservedObject private var model = SteamSignInModel.shared
    @State private var accountName = ""
    @State private var password = ""
    @State private var guardCode = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Steam account") {
                    if model.signedIn {
                        Label(model.accountName ?? "Signed in", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Button("Sign out", role: .destructive) {
                            model.signOut()
                            password = ""
                            guardCode = ""
                        }
                    } else {
                        TextField("Steam account name", text: $accountName)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        SecureField("Password", text: $password)
                            .textContentType(.password)

                        Button {
                            model.signIn(account: accountName, password: password)
                            password = ""
                        } label: {
                            if model.signInBusy {
                                ProgressView()
                            } else {
                                Text("Sign in with password")
                            }
                        }
                        .disabled(model.signInBusy || accountName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || password.isEmpty)

                        Button("Sign in with QR code") {
                            model.beginQR()
                        }
                        .disabled(model.signInBusy)

                        if let image = model.qrImage {
                            Image(uiImage: image)
                                .interpolation(.none)
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: 220)
                                .frame(maxWidth: .infinity)
                            if let url = model.qrLink {
                                Link("Open sign-in in Steam", destination: url)
                            }
                        }

                        if let prompt = model.guardPrompt {
                            if prompt.canApprove {
                                Text("Approve this sign-in in the Steam mobile app or through the email confirmation link.")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                            if prompt.codeType != nil {
                                Text(prompt.hint)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                TextField("Steam Guard code", text: $guardCode)
                                    .textInputAutocapitalization(.characters)
                                    .autocorrectionDisabled()
                                Button("Submit Steam Guard code") {
                                    model.submitGuardCode(guardCode)
                                    guardCode = ""
                                }
                                .disabled(guardCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            }
                        }
                    }
                }

                if let error = model.signInError {
                    Section("Sign-in status") {
                        Text(error).foregroundStyle(.red)
                    }
                }

                Section {
                    Text("Authentication is handled by Steam. This app does not intentionally store your password. Session tokens are stored in this device's Keychain.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Steam")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
