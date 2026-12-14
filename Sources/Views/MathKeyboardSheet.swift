import SwiftUI

struct MathKeyboardSheet: View {
    @Environment(\.dismiss) private var dismiss

    @State var title: String
    @State var formula: String
    @State var fontSize: Double
    @State var textColorHex: String
    @State var bgColorHex: String
    @State var accentHex: String

    var onSave: (String, String, Double, String, String, String) -> Void

    private let symbolGroups: [(name: String, symbols: [(label: String, insert: String)])] = [
        ("Cơ bản", [
            ("x²", "²"), ("x³", "³"), ("xⁿ", "^n"), ("√x", "√(x)"),
            ("∛x", "∛(x)"), ("±", " ± "), ("×", " × "), ("÷", " ÷ "),
            ("≠", " ≠ "), ("≤", " ≤ "), ("≥", " ≥ "), ("≈", " ≈ "),
        ]),
        ("Giải tích", [
            ("∫", "∫ "), ("∫ₐᵇ", "∫ₐᵇ f(x)dx"), ("∑", "∑ "), ("∏", "∏ "),
            ("lim", "lim(x→∞) "), ("∂", "∂/∂x "), ("∞", "∞"), ("Δ", "Δ"),
            ("∇", "∇"), ("′", "′"), ("dx", " dx"), ("→", " → "),
        ]),
        ("Hy Lạp & Logic", [
            ("α", "α"), ("β", "β"), ("γ", "γ"), ("θ", "θ"),
            ("λ", "λ"), ("π", "π"), ("σ", "σ"), ("ω", "ω"),
            ("⇒", " ⇒ "), ("⇔", " ⇔ "), ("∀", "∀"), ("∃", "∃"),
            ("∈", " ∈ "), ("∉", " ∉ "), ("⊂", " ⊂ "), ("∪", " ∪ "),
            ("∩", " ∩ "), ("⊥", " ⊥ "), ("∥", " ∥ "), ("°", "°"),
        ]),
        ("Mẫu nhanh", [
            ("Bậc 2", "x = (-b ± √(b² - 4ac)) / 2a"),
            ("Pytago", "a² + b² = c²"),
            ("Euler", "e^(iπ) + 1 = 0"),
            ("Tích phân", "∫ₐᵇ f(x)dx = F(b) - F(a)"),
            ("Lượng giác", "sin²(x) + cos²(x) = 1"),
            ("Logarit", "logₐ(x·y) = logₐ(x) + logₐ(y)"),
        ]),
    ]

    private let cardThemes: [(name: String, text: String, bg: String, accent: String)] = [
        ("Tím Toán", "#4C1D95", "#F5F3FF", "#8B5CF6"),
        ("Xanh Dương", "#1D4ED8", "#EFF6FF", "#3B82F6"),
        ("Xanh Mint", "#047857", "#ECFDF5", "#10B981"),
        ("Vàng Kem", "#92400E", "#FFFBEB", "#F59E0B"),
        ("Hồng Pastel", "#9D174D", "#FFF1F2", "#EC4899"),
        ("Nền Tối", "#F8FAFC", "#1E293B", "#64748B"),
    ]

    @State private var selectedGroup = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Live Preview Card
                    VStack(spacing: 6) {
                        if !title.isEmpty {
                            Text(title.uppercased())
                                .font(.caption.bold())
                                .foregroundColor(Color(hex: accentHex))
                        }
                        Text(formula.isEmpty ? "Chạm phím bên dưới để nhập công thức..." : formula)
                            .font(.system(size: fontSize, weight: .semibold, design: .serif))
                            .foregroundColor(Color(hex: textColorHex))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, minHeight: 90)
                    .padding()
                    .background(Color(hex: bgColorHex))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color(hex: accentHex).opacity(0.65), lineWidth: 2)
                    )
                    .cornerRadius(16)

                    // Symbol Group Tabs
                    Picker("Nhóm ký hiệu", selection: $selectedGroup) {
                        ForEach(0..<symbolGroups.count, id: \.self) { idx in
                            Text(symbolGroups[idx].name).tag(idx)
                        }
                    }
                    .pickerStyle(.segmented)

                    // Touch Symbol Grid
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                        ForEach(symbolGroups[selectedGroup].symbols, id: \.label) { sym in
                            Button {
                                formula += sym.insert
                            } label: {
                                Text(sym.label)
                                    .font(.system(size: 15, weight: .semibold, design: .serif))
                                    .frame(maxWidth: .infinity, minHeight: 42)
                                    .background(Color(.secondarySystemBackground))
                                    .foregroundColor(.primary)
                                    .cornerRadius(10)
                            }
                        }
                    }

                    // Text fields
                    VStack(alignment: .leading, spacing: 10) {
                        TextField("Tên công thức (tùy chọn, VD: Định lý Pytago)", text: $title)
                            .textFieldStyle(.roundedBorder)

                        TextEditor(text: $formula)
                            .font(.system(size: 16, design: .monospaced))
                            .frame(height: 76)
                            .padding(6)
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(10)
                    }

                    // Size & Theme
                    HStack {
                        Text("Cỡ chữ: \(Int(fontSize))pt").font(.caption.bold())
                        Slider(value: $fontSize, in: 14...36, step: 1)
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(cardThemes, id: \.name) { theme in
                                Button {
                                    textColorHex = theme.text
                                    bgColorHex = theme.bg
                                    accentHex = theme.accent
                                } label: {
                                    HStack(spacing: 6) {
                                        Circle()
                                            .fill(Color(hex: theme.accent))
                                            .frame(width: 12, height: 12)
                                        Text(theme.name).font(.caption.bold())
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color(hex: theme.bg))
                                    .foregroundColor(Color(hex: theme.text))
                                    .cornerRadius(20)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(bgColorHex == theme.bg ? Color.blue : Color.gray.opacity(0.3), lineWidth: 1.5)
                                    )
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Gõ Công thức Toán (fx)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Hủy") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Chèn") {
                        onSave(title, formula, fontSize, textColorHex, bgColorHex, accentHex)
                        dismiss()
                    }
                    .bold()
                }
            }
        }
    }
}
