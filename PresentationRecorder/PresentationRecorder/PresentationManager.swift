import SwiftUI
import PDFKit

class PresentationManager: ObservableObject {
    @Published var slides: [UIImage] = []
    @Published var currentIndex = 0
    @Published var hasPresentation = false
    @Published var isLoading = false

    var currentSlide: UIImage? {
        guard !slides.isEmpty else { return nil }
        return slides[currentIndex]
    }

    var slideCount: Int { slides.count }

    func loadPDF(from url: URL) {
        guard url.startAccessingSecurityScopedResource() else { return }
        defer { url.stopAccessingSecurityScopedResource() }

        DispatchQueue.main.async { self.isLoading = true }

        guard let pdf = PDFDocument(url: url) else {
            DispatchQueue.main.async { self.isLoading = false }
            return
        }

        DispatchQueue.global(qos: .userInitiated).async {
            var images: [UIImage] = []
            for i in 0..<pdf.pageCount {
                guard let page = pdf.page(at: i) else { continue }
                let pageRect = page.bounds(for: .mediaBox)
                let scale: CGFloat = 2.0
                let size = CGSize(width: pageRect.width * scale, height: pageRect.height * scale)

                let renderer = UIGraphicsImageRenderer(size: size)
                let image = renderer.image { ctx in
                    UIColor.white.setFill()
                    ctx.fill(CGRect(origin: .zero, size: size))
                    ctx.cgContext.translateBy(x: 0, y: size.height)
                    ctx.cgContext.scaleBy(x: scale, y: -scale)
                    page.draw(with: .mediaBox, to: ctx.cgContext)
                }
                images.append(image)
            }

            DispatchQueue.main.async {
                self.slides = images
                self.currentIndex = 0
                self.hasPresentation = !images.isEmpty
                self.isLoading = false
            }
        }
    }

    func next() {
        if currentIndex < slides.count - 1 { currentIndex += 1 }
    }

    func previous() {
        if currentIndex > 0 { currentIndex -= 1 }
    }
}
