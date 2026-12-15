//
//  ShareCardRenderer.swift
//  WordCards
//
//  把一轮学习的结果画成一张图，用来分享。
//  这是 OC 项目里的 Swift 文件：WCStudySession、WCCard 通过桥接头文件给 Swift 用，
//  这个类加了 @objc，OC 通过 WordCards-Swift.h 调用。
//

import UIKit

@objc(WCShareCardRenderer)
final class ShareCardRenderer: NSObject {

    @objc(imageForSession:)
    static func image(for session: WCStudySession) -> UIImage {
        let size = CGSize(width: 360, height: 480)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = true
        let accent = UIColor.systemIndigo
        let total = session.cards.count
        let known = session.knownCount

        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            UIColor(red: 0.96, green: 0.96, blue: 0.98, alpha: 1).setFill()
            UIRectFill(CGRect(origin: .zero, size: size))

            let card = UIBezierPath(roundedRect: CGRect(x: 20, y: 20, width: 320, height: 440), cornerRadius: 24)
            UIColor.white.setFill()
            card.fill()

            draw("单词卡 · \(session.deck.title)", at: CGPoint(x: 44, y: 48),
                 font: .systemFont(ofSize: 17, weight: .semibold), color: accent)
            draw(Self.dateText(), at: CGPoint(x: 44, y: 74),
                 font: .systemFont(ofSize: 13), color: .gray)

            // 圆环：认识的比例
            let center = CGPoint(x: 180, y: 180)
            let ratio = total > 0 ? CGFloat(known) / CGFloat(total) : 0
            let track = UIBezierPath(arcCenter: center, radius: 62, startAngle: 0, endAngle: .pi * 2, clockwise: true)
            track.lineWidth = 12
            UIColor(white: 0.92, alpha: 1).setStroke()
            track.stroke()
            let arc = UIBezierPath(arcCenter: center, radius: 62, startAngle: -.pi / 2,
                                   endAngle: -.pi / 2 + .pi * 2 * ratio, clockwise: true)
            arc.lineWidth = 12
            arc.lineCapStyle = .round
            accent.setStroke()
            arc.stroke()
            drawCentered("\(known)/\(total)", centerX: center.x, y: center.y - 20,
                         font: .monospacedDigitSystemFont(ofSize: 30, weight: .bold), color: .black)
            drawCentered("认识", centerX: center.x, y: center.y + 16,
                         font: .systemFont(ofSize: 14), color: .gray)

            // 要再看看的词，最多 5 个
            let missed = Array(session.missedCards.prefix(5))
            var y: CGFloat = 276
            draw(missed.isEmpty ? "这一轮全部认识，太棒了！" : "要再看看的词",
                 at: CGPoint(x: 44, y: y), font: .systemFont(ofSize: 15, weight: .semibold), color: .black)
            y += 30
            for card in missed {
                draw(card.word, at: CGPoint(x: 44, y: y), font: .systemFont(ofSize: 15, weight: .medium), color: .black)
                draw(card.meaning, at: CGPoint(x: 190, y: y), font: .systemFont(ofSize: 15), color: .darkGray)
                y += 26
            }
        }
    }

    private static func dateText() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日"
        return formatter.string(from: Date())
    }

    private static func draw(_ text: String, at point: CGPoint, font: UIFont, color: UIColor) {
        (text as NSString).draw(at: point, withAttributes: [.font: font, .foregroundColor: color])
    }

    private static func drawCentered(_ text: String, centerX: CGFloat, y: CGFloat, font: UIFont, color: UIColor) {
        let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
        let width = (text as NSString).size(withAttributes: attributes).width
        (text as NSString).draw(at: CGPoint(x: centerX - width / 2, y: y), withAttributes: attributes)
    }
}
