import UIKit
final class Editor: UITextView {
    override var textInputMode: UITextInputMode? {
        UITextInputMode.activeInputModes.first { $0.primaryLanguage == "mul" } ?? super.textInputMode
    }
    override var textInputContextIdentifier: String? { "grid-test-pad" }
}
@main class Pad: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let w = UIWindow(frame: UIScreen.main.bounds)
        window = w
        let root = UIViewController()
        root.view.backgroundColor = .systemBackground
        let title = UILabel()
        title.text = "九宮格試打"
        title.font = .boldSystemFont(ofSize: 27)
        let info = UILabel()
        info.text = "台語齒盤　／　iOS 鍵盤擴充套件測試"
        info.font = .systemFont(ofSize: 14)
        info.textColor = .secondaryLabel
        let editor = Editor()
        editor.font = .systemFont(ofSize: 26)
        editor.accessibilityIdentifier = "Editor"
        editor.autocorrectionType = .no
        editor.autocapitalizationType = .none
        editor.backgroundColor = .secondarySystemBackground
        editor.layer.cornerRadius = 14
        editor.textContainerInset = UIEdgeInsets(top: 18,left: 12,bottom: 16,right: 12)
        let stack = UIStackView(arrangedSubviews: [title,info,editor])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        root.view.addSubview(stack)
        let safe = root.view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([stack.leadingAnchor.constraint(equalTo: safe.leadingAnchor,constant: 19),stack.trailingAnchor.constraint(equalTo: safe.trailingAnchor,constant: -19),stack.topAnchor.constraint(equalTo: safe.topAnchor,constant: 24),stack.bottomAnchor.constraint(equalTo: root.view.keyboardLayoutGuide.topAnchor,constant: -20)])
        w.rootViewController = root
        w.makeKeyAndVisible()
        print("INPUT MODES", UITextInputMode.activeInputModes.map { $0.primaryLanguage ?? "nil" })
        editor.becomeFirstResponder()
        return true
    }
}
