import SwiftUI

struct ShareSheet: UIViewControllerRepresentable {
    var items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        
        controller.excludedActivityTypes = [
            .copyToPasteboard,
            .saveToCameraRoll,
            .addToReadingList,
            .assignToContact,
            .print,
            .markupAsPDF,
            .openInIBooks,
            .airDrop,
            .message,
            .mail
        ]
        
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
