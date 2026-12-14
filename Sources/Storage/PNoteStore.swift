import SwiftUI
import PDFKit
import PencilKit

@MainActor
final class PNoteStore: ObservableObject {
    @Published var notebooks: [Notebook] = []
    @Published var customFolders: [String] = ["Học tập", "Toán & Khoa học", "Ngoại ngữ", "Kế hoạch", "Cá nhân"]
    @Published var pencilOnlyMode: Bool = true
    @Published var showToolPicker: Bool = true

    private var saveTask: Task<Void, Never>?
    private let baseDirectory: URL

    init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        baseDirectory = appSupport.appendingPathComponent("PNoteData", isDirectory: true)
        try? FileManager.default.createDirectory(at: baseDirectory, withIntermediateDirectories: true)
        loadFromDisk()
    }

    private var notebooksURL: URL { baseDirectory.appendingPathComponent("notebooks.json") }
    private var foldersURL: URL { baseDirectory.appendingPathComponent("folders.json") }

    func loadFromDisk() {
        if let fData = try? Data(contentsOf: foldersURL),
           let decodedFolders = try? JSONDecoder().decode([String].self, from: fData),
           !decodedFolders.isEmpty {
            self.customFolders = decodedFolders
        }

        if let data = try? Data(contentsOf: notebooksURL),
           let decoded = try? JSONDecoder().decode([Notebook].self, from: data),
           !decoded.isEmpty {
            self.notebooks = decoded.sorted { $0.updatedAt > $1.updatedAt }
        } else {
            let welcome = Self.createWelcomeNotebook()
            self.notebooks = [welcome]
            saveImmediately()
        }
    }

    func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task {
            try? await Task.sleep(nanoseconds: 400_000_000)
            guard !Task.isCancelled else { return }
            saveImmediately()
        }
    }

    func saveImmediately() {
        let currentNotebooks = notebooks
        let currentFolders = customFolders
        let nbURL = notebooksURL
        let fURL = foldersURL

        Task.detached(priority: .utility) {
            if let encoded = try? JSONEncoder().encode(currentNotebooks) {
                try? encoded.write(to: nbURL, options: .atomic)
            }
            if let fEncoded = try? JSONEncoder().encode(currentFolders) {
                try? fEncoded.write(to: fURL, options: .atomic)
            }
        }
    }

    // MARK: - Folder CRUD

    func addFolder(_ name: String) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, !customFolders.contains(clean) else { return }
        customFolders.append(clean)
        scheduleSave()
    }

    func deleteFolder(_ name: String) {
        guard customFolders.count > 1 else { return }
        customFolders.removeAll { $0 == name }
        scheduleSave()
    }

    // MARK: - Notebook CRUD

    func addNotebook(_ notebook: Notebook) {
        notebooks.insert(notebook, at: 0)
        if !customFolders.contains(notebook.folder) {
            customFolders.append(notebook.folder)
        }
        saveImmediately()
    }

    func updateNotebook(_ updated: Notebook) {
        if let idx = notebooks.firstIndex(where: { $0.id == updated.id }) {
            var copy = updated
            copy.updatedAt = Date()
            notebooks[idx] = copy
            scheduleSave()
        }
    }

    func deleteNotebook(_ id: UUID) {
        notebooks.removeAll { $0.id == id }
        saveImmediately()
    }

    func toggleStar(_ id: UUID) {
        if let idx = notebooks.firstIndex(where: { $0.id == id }) {
            notebooks[idx].starred.toggle()
            scheduleSave()
        }
    }

    // MARK: - Native Apple PDFKit Import

    func importPDF(from url: URL, folder: String = "Học tập", maxPages: Int = 80) -> Notebook? {
        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }

        guard let doc = PDFDocument(url: url), doc.pageCount > 0 else { return nil }
        let count = min(doc.pageCount, maxPages)
        var pages: [NotePage] = []

        for i in 0..<count {
            guard let pdfPage = doc.page(at: i) else { continue }
            let bounds = pdfPage.bounds(for: .mediaBox)
            let orientation: PageOrientation = bounds.width > bounds.height ? .landscape : .portrait
            let targetLong: CGFloat = 1580
            let scale = min(2.5, targetLong / max(bounds.width, bounds.height))
            let renderSize = CGSize(width: bounds.width * scale, height: bounds.height * scale)

            let renderer = UIGraphicsImageRenderer(size: renderSize)
            let image = renderer.image { ctx in
                UIColor.white.setFill()
                ctx.fill(CGRect(origin: .zero, size: renderSize))
                ctx.cgContext.translateBy(x: 0, y: renderSize.height)
                ctx.cgContext.scaleBy(x: scale, y: -scale)
                pdfPage.draw(with: .mediaBox, to: ctx.cgContext)
            }

            let jpegData = image.jpegData(compressionQuality: 0.84)
            pages.append(
                NotePage(
                    title: "PDF Trang \(i + 1)",
                    template: .blank,
                    paperColor: .white,
                    orientation: orientation,
                    pdfImageData: jpegData
                )
            )
        }

        let name = url.deletingPathExtension().lastPathComponent
        let nb = Notebook(
            title: name.isEmpty ? "Tài liệu PDF" : name,
            folder: folder,
            coverId: "navy",
            defaultTemplate: .blank,
            defaultPaperColor: .white,
            defaultOrientation: pages.first?.orientation ?? .portrait,
            pages: pages
        )
        addNotebook(nb)
        return nb
    }

    // MARK: - Native PDF Export (UIGraphicsPDFRenderer -> Share to Drive / Messenger / AirDrop)

    func exportNotebookToPDF(_ notebook: Notebook) -> URL? {
        let safeName = notebook.title.replacingOccurrences(of: "/", with: "-")
        let outURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(safeName).pdf")

        let firstSize = notebook.pages.first?.orientation.size ?? PageOrientation.portrait.size
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: firstSize))

        do {
            try renderer.writePDF(to: outURL) { ctx in
                for page in notebook.pages {
                    let size = page.orientation.size
                    let rect = CGRect(origin: .zero, size: size)
                    ctx.beginPage(withBounds: rect, pageInfo: [:])

                    // 1. Background (PDF image or paper color)
                    if let pdfData = page.pdfImageData, let uiImg = UIImage(data: pdfData) {
                        uiImg.draw(in: rect)
                    } else {
                        UIColor(page.paperColor.backgroundColor).setFill()
                        ctx.fill(rect)
                    }

                    // 2. Native PencilKit Ink Layer at crisp 2x
                    if let drawing = try? PKDrawing(data: page.drawingData) {
                        let inkImg = drawing.image(from: rect, scale: 2.0)
                        inkImg.draw(in: rect)
                    }

                    // 3. Overlay Text / Math / Callout / Sticky / Table / Images
                    for el in page.elements {
                        let frame = CGRect(x: el.x, y: el.y, width: el.width, height: el.height)
                        if el.kind == .image, let data = el.imageData, let img = UIImage(data: data) {
                            img.draw(in: frame)
                        } else {
                            let path = UIBezierPath(roundedRect: frame, cornerRadius: el.cornerRadius)
                            UIColor(Color(hex: el.bgColorHex)).setFill()
                            path.fill()
                            UIColor(Color(hex: el.accentHex)).setStroke()
                            path.lineWidth = 2
                            path.stroke()

                            let display = el.title.isEmpty ? el.content : "\(el.title)\n\(el.content)"
                            let attrs: [NSAttributedString.Key: Any] = [
                                .font: UIFont.systemFont(ofSize: el.fontSize, weight: el.isBold ? .bold : .regular),
                                .foregroundColor: UIColor(Color(hex: el.textColorHex)),
                            ]
                            NSString(string: display).draw(in: frame.insetBy(dx: 12, dy: 10), withAttributes: attrs)
                        }
                    }
                }
            }
            return outURL
        } catch {
            return nil
        }
    }

    // MARK: - Welcome Sample Notebook

    static func createWelcomeNotebook() -> Notebook {
        let page1 = NotePage(
            title: "Chào mừng PNote Native",
            template: .dot,
            paperColor: .cream,
            orientation: .portrait,
            elements: [
                PageElement(
                    kind: .callout,
                    x: 48, y: 48, width: 698, height: 148,
                    title: "PNote Native (SwiftUI + Apple PencilKit 120Hz)",
                    content: "Viết tay mượt 100% chuẩn Apple PencilKit (~9ms, chống tì lòng bàn tay cấp phần cứng, hỗ trợ Bút máy / Bút bi / Bút cọ / Thước kẻ / Khoanh vùng Lasso) kết hợp với Rich Text, Công thức Toán, Bảng biểu & Khung Note bo cong!",
                    fontSize: 15,
                    textColorHex: "#1E293B",
                    bgColorHex: "#EFF6FF",
                    accentHex: "#3B82F6",
                    cornerRadius: 18,
                    highlighted: true,
                    calloutVariant: .info,
                    borderKind: .leftBar
                ),
                PageElement(
                    kind: .math,
                    x: 48, y: 220, width: 430, height: 112,
                    title: "Công thức nghiệm phương trình bậc 2",
                    content: "x = (-b ± √(b² - 4ac)) / 2a   ⇒   ∫₀^∞ e^(-x²) dx = √π / 2",
                    fontSize: 19,
                    isBold: true,
                    textColorHex: "#4C1D95",
                    bgColorHex: "#F5F3FF",
                    accentHex: "#8B5CF6",
                    cornerRadius: 16
                ),
                PageElement(
                    kind: .sticky,
                    x: 500, y: 220, width: 246, height: 155,
                    title: "Mẹo dùng Apple Pencil",
                    content: "Thanh bút Apple PencilKit nằm ngay dưới đáy màn hình. Bật nút 'Chỉ Pencil' góc trên để tì lòng bàn tay thoải mái 100%!",
                    fontSize: 14,
                    textColorHex: "#1E293B",
                    bgColorHex: "#FEF08A",
                    accentHex: "#EAB308",
                    cornerRadius: 12
                ),
                PageElement(
                    kind: .table,
                    x: 48, y: 398, width: 698, height: 180,
                    fontSize: 14,
                    tableRows: [
                        ["Tính năng", "GoodNotes 6", "PNote Native (iPadOS)"],
                        ["Cảm giác Apple Pencil", "Mượt 120Hz", "Mượt 120Hz (Apple PencilKit)"],
                        ["Gõ Text, Bảng & Khung Note", "Hạn chế", "Rich Text + Bảng + Callout bo cong"],
                        ["Nhập / Xuất PDF & Chia sẻ", "Trả phí hằng năm", "Apple PDFKit + Share Drive/Mess miễn phí"]
                    ],
                    tableHeaderHex: "#DBEAFE",
                    tableBorderHex: "#93C5FD"
                ),
            ]
        )

        return Notebook(
            title: "Khám phá PNote Native",
            folder: "Học tập",
            coverId: "ocean",
            defaultTemplate: .dot,
            defaultPaperColor: .cream,
            defaultOrientation: .portrait,
            starred: true,
            pages: [page1]
        )
    }
}
