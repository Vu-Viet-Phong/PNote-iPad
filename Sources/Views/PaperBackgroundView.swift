import SwiftUI

struct PaperBackgroundView: View {
    let template: PaperTemplate
    let paperColor: PaperColor
    let lineSpacing: Double
    let pdfImageData: Data?

    var body: some View {
        if let data = pdfImageData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.white)
        } else {
            Canvas { ctx, size in
                let rect = CGRect(origin: .zero, size: size)
                ctx.fill(Path(rect), with: .color(paperColor.backgroundColor))

                let line = paperColor.lineColor.opacity(0.75)
                let accent = paperColor.accentColor.opacity(0.8)
                let step = max(18, CGFloat(lineSpacing))

                switch template {
                case .blank:
                    break

                case .lined, .wideLined:
                    let s = template == .wideLined ? step * 1.35 : step
                    var y: CGFloat = 78
                    while y < size.height - 28 {
                        var p = Path()
                        p.move(to: CGPoint(x: 0, y: y))
                        p.addLine(to: CGPoint(x: size.width, y: y))
                        ctx.stroke(p, with: .color(line), lineWidth: 1)
                        y += s
                    }
                    var margin = Path()
                    margin.move(to: CGPoint(x: 74, y: 0))
                    margin.addLine(to: CGPoint(x: 74, y: size.height))
                    ctx.stroke(margin, with: .color(accent), lineWidth: 1.4)

                case .grid:
                    var x: CGFloat = step
                    while x < size.width {
                        var p = Path()
                        p.move(to: CGPoint(x: x, y: 0))
                        p.addLine(to: CGPoint(x: x, y: size.height))
                        ctx.stroke(p, with: .color(line), lineWidth: 0.9)
                        x += step
                    }
                    var y: CGFloat = step
                    while y < size.height {
                        var p = Path()
                        p.move(to: CGPoint(x: 0, y: y))
                        p.addLine(to: CGPoint(x: size.width, y: y))
                        ctx.stroke(p, with: .color(line), lineWidth: 0.9)
                        y += step
                    }

                case .dot:
                    var y: CGFloat = step / 2
                    while y < size.height {
                        var x: CGFloat = step / 2
                        while x < size.width {
                            let dotRect = CGRect(x: x - 1.3, y: y - 1.3, width: 2.6, height: 2.6)
                            ctx.fill(Path(ellipseIn: dotRect), with: .color(line))
                            x += step
                        }
                        y += step
                    }

                case .cornell:
                    let headerY: CGFloat = 120
                    let summaryY: CGFloat = size.height - 195
                    let cueX: CGFloat = size.width * 0.29
                    var y: CGFloat = headerY + step
                    while y < summaryY - 8 {
                        var p = Path()
                        p.move(to: CGPoint(x: cueX, y: y))
                        p.addLine(to: CGPoint(x: size.width - 26, y: y))
                        ctx.stroke(p, with: .color(line), lineWidth: 1)
                        y += step
                    }
                    var dividers = Path()
                    dividers.move(to: CGPoint(x: 24, y: headerY))
                    dividers.addLine(to: CGPoint(x: size.width - 24, y: headerY))
                    dividers.move(to: CGPoint(x: cueX, y: headerY))
                    dividers.addLine(to: CGPoint(x: cueX, y: summaryY))
                    dividers.move(to: CGPoint(x: 24, y: summaryY))
                    dividers.addLine(to: CGPoint(x: size.width - 24, y: summaryY))
                    ctx.stroke(dividers, with: .color(accent), lineWidth: 2)

                case .twoColumn, .threeColumn:
                    let cols = template == .twoColumn ? 2 : 3
                    let colW = (size.width - 56) / CGFloat(cols)
                    var y: CGFloat = 94
                    while y < size.height - 28 {
                        var p = Path()
                        p.move(to: CGPoint(x: 28, y: y))
                        p.addLine(to: CGPoint(x: size.width - 28, y: y))
                        ctx.stroke(p, with: .color(line), lineWidth: 1)
                        y += step
                    }
                    var header = Path()
                    header.move(to: CGPoint(x: 28, y: 68))
                    header.addLine(to: CGPoint(x: size.width - 28, y: 68))
                    for c in 1..<cols {
                        let x = 28 + colW * CGFloat(c)
                        header.move(to: CGPoint(x: x, y: 68))
                        header.addLine(to: CGPoint(x: x, y: size.height - 28))
                    }
                    ctx.stroke(header, with: .color(accent), lineWidth: 1.6)

                case .vocabSheet, .errorLog:
                    let pad: CGFloat = 30
                    let top: CGFloat = 76
                    let box = CGRect(x: pad, y: top, width: size.width - pad * 2, height: size.height - top - 32)
                    ctx.stroke(Path(roundedRect: box, cornerRadius: 10), with: .color(accent), lineWidth: 1.6)
                    let c1 = pad + box.width * 0.30
                    let c2 = pad + box.width * 0.58
                    var cols = Path()
                    cols.move(to: CGPoint(x: c1, y: top))
                    cols.addLine(to: CGPoint(x: c1, y: box.maxY))
                    cols.move(to: CGPoint(x: c2, y: top))
                    cols.addLine(to: CGPoint(x: c2, y: box.maxY))
                    ctx.stroke(cols, with: .color(accent), lineWidth: 1.3)
                    let rowStep: CGFloat = template == .errorLog ? 130 : max(34, step * 1.25)
                    var y = top + 40
                    while y < box.maxY - 10 {
                        var p = Path()
                        p.move(to: CGPoint(x: pad, y: y))
                        p.addLine(to: CGPoint(x: box.maxX, y: y))
                        ctx.stroke(p, with: .color(line), lineWidth: 1)
                        y += rowStep
                    }

                case .flashcardGrid, .weeklyPlanner:
                    let pad: CGFloat = 34
                    let top: CGFloat = 86
                    let gap: CGFloat = 14
                    let cw = (size.width - pad * 2 - gap) / 2
                    let ch = (size.height - top - pad - gap * 3) / 4
                    for idx in 0..<8 {
                        let col = CGFloat(idx % 2)
                        let row = CGFloat(idx / 2)
                        let r = CGRect(x: pad + col * (cw + gap), y: top + row * (ch + gap), width: cw, height: ch)
                        ctx.stroke(Path(roundedRect: r, cornerRadius: 12), with: .color(accent.opacity(0.75)), lineWidth: 1.4)
                    }

                case .dailyPlanner:
                    let pad: CGFloat = 34
                    let leftW = (size.width - pad * 2 - 16) * 0.54
                    let leftRect = CGRect(x: pad, y: 84, width: leftW, height: size.height - 118)
                    ctx.stroke(Path(roundedRect: leftRect, cornerRadius: 12), with: .color(line), lineWidth: 1.5)
                    let slotH = leftRect.height / 16
                    for i in 1..<16 {
                        let y = leftRect.minY + CGFloat(i) * slotH
                        var p = Path()
                        p.move(to: CGPoint(x: leftRect.minX, y: y))
                        p.addLine(to: CGPoint(x: leftRect.maxX, y: y))
                        ctx.stroke(p, with: .color(line), lineWidth: 1)
                    }
                    let rx = leftRect.maxX + 16
                    let rw = size.width - rx - pad
                    let top3 = CGRect(x: rx, y: 84, width: rw, height: 220)
                    let todo = CGRect(x: rx, y: 320, width: rw, height: 340)
                    let notes = CGRect(x: rx, y: 676, width: rw, height: size.height - 710)
                    ctx.stroke(Path(roundedRect: top3, cornerRadius: 12), with: .color(accent), lineWidth: 1.5)
                    ctx.stroke(Path(roundedRect: todo, cornerRadius: 12), with: .color(line), lineWidth: 1.5)
                    ctx.stroke(Path(roundedRect: notes, cornerRadius: 12), with: .color(line), lineWidth: 1.5)

                case .eisenhower:
                    let pad: CGFloat = 40
                    let top: CGFloat = 96
                    let gap: CGFloat = 16
                    let w = (size.width - pad * 2 - gap) / 2
                    let h = (size.height - top - pad - gap) / 2
                    let colors = [Color.red, Color.blue, Color.orange, Color.gray]
                    for i in 0..<4 {
                        let col = CGFloat(i % 2)
                        let row = CGFloat(i / 2)
                        let r = CGRect(x: pad + col * (w + gap), y: top + row * (h + gap), width: w, height: h)
                        ctx.stroke(Path(roundedRect: r, cornerRadius: 14), with: .color(colors[i].opacity(0.65)), lineWidth: 1.8)
                    }

                case .kanban:
                    let pad: CGFloat = 32
                    let top: CGFloat = 92
                    let gap: CGFloat = 14
                    let w = (size.width - pad * 2 - gap * 2) / 3
                    let h = size.height - top - 34
                    let colors = [Color.orange, Color.blue, Color.green]
                    for i in 0..<3 {
                        let r = CGRect(x: pad + CGFloat(i) * (w + gap), y: top, width: w, height: h)
                        ctx.stroke(Path(roundedRect: r, cornerRadius: 14), with: .color(colors[i].opacity(0.65)), lineWidth: 1.6)
                    }

                case .coordinate:
                    var x: CGFloat = step
                    while x < size.width {
                        var p = Path()
                        p.move(to: CGPoint(x: x, y: 0))
                        p.addLine(to: CGPoint(x: x, y: size.height))
                        ctx.stroke(p, with: .color(line), lineWidth: 0.8)
                        x += step
                    }
                    var y: CGFloat = step
                    while y < size.height {
                        var p = Path()
                        p.move(to: CGPoint(x: 0, y: y))
                        p.addLine(to: CGPoint(x: size.width, y: y))
                        ctx.stroke(p, with: .color(line), lineWidth: 0.8)
                        y += step
                    }
                    let cx = (size.width / 2 / step).rounded() * step
                    let cy = (size.height / 2 / step).rounded() * step
                    var axes = Path()
                    axes.move(to: CGPoint(x: 24, y: cy))
                    axes.addLine(to: CGPoint(x: size.width - 24, y: cy))
                    axes.move(to: CGPoint(x: cx, y: 24))
                    axes.addLine(to: CGPoint(x: cx, y: size.height - 24))
                    ctx.stroke(axes, with: .color(paperColor.isDark ? .white : .black), lineWidth: 2)

                case .hexGrid:
                    let r: CGFloat = max(18, step * 0.85)
                    let dx = r * 1.5
                    let dy = r * sqrt(3)
                    var col = 0
                    var cx: CGFloat = r
                    while cx < size.width + r {
                        var cy: CGFloat = col % 2 == 0 ? dy / 2 : dy
                        while cy < size.height + dy {
                            var hex = Path()
                            for i in 0..<6 {
                                let angle = CGFloat(i) * .pi / 3
                                let pt = CGPoint(x: cx + r * cos(angle), y: cy + r * sin(angle))
                                if i == 0 { hex.move(to: pt) } else { hex.addLine(to: pt) }
                            }
                            hex.closeSubpath()
                            ctx.stroke(hex, with: .color(line), lineWidth: 0.9)
                            cy += dy
                        }
                        cx += dx
                        col += 1
                    }

                case .music:
                    var sy: CGFloat = 92
                    while sy < size.height - 80 {
                        for l in 0..<5 {
                            let y = sy + CGFloat(l) * 10
                            var p = Path()
                            p.move(to: CGPoint(x: 44, y: y))
                            p.addLine(to: CGPoint(x: size.width - 44, y: y))
                            ctx.stroke(p, with: .color(line), lineWidth: 1.1)
                        }
                        sy += 92
                    }
                }
            }
        }
    }
}
