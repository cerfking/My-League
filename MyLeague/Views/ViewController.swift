//
//import UIKit
//import SceneKit
//import GLTFKit2
//import Alamofire
//
//class ViewController: UIViewController {
//    var asset: GLTFAsset? {
//        didSet {
//            if let asset = asset {
//                let source = GLTFSCNSceneSource(asset: asset)
//                sceneView.scene = source.defaultScene
//                
////                animations = source.animations
////             
////                for animation in animations {
////                    print(animation.name)
////                }
////                if let defaultAnimation = animations.first {
////                    defaultAnimation.animationPlayer.animation.usesSceneTimeBase = false
////                    defaultAnimation.animationPlayer.animation.repeatCount = .greatestFiniteMagnitude
////                    sceneView.scene?.rootNode.addAnimationPlayer(defaultAnimation.animationPlayer, forKey: nil)
////                    defaultAnimation.animationPlayer.play()
////                }
//                sceneView.scene?.rootNode.addChildNode(cameraNode)
//            }
//        }
//    }
//
//    private var sceneView: SCNView = SCNView()
//
//    private var animations = [GLTFSCNAnimation]()
//
//    private let camera = SCNCamera()
//    private let cameraNode = SCNNode()
//    private let champion: Champion
//    init(champion: Champion) {
//        self.champion = champion
//        super.init(nibName: nil, bundle: nil)
//    }
//    
//    required init?(coder: NSCoder) {
//        fatalError("init(coder:) has not been implemented")
//    }
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        loadAsset()
//        sceneView.allowsCameraControl = true
//        sceneView.autoenablesDefaultLighting = true
//        sceneView.backgroundColor = .systemBackground
//        view.addSubview(sceneView)
//
//        //loadAsset()
//    }
//    
//    override func viewDidLayoutSubviews() {
//        sceneView.frame = CGRect(x: 0, y: 0, width: 400, height: 800)
//    }
//
//    private func loadAsset() {
//        CacheManager.shared.clearAllModelFilesFromDirectory()
//      
//        let destination = DownloadRequest.suggestedDownloadDestination(for: .documentDirectory)
//        //let url = championIdToModelUrl[champion.id]
//        guard let url = championIdToModelUrl[champion.id] else {
//            return
//        }
//        
//        AF.download(url!, to: destination).responseURL{ [weak self] response in
//            GLTFAsset.load(with: response.fileURL!, options: [:]) { (progress, status, maybeAsset, maybeError, _) in
//                DispatchQueue.main.async {
//                    if status == .complete {
//                        self?.asset = maybeAsset
//                    } else if let error = maybeError {
//                        print("Failed to load glTF asset: \(error)")
//                    }
//                }
//            }
//                    
//                  
//        }
//       
//
//        
//    }
//}
