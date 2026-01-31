//
//  EmailLoginView.swift
//  MyApp
//

import SwiftUI

struct EmailLoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var email = ""
    @State private var password = ""
    @State private var isSignUp = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .autocapitalization(.none)
                        .keyboardType(.emailAddress)
                    SecureField("Password", text: $password)
                        .textContentType(isSignUp ? .newPassword : .password)
                } header: {
                    Text("Account")
                }

                Section {
                    if authViewModel.isLoading {
                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                        .listRowBackground(Color.clear)
                    } else {
                        Button(isSignUp ? "Create account" : "Sign in") {
                            Task {
                                if isSignUp {
                                    await authViewModel.signUpWithEmail(email: email, password: password)
                                } else {
                                    await authViewModel.signInWithEmail(email: email, password: password)
                                }
                                if authViewModel.isLoggedIn {
                                    dismiss()
                                }
                            }
                        }
                        .disabled(email.isEmpty || password.isEmpty)
                        .frame(maxWidth: .infinity)
                    }
                }

                if let message = authViewModel.errorMessage {
                    Section {
                        Text(message)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle(isSignUp ? "Sign up" : "Sign in")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        authViewModel.clearError()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(isSignUp ? "Sign in instead" : "Sign up") {
                        isSignUp.toggle()
                        authViewModel.clearError()
                    }
                }
            }
        }
    }
}
