import CoreGraphics

/// 창 붙이기 계산. 좌표계는 상관없고 사각형끼리의 관계만 봄
public enum Snap {
    /// moving을 targets의 가장자리나 bounds(화면) 안쪽 가장자리에 맞추려면 얼마나 옮겨야 하는지
    public static func offset(for moving: CGRect, targets: [CGRect], bounds: [CGRect], threshold: CGFloat) -> CGSize {
        var bestX: CGFloat?
        var bestY: CGFloat?
        func consider(_ d: CGFloat, _ best: inout CGFloat?) {
            guard abs(d) <= threshold else { return }
            if best == nil || abs(d) < abs(best!) { best = d }
        }
        for t in targets {
            let vertical = moving.minY <= t.maxY + threshold && moving.maxY >= t.minY - threshold
            let horizontal = moving.minX <= t.maxX + threshold && moving.maxX >= t.minX - threshold
            if vertical {
                consider(t.maxX - moving.minX, &bestX)
                consider(t.minX - moving.maxX, &bestX)
                consider(t.minX - moving.minX, &bestX)
                consider(t.maxX - moving.maxX, &bestX)
            }
            if horizontal {
                consider(t.maxY - moving.minY, &bestY)
                consider(t.minY - moving.maxY, &bestY)
                consider(t.minY - moving.minY, &bestY)
                consider(t.maxY - moving.maxY, &bestY)
            }
        }
        for b in bounds {
            consider(b.minX - moving.minX, &bestX)
            consider(b.maxX - moving.maxX, &bestX)
            consider(b.minY - moving.minY, &bestY)
            consider(b.maxY - moving.maxY, &bestY)
        }
        return CGSize(width: bestX ?? 0, height: bestY ?? 0)
    }

    /// 두 사각형이 가장자리를 맞대고 있는지
    public static func touching(_ a: CGRect, _ b: CGRect, tolerance: CGFloat = 1) -> Bool {
        let overlapX = a.minX < b.maxX - tolerance && a.maxX > b.minX + tolerance
        let overlapY = a.minY < b.maxY - tolerance && a.maxY > b.minY + tolerance
        let sideBySide = (abs(a.maxX - b.minX) <= tolerance || abs(b.maxX - a.minX) <= tolerance) && overlapY
        let stacked = (abs(a.maxY - b.minY) <= tolerance || abs(b.maxY - a.minY) <= tolerance) && overlapX
        return sideBySide || stacked
    }

    /// start와 직접 또는 다른 창을 거쳐 붙어 있는 창들의 번호
    public static func connected(from start: Int, rects: [CGRect], tolerance: CGFloat = 1) -> Set<Int> {
        var found: Set<Int> = [start]
        var queue = [start]
        while let i = queue.popLast() {
            for j in rects.indices where !found.contains(j) && touching(rects[i], rects[j], tolerance: tolerance) {
                found.insert(j)
                queue.append(j)
            }
        }
        return found
    }
}
