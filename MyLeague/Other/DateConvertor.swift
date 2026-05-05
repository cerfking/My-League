//
//  DateConvertor.swift
//  MyLeague
//
//  Created by Sebastian on 5/10/24.
//

import Foundation

class DateConvertor {
    static let shared = DateConvertor()
    func convert(timestamp: UInt64) -> String {
        let timeInterval = TimeInterval(timestamp) / 1000

        // Step 2: Create a `Date` object from the `TimeInterval`
        let date = Date(timeIntervalSince1970: timeInterval)

        // Step 3: Create and configure a `DateFormatter`
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM/dd/yyyy"  // Desired date format
        dateFormatter.timeZone = TimeZone.current  // Adjust to your local timezone
        dateFormatter.locale = Locale(identifier: "en_US")  // Adjust to your preferred locale

        // Step 4: Convert `Date` to String
        let formattedDate = dateFormatter.string(from: date)
        return formattedDate
    }
    func convertToMin(timestamp: UInt64) -> String {
        let timeInterval = TimeInterval(timestamp) / 1000

        // Step 2: Create a `Date` object from the `TimeInterval`
        let date = Date(timeIntervalSince1970: timeInterval)

        // Step 3: Create and configure a `DateFormatter`
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM/dd HH:mm"  /// Desired date format
        dateFormatter.timeZone = TimeZone.current  // Adjust to your local timezone
        dateFormatter.locale = Locale(identifier: "en_US")  // Adjust to your preferred locale

        // Step 4: Convert `Date` to String
        let formattedDate = dateFormatter.string(from: date)
        return formattedDate
    }
}
