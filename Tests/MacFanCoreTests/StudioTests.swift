import Foundation
import Testing
@testable import MacFanCore

@Suite("M5 Ultra Studio")
struct StudioTests {
    private let inputs = [
        Fixtures.reading(45.7, id: "smc.Tp02"),
        Fixtures.reading(26.73, category: .gpu, id: "smc.Tg11"),
        Fixtures.reading(53.7, category: .power, id: "smc.TVDC"),
        Fixtures.reading(38.19, category: .power, id: "smc.TVDG"),
    ]

    private var settings: CoolingSettings {
        var result = CoolingSettings()
        result.mode = .curve
        result.source = .studio
        return result
    }

    @Test func `each input can drive the fans and missing data releases control`() {
        for index in inputs.indices {
            var readings = inputs
            let sensor = readings[index].sensor
            readings[index] = SensorReading(sensor: sensor, celsius: 55)
            readings.append(Fixtures.reading(70, category: .storage))
            var planner = CoolingPlanner()
            #expect(planner.decide(settings: settings, snapshot: Fixtures.snapshot(readings)) ==
                .manual(speed: 0.45, temperature: 55))
            readings.remove(at: index)
            #expect(planner.decide(settings: settings, snapshot: Fixtures.snapshot(readings)) == .system(.noData))
            var fresh = CoolingPlanner()
            #expect(fresh.decide(settings: settings, snapshot: Fixtures.snapshot(readings)) == .system(.noData))
        }
    }

    @Test func `studio respects emergency and custom settings`() throws {
        var planner = CoolingPlanner()
        let snapshot = Fixtures.snapshot(inputs + [Fixtures.reading(100)])
        #expect(planner.decide(settings: settings, snapshot: snapshot) == .system(.emergency))
        var custom = settings
        custom.preset = .custom
        custom.customCurve = FanCurve([(30, 0.2), (60, 1)])
        #expect(custom.activeCurve == custom.customCurve)
        #expect(try JSONDecoder().decode(CoolingSettings.self, from: JSONEncoder().encode(custom)) == custom)
    }

    @Test func `studio curves stay ordered and apply only to Studio`() throws {
        for preset in [CurvePreset.quiet, .balanced, .performance] {
            let curve = try #require(preset.studioCurve)
            #expect(FanCurve.problem(with: curve.points) == nil)
            #expect(curve.speed(at: 85) == 1)
            var generic = settings
            generic.source = .hottestCPU
            generic.preset = preset
            #expect(generic.activeCurve == preset.curve)
        }
        for t in 30...105 {
            let speeds = [CurvePreset.quiet, .balanced, .performance].compactMap { $0.studioCurve?.speed(at: Double(t)) }
            #expect(speeds == speeds.sorted())
        }
    }
}
