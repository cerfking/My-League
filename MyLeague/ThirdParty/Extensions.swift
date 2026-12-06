import SwiftUI
import UIKit

extension NSAttributedString {
    convenience init?(htmlString: String) {
        let modifiedHTMLString = htmlString.replacingOccurrences(of: "<br>", with: "<br/>")
        guard let data = modifiedHTMLString.data(using: .utf8) else { return nil }
        let options: [NSAttributedString.DocumentReadingOptionKey: Any] = [
            .documentType: NSAttributedString.DocumentType.html,
            .characterEncoding: String.Encoding.utf8.rawValue
        ]
        do {
            try self.init(data: data, options: options, documentAttributes: nil)
        } catch {
            return nil
        }
    }
}

extension String {
    func toPlainText() -> String {
        self.replacingOccurrences(of: #"<[^>]+>"#, with: "", options: .regularExpression)
    }
    func replacingBrTags() -> String {
            return self.replacingOccurrences(of: "<br>", with: "\n")
        }
}
