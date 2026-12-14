import SwiftUI
import UniformTypeIdentifiers

struct LibraryView: View {
    @EnvironmentObject var store: PNoteStore
    @State private var selectedFolder: String = "__all__"
    @State private var searchText: String = ""
    @State private var activeNotebook: Notebook? = nil

    @State private var showCreateNotebook = false
    @State private var showPdfImporter = false
    @State private var showAddFolderAlert = false
    @State private var newFolderName = ""

    private var filteredNotebooks: [Notebook] {
        store.notebooks.filter { nb in
            if selectedFolder == "__starred__" && !nb.starred { return false }
            if selectedFolder != "__all__" && selectedFolder != "__starred__" && nb.folder != selectedFolder {
                return false
            }
            if !searchText.isEmpty {
                return nb.title.localizedCaseInsensitiveContains(searchText)
                    || nb.folder.localizedCaseInsensitiveContains(searchText)
            }
            return true
        }
    }

    var body: some View {
        if let active = activeNotebook {
            EditorView(notebook: active) {
                activeNotebook = nil
            }
        } else {
            NavigationSplitView {
                List(selection: $selectedFolder) {
                    Section {
                        Label("Tất cả sổ tay (\(store.notebooks.count))", systemImage: "books.vertical")
                            .tag("__all__")
                        Label("Yêu thích", systemImage: "star.fill")
                            .foregroundColor(.orange)
                            .tag("__starred__")
                    }

                    Section {
                        ForEach(store.customFolders, id: \.self) { folder in
                            HStack {
                                Label(folder, systemImage: "folder.fill")
                                Spacer()
                                let count = store.notebooks.filter { $0.folder == folder }.count
                                if count > 0 {
                                    Text("\(count)").font(.caption).foregroundColor(.secondary)
                                }
                            }
                            .tag(folder)
                            .swipeActions {
                                Button(role: .destructive) {
                                    store.deleteFolder(folder)
                                    if selectedFolder == folder { selectedFolder = "__all__" }
                                } label: {
                                    Label("Xóa", systemImage: "trash")
                                }
                            }
                        }
                    } header: {
                        HStack {
                            Text("Thư mục")
                            Spacer()
                            Button {
                                newFolderName = ""
                                showAddFolderAlert = true
                            } label: {
                                Label("Tạo mới", systemImage: "folder.badge.plus")
                                    .font(.caption.bold())
                            }
                        }
                    }
                }
                .navigationTitle("PNote")
            } detail: {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 165, maximum: 210), spacing: 20)], spacing: 24) {
                        // Quick Add Card
                        Button {
                            showCreateNotebook = true
                        } label: {
                            VStack(spacing: 12) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 42))
                                    .foregroundColor(.blue)
                                Text("Tạo Sổ tay Mới")
                                    .font(.subheadline.bold())
                                    .foregroundColor(.primary)
                            }
                            .frame(maxWidth: .infinity)
                            .aspectRatio(0.75, contentMode: .fit)
                            .background(Color.blue.opacity(0.06))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .stroke(Color.blue.opacity(0.45), style: StrokeStyle(lineWidth: 2, dash: [7, 5]))
                            )
                            .cornerRadius(18)
                        }

                        // Notebooks
                        ForEach(filteredNotebooks) { nb in
                            let cover = CoverStyle.presets.first { $0.id == nb.coverId } ?? CoverStyle.presets[0]
                            VStack(alignment: .leading, spacing: 8) {
                                ZStack(alignment: .topTrailing) {
                                    LinearGradient(colors: cover.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                                        .overlay(alignment: .leading) {
                                            Rectangle().fill(Color.black.opacity(0.2)).frame(width: 12)
                                        }
                                        .overlay {
                                            VStack(alignment: .leading, spacing: 6) {
                                                Text(cover.badge)
                                                    .font(.system(size: 9, weight: .heavy))
                                                    .padding(.horizontal, 8)
                                                    .padding(.vertical, 3)
                                                    .background(Color.indigo.opacity(0.14))
                                                    .foregroundColor(.indigo)
                                                    .cornerRadius(20)
                                                Text(nb.title)
                                                    .font(.subheadline.bold())
                                                    .foregroundColor(Color(hex: "#1E293B"))
                                                    .lineLimit(2)
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .padding(12)
                                            .background(Color.white.opacity(0.92))
                                            .cornerRadius(12)
                                            .padding(.horizontal, 18)
                                        }
                                        .overlay(alignment: .bottomTrailing) {
                                            Text("\(nb.pages.count) trang")
                                                .font(.caption2.bold())
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(Color.black.opacity(0.35))
                                                .foregroundColor(.white)
                                                .cornerRadius(12)
                                                .padding(10)
                                        }
                                        .aspectRatio(0.75, contentMode: .fit)
                                        .cornerRadius(16)
                                        .shadow(color: .black.opacity(0.14), radius: 8, y: 4)

                                    Button {
                                        store.toggleStar(nb.id)
                                    } label: {
                                        Image(systemName: nb.starred ? "star.fill" : "star")
                                            .font(.caption.bold())
                                            .padding(7)
                                            .background(nb.starred ? Color.orange : Color.black.opacity(0.25))
                                            .foregroundColor(.white)
                                            .clipShape(Circle())
                                    }
                                    .padding(10)
                                }
                                .onTapGesture {
                                    activeNotebook = nb
                                }
                                .contextMenu {
                                    Button(role: .destructive) {
                                        store.deleteNotebook(nb.id)
                                    } label: {
                                        Label("Xóa sổ tay", systemImage: "trash")
                                    }
                                }

                                Text(nb.title)
                                    .font(.subheadline.bold())
                                    .lineLimit(1)
                                Text(nb.folder)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding(24)
                }
                .background(Color(hex: "#F3F5F9"))
                .navigationTitle(
                    selectedFolder == "__all__"
                        ? "Thư viện Sổ tay"
                        : selectedFolder == "__starred__"
                        ? "Sổ tay Yêu thích"
                        : selectedFolder
                )
                .searchable(text: $searchText, prompt: "Tìm sổ tay...")
                .toolbar {
                    ToolbarItemGroup(placement: .primaryAction) {
                        Button {
                            showPdfImporter = true
                        } label: {
                            Label("Nhập PDF", systemImage: "doc.fill.badge.plus")
                        }

                        Button {
                            showCreateNotebook = true
                        } label: {
                            Label("Tạo sổ mới", systemImage: "plus")
                        }
                    }
                }
            }
            .alert("Tạo thư mục mới", isPresented: $showAddFolderAlert) {
                TextField("Tên thư mục...", text: $newFolderName)
                Button("Hủy", role: .cancel) {}
                Button("Tạo") {
                    store.addFolder(newFolderName)
                    selectedFolder = newFolderName
                }
            }
            .fileImporter(
                isPresented: $showPdfImporter,
                allowedContentTypes: [.pdf],
                allowsMultipleSelection: false
            ) { result in
                if case .success(let urls) = result, let url = urls.first {
                    let targetFolder = (selectedFolder == "__all__" || selectedFolder == "__starred__")
                        ? "Học tập"
                        : selectedFolder
                    if let imported = store.importPDF(from: url, folder: targetFolder) {
                        activeNotebook = imported
                    }
                }
            }
            .sheet(isPresented: $showCreateNotebook) {
                CreateNotebookSheet(
                    folders: store.customFolders,
                    defaultFolder: (selectedFolder == "__all__" || selectedFolder == "__starred__") ? "Học tập" : selectedFolder
                ) { nb in
                    store.addNotebook(nb)
                    activeNotebook = nb
                }
            }
        }
    }
}

struct CreateNotebookSheet: View {
    @Environment(\.dismiss) private var dismiss
    let folders: [String]
    @State var title = "Sổ tay mới"
    @State var folder: String
    @State var coverId = CoverStyle.presets[0].id
    @State var template: PaperTemplate = .dot
    @State var paperColor: PaperColor = .cream
    @State var orientation: PageOrientation = .portrait
    let onCreate: (Notebook) -> Void

    init(folders: [String], defaultFolder: String, onCreate: @escaping (Notebook) -> Void) {
        self.folders = folders
        self._folder = State(initialValue: defaultFolder)
        self.onCreate = onCreate
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Thông tin sổ tay") {
                    TextField("Tên sổ tay", text: $title)
                    Picker("Thư mục", selection: $folder) {
                        ForEach(folders, id: \.self) { f in
                            Text(f).tag(f)
                        }
                    }
                }

                Section("Chọn bìa sổ") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(CoverStyle.presets) { c in
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(LinearGradient(colors: c.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                                    .frame(width: 58, height: 74)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(coverId == c.id ? Color.blue : Color.clear, lineWidth: 3)
                                    )
                                    .onTapGesture { coverId = c.id }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section("Giấy mặc định") {
                    Picker("Mẫu giấy", selection: $template) {
                        ForEach(PaperTemplate.allCases) { t in
                            Text(t.title).tag(t)
                        }
                    }
                    Picker("Màu giấy", selection: $paperColor) {
                        ForEach(PaperColor.allCases) { c in
                            Text(c.title).tag(c)
                        }
                    }
                    Picker("Khổ giấy", selection: $orientation) {
                        Text("Dọc (A4)").tag(PageOrientation.portrait)
                        Text("Ngang (iPad)").tag(PageOrientation.landscape)
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Tạo Sổ tay Mới")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Hủy") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Tạo") {
                        let firstPage = NotePage(
                            title: "Trang 1",
                            template: template,
                            paperColor: paperColor,
                            orientation: orientation
                        )
                        let nb = Notebook(
                            title: title.trimmingCharacters(in: .whitespaces).isEmpty ? "Sổ tay mới" : title,
                            folder: folder,
                            coverId: coverId,
                            defaultTemplate: template,
                            defaultPaperColor: paperColor,
                            defaultOrientation: orientation,
                            pages: [firstPage]
                        )
                        onCreate(nb)
                        dismiss()
                    }
                    .bold()
                }
            }
        }
    }
}
