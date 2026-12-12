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

    init(gameName: String, tagLine: String) {
        self.gameName = gameName
        self.tagLine = tagLine
      
    }

    func getAccount() async throws -> AccountDto {
        AppGroupStorage.shared.gameName = gameName
        AppGroupStorage.shared.tagLine = tagLine


        return try await Riot.api.account(gameName: gameName, tagLine: tagLine)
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
