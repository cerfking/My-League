//
//  ItemModel.swift
//  MyLeague
//
//  Created by Sebastian on 5/17/24.
//

import Foundation


struct ItemData: Codable {
    let data: [String: Item]
}

struct Item: Codable {
    let name: String
    let description: String
    let colloq: String
    let plaintext: String
    let into: [String]?
    let image: ItemImage
    let gold: ItemGold
    let tags: [String]
    
   
}

struct ItemImage: Codable {
    let full: String
    let sprite: String
    let group: String
    let x: Int
    let y: Int
    let w: Int
    let h: Int
}

struct ItemGold: Codable {
    let base: Int
    let total: Int
    let sell: Int
    let purchasable: Bool
}
