////
////  ARQuicklookView.swift
////  MyLeague
////
////  Created by Sebastian on 2024/1/31.
////
//import SwiftUI
//import QuickLook
//import ARKit
//
//struct ARQuickLookView: UIViewControllerRepresentable {
//    
//    // Properties: the file name (without extension), and whether we'll let
//    // the user scale the preview content.
//    let url: URL
//     
//     func makeUIViewController(context: Context) -> some UIViewController {
//       return QuickLookWrapper(url: url)
//     }
//     
//     func updateUIViewController(_ uiViewController: UIViewControllerType, context: Context) {
//     }
//   }
//
//   class QuickLookWrapper : UIViewController, QLPreviewControllerDataSource, QLPreviewControllerDelegate {
//     
//     var url: URL?
//     var qlController : QLPreviewController?
//       var responseURL: URL?
//     
//     required init?(coder: NSCoder) {
//       fatalError("no supported")
//     }
//     
//     init(url: URL) {
//        super.init(nibName: nil, bundle: nil)
//       self.url = url
//       
//     }
//       
//       override func viewDidLoad() {
//           CacheManager.shared.clearAllModelFilesFromDirectory()
//           let destination = DownloadRequest.suggestedDownloadDestination(for: .documentDirectory)
//        
//           AF.download(url!, to: destination).responseURL{ [weak self] response in
//               self?.responseURL = response.fileURL
//               
//               if self?.qlController == nil {
//                 self?.qlController = QLPreviewController()
//                 self?.qlController?.dataSource = self
//                 self?.qlController?.delegate = self
//                   self?.navigationController?.pushViewController((self?.qlController!)!, animated: false)
//                       //self.present(self.qlController!, animated: true)
//               }
//            }
//         
//          
//       }
//     
////     override func viewWillAppear(_ animated: Bool) {
////       super.viewWillAppear(animated)
////       if self.qlController == nil {
////         self.qlController = QLPreviewController()
////         self.qlController?.dataSource = self
////         self.qlController?.delegate = self
////           self.navigationController?.pushViewController(self.qlController!, animated: false)
////               //self.present(self.qlController!, animated: true)
////       }
////     }
//     
//     @objc func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
//       return 1
//     }
//     
//     func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
//         let previewItem = ARQuickLookPreviewItem(fileAt: responseURL!)
//       return previewItem
//     }
//     
//     func previewControllerWillDismiss(_ controller: QLPreviewController) {
//         self.navigationController?.popViewController(animated: false)?.dismiss(animated: true)
//       //dismiss(animated: true)
//     }
//}
//
////#Preview {
////    ARQuickLookView(name: "teemo")
////}
