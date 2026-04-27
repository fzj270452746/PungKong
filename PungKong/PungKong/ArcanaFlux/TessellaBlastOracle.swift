import Foundation

enum TessellaBlastOracle {
    static func calcMinimalBursts(for codex: LatticeCodex) -> Int {
        let awakenList = Array(codex.awakenCells).sorted()
        if awakenList.isEmpty { return 0 }

        var ordinalMap: [Int: Int] = [:]
        awakenList.enumerated().forEach { ordinalMap[$0.element] = $0.offset }

        let targetMask: UInt64 = awakenList.indices.reduce(0) { partial, idx in
            partial | (UInt64(1) << UInt64(idx))
        }

        let candidates: [UInt64] = awakenList.compactMap { cell in
            coverageMask(centerCell: cell, codex: codex, ordinalMap: ordinalMap)
        }.sorted { $0.nonzeroBitCount > $1.nonzeroBitCount }

        var bestDepth = Int.max

        func delve(_ depth: Int, _ covered: UInt64, _ start: Int) {
            if depth >= bestDepth { return }
            if covered == targetMask {
                bestDepth = min(bestDepth, depth)
                return
            }
            if start >= candidates.count { return }

            let remainMask = targetMask & ~covered
            let remainBits = remainMask.nonzeroBitCount
            let upper = max(candidates[start].nonzeroBitCount, 1)
            let lowerBound = Int(ceil(Double(remainBits) / Double(upper)))
            if depth + lowerBound >= bestDepth { return }

            var idx = start
            while idx < candidates.count {
                let nextMask = covered | candidates[idx]
                if nextMask != covered {
                    delve(depth + 1, nextMask, idx + 1)
                }
                idx += 1
            }
        }

        delve(0, 0, 0)
        return bestDepth == Int.max ? awakenList.count : bestDepth
    }

    static func blastArea(around centerCell: Int, codex: LatticeCodex) -> Set<Int> {
        let x = centerCell % codex.spanX
        let y = centerCell / codex.spanX
        var flux: Set<Int> = []

        for ry in (y - 1)...(y + 1) {
            for rx in (x - 1)...(x + 1) where rx >= 0 && ry >= 0 && rx < codex.spanX && ry < codex.spanY {
                if codex.isAwaken(rx, ry) {
                    flux.insert(codex.glyphIndex(rx, ry))
                }
            }
        }
        return flux
    }

    private static func coverageMask(centerCell: Int, codex: LatticeCodex, ordinalMap: [Int: Int]) -> UInt64 {
        let blast = blastArea(around: centerCell, codex: codex)
        return blast.reduce(into: UInt64(0)) { partial, cell in
            if let ordinal = ordinalMap[cell] {
                partial |= (UInt64(1) << UInt64(ordinal))
            }
        }
    }
}
