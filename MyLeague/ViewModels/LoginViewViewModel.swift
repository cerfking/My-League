//
//  LoginViewViewModel.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/5.
//

import Foundation
import Observation
@Observable
class LoginViewViewModel {
   
    var gameName: String
    var tagLine: String
    private let apiClient: RiotAPIClient

    init(gameName: String, tagLine: String, apiClient: RiotAPIClient = .shared) {
        self.gameName = gameName
        self.tagLine = tagLine
        self.apiClient = apiClient
      
    }

    func getAccount() async throws -> AccountDto {
        AppGroupStorage.shared.gameName = gameName
        AppGroupStorage.shared.tagLine = tagLine


        return try await apiClient.getAccount(gameName: gameName, tagLine: tagLine)
    }
    
    func getAccount(completion:@escaping (AccountDto) -> Void) async throws {
        let account = try await getAccount()
        completion(account)
    }
    
}

struct AccountDto: Codable, Hashable {
    let puuid: String
    let gameName: String
    let tagLine: String
    
}

enum MLError: Error {
    case invalidURL
    case decodeError
    case responseError
}
