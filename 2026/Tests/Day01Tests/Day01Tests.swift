import Foundation
import Testing

@testable import Day01

let exampleData: [Int] = [
  57,
  57,
  55,
  57,
  76,
  78,
  57,
  45,
  43,
  78,
  43,
  76,
  43,
  78,
  57,
  45,
  57,
  76,
  43,
  43,
  76,
]

@Test func parseExampleInput() async throws {
  let fileURL = URL(fileURLWithPath: "Tests/Day01Tests/example.txt")
  let input = try String(contentsOf: fileURL, encoding: .utf8)

  let actual = parseInput(input)

  #expect(
    actual == exampleData)
}

@Test func exampleMostCommon() async throws {
  let actual = mostCommon(exampleData)

  #expect(
    actual == [
      57: 6,
      55: 1,
      76: 4,
      78: 3,
      45: 2,
      43: 5,
    ])
}

@Test func examplePart1() async throws {
  let actual = part1(exampleData)

  #expect(actual == 186276)
}

@Test func examplePart2() async throws {
  let actual = part2(exampleData)

  #expect(actual == 193050)
}
