import SwiftUI
import PhotosUI

struct EditorView: View {
    @EnvironmentObject var store: PNoteStore
    @State var notebook: Notebook
    let onClose: () -> Void

    @State private var pageIndex: Int = 0
    @State private var isDrawMode: Bool = true
    @State private var showSidebar: Bool = true
    @State private var selectedElementId: UUID? = nil

    @State private var showTemplateSheet = false
    @State private var showMathSheet = false
    @State private var editingMathElementId: UUID? = nil
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var exportedPdfURL: URL? = nil
    @State private var showShareSheet = false

    private var safeIndex: Int {
        min(max(0, pageIndex), max(0, notebook.pages.count - 1))
    }

    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Compact GoodNotes-Style iPad Top Bar
            HStack(spacing: 10) {
                Button {
                    store.updateNotebook(notebook)
                    store.saveImmediately()
                    onClose()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .padding(8)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(10)
                }

                Button {
                    withAnimation { showSidebar.toggle() }
                } label: {
                    Image(systemName: "sidebar.left")
                        .padding(8)
                        .background(showSidebar ? Color.blue.opacity(0.15) : Color(.secondarySystemBackground))
                        .foregroundColor(showSidebar ? .blue : .primary)
                        .cornerRadius(10)
                }

                Text(notebook.title)
                    .font(.headline)
                    .lineLimit(1)
                    .frame(maxWidth: 160, alignment: .leading)

                Spacer()

                // Page Navigator
                HStack(spacing: 6) {
                    Button {
                        if safeIndex > 0 { pageIndex = safeIndex - 1 }
                    } label: {
                        Image(systemName: "chevron.left").padding(6)
                    }
                    .disabled(safeIndex == 0)

                    Text("\(safeIndex + 1)/\(notebook.pages.count)")
                        .font(.caption.bold().monospacedDigit())

                    Button {
                        if safeIndex < notebook.pages.count - 1 { pageIndex = safeIndex + 1 }
                    } label: {
                        Image(systemName: "chevron.right").padding(6)
                    }
                    .disabled(safeIndex >= notebook.pages.count - 1)

                    Button(action: addNewPage) {
                        Image(systemName: "doc.badge.plus")
                            .padding(6)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)

                Spacer()

                // Mode Switch: Apple PencilKit 120Hz vs Edit Overlays
                HStack(spacing: 4) {
                    Button {
                        isDrawMode = true
                        selectedElementId = nil
                    } label: {
                        Image(systemName: "pencil.tip")
                            .padding(8)
                            .background(isDrawMode ? Color.blue : Color.clear)
                            .foregroundColor(isDrawMode ? .white : .primary)
                            .cornerRadius(9)
                    }
                    .help("Chế độ viết Apple PencilKit 120Hz")

                    Button {
                        isDrawMode = false
                    } label: {
                        Image(systemName: "cursorarrow.click.2")
                            .padding(8)
                            .background(!isDrawMode ? Color.blue : Color.clear)
                            .foregroundColor(!isDrawMode ? .white : .primary)
                            .cornerRadius(9)
                    }
                    .help("Chế độ chọn & kéo khối Text/Toán/Bảng")
                }
                .padding(3)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)

                // Hardware Palm Rejection Toggle
                Button {
                    store.pencilOnlyMode.toggle()
                } label: {
                    Image(systemName: store.pencilOnlyMode ? "hand.raised.slash.fill" : "hand.raised")
                        .padding(8)
                        .background(store.pencilOnlyMode ? Color.green.opacity(0.2) : Color(.secondarySystemBackground))
                        .foregroundColor(store.pencilOnlyMode ? .green : .secondary)
                        .cornerRadius(10)
                }
                .help("Chỉ nhận Apple Pencil (Chống tì lòng bàn tay phần cứng)")

                // Insert Rich Elements Menu
                Menu {
                    Button { insertText() } label: { Label("Khung Rich Text", systemImage: "textformat") }
                    Button {
                        editingMathElementId = nil
                        showMathSheet = true
                    } label: { Label("Công thức Toán (fx)", systemImage: "function") }
                    Button { insertCallout() } label: { Label("Khung Note bo cong", systemImage: "text.bubble") }
                    Button { insertSticky() } label: { Label("Giấy nhớ Sticky Note", systemImage: "note.text") }
                    Button { insertTable() } label: { Label("Bảng biểu 3×3", systemImage: "tablecells") }
                } label: {
                    Image(systemName: "plus.square.on.square")
                        .padding(8)
                        .background(Color.indigo.opacity(0.14))
                        .foregroundColor(.indigo)
                        .cornerRadius(10)
                }

                // Native iPad Photos Picker
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    Image(systemName: "photo.badge.plus")
                        .padding(8)
                        .background(Color(.secondarySystemBackground))
                        .foregroundColor(.primary)
                        .cornerRadius(10)
                }
                .onChange(of: selectedPhotoItem) { newItem in
                    guard let newItem else { return }
                    Task {
                        if let data = try? await newItem.loadTransferable(type: Data.self) {
                            insertImage(data: data)
                        }
                        selectedPhotoItem = nil
                    }
                }

                // Paper Template Sheet
                Button {
                    showTemplateSheet = true
                } label: {
                    Image(systemName: "doc.plaintext")
                        .padding(8)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(10)
                }

                // Export PDF & Native iPadOS Share Sheet (Drive / Messenger / Zalo / AirDrop)
                Button {
                    store.updateNotebook(notebook)
                    if let url = store.exportNotebookToPDF(notebook) {
                        exportedPdfURL = url
                        showShareSheet = true
                    }
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .padding(8)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.systemBackground))
            .overlay(Divider(), alignment: .bottom)

            // MARK: - Main Workspace (Page Sidebar + Crisp A4 Sheet with PencilKit)
            HStack(spacing: 0) {
                if showSidebar {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(notebook.pages.indices, id: \.self) { idx in
                                let pg = notebook.pages[idx]
                                VStack(spacing: 4) {
                                    PaperBackgroundView(
                                        template: pg.template,
                                        paperColor: pg.paperColor,
                                        lineSpacing: pg.lineSpacing,
                                        pdfImageData: pg.pdfImageData
                                    )
                                    .aspectRatio(pg.orientation == .portrait ? 0.707 : 1.414, contentMode: .fit)
                                    .cornerRadius(8)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(idx == safeIndex ? Color.blue : Color.gray.opacity(0.25), lineWidth: idx == safeIndex ? 2.5 : 1)
                                    )

                                    HStack {
                                        Text("Trang \(idx + 1)")
                                            .font(.caption2.bold())
                                            .foregroundColor(idx == safeIndex ? .blue : .secondary)
                                        Spacer()
                                        if notebook.pages.count > 1 {
                                            Button {
                                                notebook.pages.remove(at: idx)
                                                pageIndex = min(safeIndex, notebook.pages.count - 1)
                                                store.updateNotebook(notebook)
                                            } label: {
                                                Image(systemName: "trash").font(.caption2).foregroundColor(.red)
                                            }
                                        }
                                    }
                                }
                                .padding(6)
                                .background(idx == safeIndex ? Color.blue.opacity(0.08) : Color.clear)
                                .cornerRadius(12)
                                .onTapGesture {
                                    pageIndex = idx
                                    selectedElementId = nil
                                }
                            }
                        }
                        .padding(10)
                    }
                    .frame(width: 148)
                    .background(Color(.secondarySystemBackground))
                    .overlay(Divider(), alignment: .trailing)
                }

                // Canvas Viewport
                if notebook.pages.indices.contains(safeIndex) {
                    let pageSize = notebook.pages[safeIndex].orientation.size
                    ScrollView([.horizontal, .vertical]) {
                        ZStack {
                            // Layer 1: Vector Paper Background or Apple PDFKit Page
                            PaperBackgroundView(
                                template: notebook.pages[safeIndex].template,
                                paperColor: notebook.pages[safeIndex].paperColor,
                                lineSpacing: notebook.pages[safeIndex].lineSpacing,
                                pdfImageData: notebook.pages[safeIndex].pdfImageData
                            )

                            // Layer 2: Rich Overlay Elements
                            ForEach($notebook.pages[safeIndex].elements) { $el in
                                ElementOverlayView(
                                    element: $el,
                                    isSelected: selectedElementId == el.id,
                                    interactive: !isDrawMode,
                                    onSelect: { selectedElementId = el.id },
                                    onDelete: {
                                        notebook.pages[safeIndex].elements.removeAll { $0.id == el.id }
                                        selectedElementId = nil
                                        store.updateNotebook(notebook)
                                    },
                                    onDuplicate: {
                                        var copy = el
                                        copy.id = UUID()
                                        copy.x += 24
                                        copy.y += 24
                                        notebook.pages[safeIndex].elements.append(copy)
                                        selectedElementId = copy.id
                                        store.updateNotebook(notebook)
                                    },
                                    onEditMath: {
                                        editingMathElementId = el.id
                                        showMathSheet = true
                                    }
                                )
                            }

                            // Layer 3: True Native Apple PencilKit 120Hz Canvas
                            PencilCanvasView(
                                pageId: notebook.pages[safeIndex].id,
                                drawingData: $notebook.pages[safeIndex].drawingData,
                                pencilOnly: store.pencilOnlyMode,
                                isDrawingEnabled: isDrawMode,
                                showToolPicker: store.showToolPicker
                            )
                        }
                        .frame(width: pageSize.width, height: pageSize.height)
                        .clipped()
                        .shadow(color: .black.opacity(0.14), radius: 14, y: 6)
                        .padding(36)
                        .onTapGesture {
                            if !isDrawMode { selectedElementId = nil }
                        }
                    }
                    .background(Color(hex: "#E5E9F0"))
                }
            }
        }
        .onChange(of: notebook) { updated in
            store.updateNotebook(updated)
        }
        .sheet(isPresented: $showTemplateSheet) {
            TemplatePickerSheet(page: $notebook.pages[safeIndex])
        }
        .sheet(isPresented: $showMathSheet) {
            let existing = editingMathElementId.flatMap { id in
                notebook.pages[safeIndex].elements.first { $0.id == id }
            }
            MathKeyboardSheet(
                title: existing?.title ?? "",
                formula: existing?.content ?? "x = (-b ± √(b² - 4ac)) / 2a",
                fontSize: existing?.fontSize ?? 20,
                textColorHex: existing?.textColorHex ?? "#4C1D95",
                bgColorHex: existing?.bgColorHex ?? "#F5F3FF",
                accentHex: existing?.accentHex ?? "#8B5CF6"
            ) { title, formula, size, textHex, bgHex, accentHex in
                if let editId = editingMathElementId,
                   let idx = notebook.pages[safeIndex].elements.firstIndex(where: { $0.id == editId }) {
                    notebook.pages[safeIndex].elements[idx].title = title
                    notebook.pages[safeIndex].elements[idx].content = formula
                    notebook.pages[safeIndex].elements[idx].fontSize = size
                    notebook.pages[safeIndex].elements[idx].textColorHex = textHex
                    notebook.pages[safeIndex].elements[idx].bgColorHex = bgHex
                    notebook.pages[safeIndex].elements[idx].accentHex = accentHex
                } else {
                    let el = PageElement(
                        kind: .math,
                        x: 80, y: 180, width: 420, height: 112,
                        title: title,
                        content: formula,
                        fontSize: size,
                        isBold: true,
                        textColorHex: textHex,
                        bgColorHex: bgHex,
                        accentHex: accentHex,
                        cornerRadius: 16
                    )
                    notebook.pages[safeIndex].elements.append(el)
                    selectedElementId = el.id
                    isDrawMode = false
                }
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let url = exportedPdfURL {
                ActivityShareSheet(items: [url])
            }
        }
    }

    // MARK: - Insert Helpers

    private func addNewPage() {
        let cur = notebook.pages[safeIndex]
        let newPage = NotePage(
            title: "Trang \(notebook.pages.count + 1)",
            template: cur.template,
            paperColor: cur.paperColor,
            orientation: cur.orientation,
            lineSpacing: cur.lineSpacing
        )
        notebook.pages.insert(newPage, at: safeIndex + 1)
        pageIndex = safeIndex + 1
    }

    private func insertText() {
        let el = PageElement(
            kind: .text,
            x: 80, y: 140, width: 380, height: 120,
            title: "Tiêu đề ghi chú",
            content: "Chạm 'Tùy chỉnh' để nhập nội dung, đổi cỡ chữ & màu sắc...",
            fontSize: 16,
            bgColorHex: "#FFFFFF",
            accentHex: "#3B82F6"
        )
        notebook.pages[safeIndex].elements.append(el)
        selectedElementId = el.id
        isDrawMode = false
    }

    private func insertCallout() {
        let el = PageElement(
            kind: .callout,
            x: 70, y: 160, width: 480, height: 130,
            title: "Định nghĩa quan trọng",
            content: "Chạm 'Tùy chỉnh' để đổi loại khung, bo cong viền (0–32pt) và bật hiệu ứng nổi khối sáng!",
            fontSize: 15,
            bgColorHex: CalloutVariant.info.bgHex,
            accentHex: CalloutVariant.info.accentHex,
            cornerRadius: 18,
            highlighted: true,
            calloutVariant: .info,
            borderKind: .leftBar
        )
        notebook.pages[safeIndex].elements.append(el)
        selectedElementId = el.id
        isDrawMode = false
    }

    private func insertSticky() {
        let el = PageElement(
            kind: .sticky,
            x: 460, y: 150, width: 230, height: 170,
            title: "Ghi chú nhanh",
            content: "Chạm 'Tùy chỉnh' để viết ghi chú và đổi 6 màu pastel!",
            fontSize: 14,
            bgColorHex: "#FEF08A",
            accentHex: "#EAB308",
            cornerRadius: 12
        )
        notebook.pages[safeIndex].elements.append(el)
        selectedElementId = el.id
        isDrawMode = false
    }

    private func insertTable() {
        let el = PageElement(
            kind: .table,
            x: 64, y: 200, width: 580, height: 170,
            fontSize: 14,
            tableRows: [
                ["Khái niệm", "Mô tả chi tiết", "Ví dụ"],
                ["Mục 1", "Chạm Tùy chỉnh để nhập dữ liệu", "Ví dụ 1"],
                ["Mục 2", "Thêm hàng/cột thoải mái", "Ví dụ 2"],
            ],
            tableHeaderHex: "#DBEAFE",
            tableBorderHex: "#93C5FD"
        )
        notebook.pages[safeIndex].elements.append(el)
        selectedElementId = el.id
        isDrawMode = false
    }

    private func insertImage(data: Data) {
        let el = PageElement(
            kind: .image,
            x: 120, y: 160, width: 280, height: 240,
            title: "Hình minh họa",
            imageData: data,
            isPolaroid: true
        )
        notebook.pages[safeIndex].elements.append(el)
        selectedElementId = el.id
        isDrawMode = false
    }
}

// MARK: - Paper Template & Color Picker Sheet

struct TemplatePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var page: NotePage

    var body: some View {
        NavigationStack {
            Form {
                Section("Màu giấy (10 tông)") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(PaperColor.allCases) { pc in
                                VStack(spacing: 4) {
                                    Circle()
                                        .fill(pc.backgroundColor)
                                        .frame(width: 34, height: 34)
                                        .overlay(
                                            Circle().stroke(page.paperColor == pc ? Color.blue : Color.gray.opacity(0.35), lineWidth: page.paperColor == pc ? 3 : 1)
                                        )
                                    Text(pc.title).font(.caption2)
                                }
                                .onTapGesture { page.paperColor = pc }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section("Khổ giấy & Khoảng cách dòng") {
                    Picker("Khổ giấy", selection: $page.orientation) {
                        Text("Dọc (A4)").tag(PageOrientation.portrait)
                        Text("Ngang (iPad)").tag(PageOrientation.landscape)
                    }
                    .pickerStyle(.segmented)

                    VStack(alignment: .leading) {
                        Text("Khoảng cách dòng/ô: \(Int(page.lineSpacing))pt").font(.caption)
                        Slider(value: $page.lineSpacing, in: 18...42, step: 2)
                    }
                }

                Section("Mẫu giấy nền (\(PaperTemplate.allCases.count) loại)") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 120))], spacing: 10) {
                        ForEach(PaperTemplate.allCases) { tpl in
                            VStack(spacing: 6) {
                                PaperBackgroundView(
                                    template: tpl,
                                    paperColor: page.paperColor,
                                    lineSpacing: 26,
                                    pdfImageData: nil
                                )
                                .frame(height: 82)
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(page.template == tpl ? Color.blue : Color.gray.opacity(0.3), lineWidth: page.template == tpl ? 2.5 : 1)
                                )
                                Text(tpl.title).font(.caption.bold()).lineLimit(1)
                            }
                            .onTapGesture { page.template = tpl }
                        }
                    }
                    .padding(.vertical, 6)
                }
            }
            .navigationTitle("Mẫu trang & Màu giấy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Xong") { dismiss() }.bold()
                }
            }
        }
    }
}

// MARK: - Native iPadOS Share Sheet (Google Drive, Messenger, Zalo, AirDrop, Files)

struct ActivityShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
