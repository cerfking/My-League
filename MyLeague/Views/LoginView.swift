//
//  ContentView.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/5.
//

import SwiftUI
import Observation
import LeagueCore

struct LoginView: View {
    enum Field {
        case gamaName
        case tagLine
    }
   
    @State private var showMainView: Bool
    @State var viewModel: LoginViewViewModel
    @State private var mainViewAccount: AccountDto? // Declare mainViewPuuid here
    @State private var showAlert = false
    /// Why the last sign-in failed, for the alert.
    @State private var signInError: (any Error)?
    @State private var isLoading = false
    @FocusState private var focusedField: Field?
 //   @ObservedObject private var keyboard = KeyboardResponder()
    init(showMainView: Bool = false, viewModel: LoginViewViewModel) {
        self._showMainView = State(initialValue: showMainView)
        self._viewModel = State(initialValue: viewModel)
    }
   
    private var signInErrorTitle: LocalizedStringResource {
        switch signInError as? RiotError {
        case .keyRejected: "API key expired"
        case .rateLimited: "Too many requests"
        case .offline: "You're offline"
        case .badResponse, .decodingFailed: "Riot is having trouble"
        case .notFound, nil: "Account not found"
        }
    }

    private var signInErrorHint: LocalizedStringResource {
        switch signInError as? RiotError {
        case .keyRejected: "Paste a new development key into Secrets.xcconfig and rebuild."
        case .rateLimited: "Wait a minute, then try again."
        case .offline: "Check your connection, then try again."
        case .badResponse, .decodingFailed: "Try again later."
        case .notFound, nil: "Check the name and tag."
        }
    }

    var body: some View {
        ZStack {
            VStack(alignment: .center) {
                HStack {
                    Image("Summoner_Stats")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 70, height: 70)
                      
                    VStack(alignment: .leading) {
                        Text("SUMMONER")
                            .font(.title)
                            .bold()
                            .foregroundStyle(.red)
                        Text("STATS")
                            .font(.title)
                            .bold()
                            .foregroundStyle(.red)
                    }
                }
                .padding(.vertical, 50)
               
                
                
                
                TextField("Game Name", text: $viewModel.gameName)
                    .focused($focusedField, equals: Field.gamaName)
                    .submitLabel(.next)
                    .autocorrectionDisabled()
                    .padding()
                    .background(Color(uiColor: .secondarySystemBackground))
                  
            
                TextField("Tag Line", text: $viewModel.tagLine)
                    .focused($focusedField, equals: Field.tagLine)
                    .autocorrectionDisabled()
                    .padding()
                    .background(Color(uiColor: .secondarySystemBackground))
                    
                Spacer()
                
                Button {
                    isLoading = true
                    Task {
                        do {
                            // A Task started from a button runs on the main
                            // actor, and so does everything after this await.
                            let account = try await viewModel.getAccount()
                            AppGroupStorage.shared.puuid = account.puuid
                            PhoneSessionManager.shared.send(account)

                            mainViewAccount = account
                            isLoading = false
                            showMainView = true
                        } catch {
                            signInError = error
                            showAlert = true
                        }
                    }
                
                   
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 30)
                            .foregroundColor(Color(uiColor: .secondarySystemBackground))
                       Image(systemName: "arrow.right")
                            .resizable()
                            .scaledToFit()
                            .scaleEffect(0.3)
                            .foregroundColor(Color(uiColor: .gray))
                        
                    }
                }
                .frame(width: 80, height: 80)
                .padding(.bottom)
               
               
            }
            if isLoading  {
                RoundedRectangle(cornerRadius: 10)
                    .frame(width:120, height:120)
                    .foregroundColor(Color(uiColor: .secondarySystemBackground).opacity(0.7))
                ProgressView("Loading")
               
            }
            
        }
        
            
            //.padding(.bottom, keyboard.currentHeight)
           // .edgesIgnoringSafeArea(.bottom)
           // .animation(.easeOut(duration: 0.16))
            .onSubmit {
                switch focusedField {
                case .gamaName:
                       focusedField = .tagLine
                default:
                    break
                }
            }
            .alert(Text(signInErrorTitle), isPresented: $showAlert) {
                Button("OK", role: .cancel) { isLoading = false }
            } message: {
                Text(signInErrorHint)
            }
            
        
            .padding()
          

            .fullScreenCover(isPresented: $showMainView, onDismiss: { mainViewAccount = nil}) {
                if let account = mainViewAccount {
                    MainView(isMainViewPresented: $showMainView, account: account)
                      //  .environment(\.colorScheme, .dark)
                      //  .accentColor(.white)
                    
//                    MatchHistoryView(viewModel: MatchHistoryViewViewModel(account: account), isMainViewPresented: $showMainView)
//                        .environment(\.colorScheme, .dark)
                        
                }
            }
            .onAppear() {
                focusedField = .gamaName
            }
    }
    
    
      
    
}


#Preview {
    LoginView(viewModel: LoginViewViewModel(gameName: "", tagLine: ""))
}
