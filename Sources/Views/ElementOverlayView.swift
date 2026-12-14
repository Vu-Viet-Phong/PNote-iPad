import SwiftUI

struct ElementOverlayView: View {
    @Binding var element: PageElement
    let isSelected: Bool
    let interactive: Bool
    let onSelect: () -> Void
    let onDelete: () -> Void
    let onDuplicate: () -> Void
    let onEditMath: () -> Void

    @State private var dragOffset: CGSize = .zero
    @State private var resizeOffset: CGSize = .zero
    @State private var showCustomizeSheet = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            contentView
                .frame(
                    width: max(80, element.width + resizeOffset.width),
                    height: max(44, element.height + resizeOffset.height)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: element.cornerRadius)
                        .stroke(isSelected && interactive ? Color.blue : Color.clear, lineWidth: 2)
                )

            // Floating Action Toolbar when selected
            if isSelected && interactive {
                HStack(spacing: 8) {
                    if element.kind == .math {
                        Button("Sửa fx", action: onEditMath)
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.purple.opacity(0.15))
                            .foregroundColor(.purple)
                            .cornerRadius(8)
                    } else {
                        Button {
                            showCustomizeSheet = true
                        } label: {
                            Label("Tùy chỉnh", systemImage: "slider.horizontal.3")
                                .font(.caption.bold())
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.12))
                        .foregroundColor(.blue)
                        .cornerRadius(8)
                    }

                    Button(action: onDuplicate) {
                        Image(systemName: "doc.on.doc")
                            .font(.caption.bold())
                            .foregroundColor(.primary)
                            .padding(6)
                    }

                    Button(action: onDelete) {
                        Image(systemName: "trash")
                            .font(.caption.bold())
                            .foregroundColor(.red)
                            .padding(6)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.ultraThinMaterial)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.12), radius: 6, y: 2)
                .offset(y: -44)

                // Corner Resize Handle
                Circle()
                    .fill(Color.blue)
                    .frame(width: 22, height: 22)
                    .overlay(Circle().stroke(Color.white, lineWidth: 2.5))
                    .shadow(radius: 3)
                    .offset(
                        x: max(80, element.width + resizeOffset.width) - 11,
                        y: max(44, element.height + resizeOffset.height) - 11
                    )
                    .gesture(
                        DragGesture()
                            .onChanged { val in
                                resizeOffset = val.translation
                            }
                            .onEnded { val in
                                element.width = max(80, element.width + val.translation.width)
                                element.height = max(44, element.height + val.translation.height)
                                resizeOffset = .zero
                            }
                    )
            }
        }
        .position(
            x: element.x + element.width / 2 + dragOffset.width,
            y: element.y + element.height / 2 + dragOffset.height
        )
        .allowsHitTesting(interactive)
        .onTapGesture {
            if interactive { onSelect() }
        }
        .gesture(
            interactive ? DragGesture()
                .onChanged { val in
                    onSelect()
                    dragOffset = val.translation
                }
                .onEnded { val in
                    element.x += val.translation.width
                    element.y += val.translation.height
                    dragOffset = .zero
                } : nil
        )
        .sheet(isPresented: $showCustomizeSheet) {
            ElementCustomizeSheet(element: $element)
        }
    }

    @ViewBuilder
    private var contentView: some View {
        switch element.kind {
        case .text:
            VStack(alignment: .leading, spacing: 4) {
                if !element.title.isEmpty {
                    Text(element.title)
                        .font(.system(size: element.fontSize + 3, weight: .bold))
                        .foregroundColor(Color(hex: element.textColorHex))
                }
                Text(element.content.isEmpty ? "Chạm 'Tùy chỉnh' để nhập nội dung..." : element.content)
                    .font(.system(size: element.fontSize, weight: element.isBold ? .bold : .regular))
                    .italic(element.isItalic)
                    .foregroundColor(Color(hex: element.textColorHex))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            .padding(12)
            .background(Color(hex: element.bgColorHex).opacity(0.92))
            .cornerRadius(element.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: element.cornerRadius)
                    .stroke(Color(hex: element.accentHex).opacity(0.35), lineWidth: 1.5)
            )

        case .math:
            VStack(spacing: 4) {
                if !element.title.isEmpty {
                    Text(element.title.uppercased())
                        .font(.caption2.bold())
                        .foregroundColor(Color(hex: element.accentHex))
                }
                Text(element.content)
                    .font(.system(size: element.fontSize, weight: .semibold, design: .serif))
                    .foregroundColor(Color(hex: element.textColorHex))
                    .multilineTextAlignment(.center)
            }
            .padding(12)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(hex: element.bgColorHex))
            .cornerRadius(element.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: element.cornerRadius)
                    .stroke(Color(hex: element.accentHex).opacity(0.6), lineWidth: 1.8)
            )

        case .callout:
            let accent = Color(hex: element.accentHex)
            let bg = Color(hex: element.bgColorHex)
            VStack(alignment: .leading, spacing: 0) {
                if element.borderKind == .ribbonTop {
                    HStack(spacing: 6) {
                        Text(element.calloutVariant.icon)
                        Text(element.title.isEmpty ? element.calloutVariant.label : element.title)
                            .font(.subheadline.bold())
                            .foregroundColor(.white)
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(accent)
                }

                VStack(alignment: .leading, spacing: 6) {
                    if element.borderKind != .ribbonTop {
                        HStack(spacing: 6) {
                            Text(element.calloutVariant.icon)
                            Text(element.title.isEmpty ? element.calloutVariant.label : element.title)
                                .font(.subheadline.bold())
                                .foregroundColor(accent)
                        }
                    }
                    Text(element.content)
                        .font(.system(size: element.fontSize))
                        .foregroundColor(Color(hex: element.textColorHex))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
                .padding(12)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(bg)
            .overlay(alignment: .leading) {
                if element.borderKind == .leftBar {
                    Rectangle().fill(accent).frame(width: 6)
                }
            }
            .cornerRadius(element.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: element.cornerRadius)
                    .stroke(
                        accent.opacity(element.borderKind == .leftBar ? 0.3 : 0.9),
                        style: StrokeStyle(
                            lineWidth: element.borderKind == .glow ? 2.5 : 1.8,
                            dash: element.borderKind == .dashed ? [7, 5] : []
                        )
                    )
            )
            .shadow(
                color: (element.highlighted || element.borderKind == .glow) ? accent.opacity(0.35) : .black.opacity(0.05),
                radius: (element.highlighted || element.borderKind == .glow) ? 14 : 4,
                y: 4
            )

        case .sticky:
            VStack(alignment: .leading, spacing: 6) {
                Text(element.title.isEmpty ? "Ghi chú nhanh" : element.title)
                    .font(.subheadline.bold())
                    .foregroundColor(Color(hex: "#1E293B"))
                Divider()
                Text(element.content)
                    .font(.system(size: element.fontSize))
                    .foregroundColor(Color(hex: "#334155"))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            .padding(14)
            .background(Color(hex: element.bgColorHex))
            .cornerRadius(element.cornerRadius)
            .shadow(color: .black.opacity(0.14), radius: 8, y: 4)

        case .table:
            VStack(spacing: 0) {
                ForEach(0..<element.tableRows.count, id: \.self) { rIdx in
                    HStack(spacing: 0) {
                        ForEach(0..<element.tableRows[rIdx].count, id: \.self) { cIdx in
                            Text(element.tableRows[rIdx][cIdx])
                                .font(.system(size: element.fontSize, weight: rIdx == 0 ? .bold : .regular))
                                .foregroundColor(Color(hex: "#1E293B"))
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                                .padding(8)
                                .background(rIdx == 0 ? Color(hex: element.tableHeaderHex) : (rIdx % 2 == 1 ? Color.white : Color(hex: "#F8FAFC")))
                                .border(Color(hex: element.tableBorderHex), width: 0.7)
                        }
                    }
                }
            }
            .cornerRadius(element.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: element.cornerRadius)
                    .stroke(Color(hex: element.tableBorderHex), lineWidth: 1.2)
            )

        case .image:
            if let data = element.imageData, let uiImage = UIImage(data: data) {
                if element.isPolaroid {
                    VStack(spacing: 6) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .clipped()
                            .cornerRadius(4)
                        Text(element.title.isEmpty ? "Hình minh họa" : element.title)
                            .font(.caption.italic())
                            .foregroundColor(.secondary)
                    }
                    .padding(10)
                    .padding(.bottom, 12)
                    .background(Color.white)
                    .cornerRadius(8)
                    .shadow(color: .black.opacity(0.16), radius: 10, y: 4)
                } else {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                        .cornerRadius(element.cornerRadius)
                        .shadow(color: .black.opacity(0.12), radius: 6, y: 3)
                }
            }
        }
    }
}

// MARK: - Rich Element Customization Sheet

struct ElementCustomizeSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var element: PageElement

    private let stickyPalette = ["#FEF08A", "#FECDD3", "#BAE6FD", "#BBF7D0", "#E9D5FF", "#FED7AA"]
    private let accentPalette = ["#3B82F6", "#8B5CF6", "#10B981", "#F59E0B", "#F43F5E", "#06B6D4", "#334155"]

    var body: some View {
        NavigationStack {
            Form {
                if element.kind != .table {
                    Section("Nội dung") {
                        TextField(element.kind == .image ? "Chú thích ảnh" : "Tiêu đề", text: $element.title)
                        if element.kind != .image {
                            TextEditor(text: $element.content)
                                .frame(minHeight: 110)
                        }
                    }
                }

                if element.kind == .callout {
                    Section("Mẫu Khung Note & Bo cong viền") {
                        Picker("Loại khung", selection: $element.calloutVariant) {
                            ForEach(CalloutVariant.allCases) { v in
                                Text("\(v.icon) \(v.label)").tag(v)
                            }
                        }
                        .onChange(of: element.calloutVariant) { newVal in
                            element.bgColorHex = newVal.bgHex
                            element.accentHex = newVal.accentHex
                            if element.title.isEmpty { element.title = newVal.label }
                        }

                        Picker("Kiểu viền", selection: $element.borderKind) {
                            ForEach(CalloutBorderKind.allCases) { bk in
                                Text(bk.title).tag(bk)
                            }
                        }

                        VStack(alignment: .leading) {
                            Text("Uốn cong góc viền: \(Int(element.cornerRadius))pt").font(.caption)
                            Slider(value: $element.cornerRadius, in: 0...32, step: 2)
                        }

                        Toggle("Làm nổi bật (Bóng phát sáng)", isOn: $element.highlighted)

                        HStack {
                            Text("Màu viền nổi")
                            Spacer()
                            ForEach(accentPalette, id: \.self) { hex in
                                Circle()
                                    .fill(Color(hex: hex))
                                    .frame(width: 24, height: 24)
                                    .overlay(Circle().stroke(Color.primary, lineWidth: element.accentHex == hex ? 2 : 0))
                                    .onTapGesture { element.accentHex = hex }
                            }
                        }
                    }
                }

                if element.kind == .sticky {
                    Section("Màu Giấy nhớ") {
                        HStack(spacing: 12) {
                            ForEach(stickyPalette, id: \.self) { hex in
                                Circle()
                                    .fill(Color(hex: hex))
                                    .frame(width: 30, height: 30)
                                    .overlay(Circle().stroke(Color.blue, lineWidth: element.bgColorHex == hex ? 2.5 : 0))
                                    .onTapGesture { element.bgColorHex = hex }
                            }
                        }
                    }
                }

                if element.kind == .table {
                    Section("Chỉnh sửa các ô trong Bảng") {
                        ForEach(0..<element.tableRows.count, id: \.self) { r in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(r == 0 ? "Hàng tiêu đề" : "Hàng \(r)")
                                    .font(.caption.bold())
                                    .foregroundColor(.secondary)
                                HStack {
                                    ForEach(0..<element.tableRows[r].count, id: \.self) { c in
                                        TextField("Ô \(c + 1)", text: $element.tableRows[r][c])
                                            .textFieldStyle(.roundedBorder)
                                    }
                                }
                            }
                        }
                        HStack {
                            Button("+ Thêm hàng") {
                                let cols = element.tableRows.first?.count ?? 3
                                element.tableRows.append(Array(repeating: "", count: cols))
                                element.height += 44
                            }
                            Spacer()
                            Button("+ Thêm cột") {
                                for i in element.tableRows.indices {
                                    element.tableRows[i].append(i == 0 ? "Cột mới" : "")
                                }
                                element.width += 120
                            }
                        }
                    }
                }

                if element.kind == .image {
                    Section("Kiểu khung ảnh") {
                        Toggle("Khung Polaroid kèm chú thích", isOn: $element.isPolaroid)
                        VStack(alignment: .leading) {
                            Text("Bo góc: \(Int(element.cornerRadius))pt").font(.caption)
                            Slider(value: $element.cornerRadius, in: 0...32, step: 2)
                        }
                    }
                }

                if element.kind == .text || element.kind == .callout || element.kind == .sticky {
                    Section("Chữ & Cỡ chữ") {
                        VStack(alignment: .leading) {
                            Text("Cỡ chữ: \(Int(element.fontSize))pt").font(.caption)
                            Slider(value: $element.fontSize, in: 12...36, step: 1)
                        }
                        Toggle("Chữ đậm", isOn: $element.isBold)
                        Toggle("Chữ nghiêng", isOn: $element.isItalic)
                    }
                }
            }
            .navigationTitle("Tùy chỉnh khối")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Xong") { dismiss() }.bold()
                }
            }
        }
    }
}
