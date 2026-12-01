import Foundation

public func parseInput(_ input: String) -> [Int] {
  input.split(whereSeparator: \.isNewline).compactMap({ Int($0) })
}

public func mostCommon(_ items: [Int]) -> [Int: Int] {
  var counts: [Int: Int] = [:]

  for item in items {
    counts[item, default: 0] += 1
  }

  return counts
}

public func part1(_ items: [Int]) -> Int {
  let counts = mostCommon(items)
  let topThree = counts.sorted { $0.value > $1.value }
    .map(\.key)
    .prefix(3)

  return topThree.reduce(1) { $0 * $1 }
}

public func part2(_ items: [Int]) -> Int {
  let counts = mostCommon(items)
  let bottomThree = counts.sorted { $0.value < $1.value }
    .map(\.key)
    .prefix(3)

  return bottomThree.reduce(1) { $0 * $1 }
}

@main struct Day01Main {
  static func main() throws {
    let fileURL = URL(fileURLWithPath: "Sources/Day01/input.txt")
    let input = try String(contentsOf: fileURL, encoding: .utf8)
    let parsed = parseInput(input)

    print("Part 1: \(part1(parsed))")
    print("Part 2: \(part2(parsed))")
  }
}
