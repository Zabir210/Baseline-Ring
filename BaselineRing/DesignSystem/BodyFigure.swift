import SwiftUI
import BaselineCore

// MARK: - Body figure

/// Decorative figure for the Body Brief card. Fixed mint-on-forest colors in both modes.
struct BodyFigure: View {
    var tint: Color = Theme.mint

    var body: some View {
        ZStack {
            Ellipse()
                .fill(tint.opacity(0.23))
                .frame(width: 62, height: 12)
                .blur(radius: 8)
                .frame(maxHeight: .infinity, alignment: .bottom)
            BodySilhouette()
                .fill(.linearGradient(colors: [tint.opacity(0.29), .black.opacity(0.62), tint.opacity(0.19)],
                                      startPoint: .topLeading, endPoint: .bottomTrailing))
            BodySilhouette()
                .stroke(tint.opacity(0.55), lineWidth: 3)
                .blur(radius: 4)
            BodySilhouette()
                .stroke(tint.opacity(0.91), lineWidth: 1.05)
            BodyContours()
                .stroke(tint.opacity(0.30), style: StrokeStyle(lineWidth: 0.65, lineCap: .round))
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

struct ContourMark: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for index in 0..<6 {
            let offset = CGFloat(index) * 12
            path.addEllipse(in: CGRect(
                x: rect.minX + offset,
                y: rect.minY - 68 + offset * 0.73,
                width: 206 - offset,
                height: 166 - offset * 0.64
            ))
        }
        return path
    }
}

/// Decorative vector illustration. It does not represent the wearer's anatomy or sensor locations.
struct BodySilhouette: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width / 100, rect.height / 200)
        let transform = CGAffineTransform(a: scale, b: 0, c: 0, d: scale,
            tx: rect.midX - 50 * scale, ty: rect.midY - 100 * scale)
        var body = Path()
        body.move(to: CGPoint(x: 50, y: 4))
        body.addQuadCurve(to: CGPoint(x: 62, y: 17), control: CGPoint(x: 62, y: 4))
        body.addQuadCurve(to: CGPoint(x: 58, y: 32), control: CGPoint(x: 63, y: 27))
        body.addQuadCurve(to: CGPoint(x: 66, y: 40), control: CGPoint(x: 58, y: 37))
        body.addQuadCurve(to: CGPoint(x: 78, y: 52), control: CGPoint(x: 76, y: 41))
        body.addQuadCurve(to: CGPoint(x: 82, y: 75), control: CGPoint(x: 82, y: 62))
        body.addQuadCurve(to: CGPoint(x: 88, y: 96), control: CGPoint(x: 87, y: 86))
        body.addQuadCurve(to: CGPoint(x: 89, y: 109), control: CGPoint(x: 93, y: 105))
        body.addQuadCurve(to: CGPoint(x: 83, y: 103), control: CGPoint(x: 86, y: 113))
        body.addQuadCurve(to: CGPoint(x: 76, y: 89), control: CGPoint(x: 77, y: 99))
        body.addLine(to: CGPoint(x: 71, y: 68))
        body.addQuadCurve(to: CGPoint(x: 65, y: 87), control: CGPoint(x: 64, y: 78))
        body.addQuadCurve(to: CGPoint(x: 69, y: 105), control: CGPoint(x: 70, y: 95))
        body.addQuadCurve(to: CGPoint(x: 65, y: 142), control: CGPoint(x: 68, y: 127))
        body.addQuadCurve(to: CGPoint(x: 66, y: 163), control: CGPoint(x: 67, y: 151))
        body.addLine(to: CGPoint(x: 62, y: 187))
        body.addQuadCurve(to: CGPoint(x: 64, y: 195), control: CGPoint(x: 63, y: 191))
        body.addQuadCurve(to: CGPoint(x: 54, y: 196), control: CGPoint(x: 64, y: 199))
        body.addQuadCurve(to: CGPoint(x: 54, y: 178), control: CGPoint(x: 52, y: 194))
        body.addLine(to: CGPoint(x: 53, y: 149))
        body.addQuadCurve(to: CGPoint(x: 51, y: 120), control: CGPoint(x: 51, y: 132))
        body.addQuadCurve(to: CGPoint(x: 49, y: 120), control: CGPoint(x: 50, y: 117))
        body.addQuadCurve(to: CGPoint(x: 47, y: 149), control: CGPoint(x: 49, y: 132))
        body.addLine(to: CGPoint(x: 46, y: 178))
        body.addQuadCurve(to: CGPoint(x: 46, y: 196), control: CGPoint(x: 48, y: 194))
        body.addQuadCurve(to: CGPoint(x: 36, y: 195), control: CGPoint(x: 36, y: 199))
        body.addQuadCurve(to: CGPoint(x: 38, y: 187), control: CGPoint(x: 37, y: 191))
        body.addLine(to: CGPoint(x: 34, y: 163))
        body.addQuadCurve(to: CGPoint(x: 35, y: 142), control: CGPoint(x: 33, y: 151))
        body.addQuadCurve(to: CGPoint(x: 31, y: 105), control: CGPoint(x: 32, y: 127))
        body.addQuadCurve(to: CGPoint(x: 35, y: 87), control: CGPoint(x: 30, y: 95))
        body.addQuadCurve(to: CGPoint(x: 29, y: 68), control: CGPoint(x: 36, y: 78))
        body.addLine(to: CGPoint(x: 24, y: 89))
        body.addQuadCurve(to: CGPoint(x: 17, y: 103), control: CGPoint(x: 23, y: 99))
        body.addQuadCurve(to: CGPoint(x: 11, y: 109), control: CGPoint(x: 14, y: 113))
        body.addQuadCurve(to: CGPoint(x: 12, y: 96), control: CGPoint(x: 7, y: 105))
        body.addQuadCurve(to: CGPoint(x: 18, y: 75), control: CGPoint(x: 13, y: 86))
        body.addQuadCurve(to: CGPoint(x: 22, y: 52), control: CGPoint(x: 18, y: 62))
        body.addQuadCurve(to: CGPoint(x: 34, y: 40), control: CGPoint(x: 24, y: 41))
        body.addQuadCurve(to: CGPoint(x: 42, y: 32), control: CGPoint(x: 42, y: 37))
        body.addQuadCurve(to: CGPoint(x: 38, y: 17), control: CGPoint(x: 37, y: 27))
        body.addQuadCurve(to: CGPoint(x: 50, y: 4), control: CGPoint(x: 38, y: 4))
        body.closeSubpath()
        return body.applying(transform)
    }
}

struct BodyContours: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width / 100, rect.height / 200)
        let transform = CGAffineTransform(a: scale, b: 0, c: 0, d: scale,
            tx: rect.midX - 50 * scale, ty: rect.midY - 100 * scale)
        var shape = Path()
        shape.move(to: CGPoint(x: 40, y: 26))
        shape.addQuadCurve(to: CGPoint(x: 60, y: 26), control: CGPoint(x: 50, y: 43))
        shape.move(to: CGPoint(x: 28, y: 49))
        shape.addQuadCurve(to: CGPoint(x: 50, y: 51), control: CGPoint(x: 39, y: 46))
        shape.addQuadCurve(to: CGPoint(x: 72, y: 49), control: CGPoint(x: 61, y: 46))
        shape.move(to: CGPoint(x: 35, y: 86))
        shape.addQuadCurve(to: CGPoint(x: 65, y: 86), control: CGPoint(x: 50, y: 97))
        shape.move(to: CGPoint(x: 50, y: 55))
        shape.addLine(to: CGPoint(x: 50, y: 85))
        shape.move(to: CGPoint(x: 38, y: 144))
        shape.addQuadCurve(to: CGPoint(x: 39, y: 180), control: CGPoint(x: 44, y: 162))
        shape.move(to: CGPoint(x: 62, y: 144))
        shape.addQuadCurve(to: CGPoint(x: 61, y: 180), control: CGPoint(x: 56, y: 162))
        return shape.applying(transform)
    }
}
