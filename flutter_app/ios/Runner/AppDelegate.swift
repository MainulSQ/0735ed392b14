import Flutter
import UIKit
import Darwin

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let channelName = "device_vitals"
  private let methodName = "getVitals"
  private lazy var isoFormatter: ISO8601DateFormatter = {
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    formatter.timeZone = TimeZone(secondsFromGMT: 0)
    return formatter
  }()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    guard let controller = window?.rootViewController as? FlutterViewController else {
      return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    let channel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: controller.binaryMessenger
    )

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return }
      guard call.method == self.methodName else {
        result(FlutterMethodNotImplemented)
        return
      }
      self.handleGetVitals(result: result)
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func handleGetVitals(result: FlutterResult) {
    do {
      let payload = try buildVitalsPayload()
      result(payload)
    } catch {
      let message = (error as NSError).localizedDescription
      result(FlutterError(code: "UNAVAILABLE", message: message, details: nil))
    }
  }

  private func buildVitalsPayload() throws -> [String: Any] {
    guard let deviceId = UIDevice.current.identifierForVendor?.uuidString,
      !deviceId.isEmpty
    else {
      throw NSError(
        domain: "DeviceVitals",
        code: 1,
        userInfo: [NSLocalizedDescriptionKey: "Device ID unavailable"]
      )
    }

    let thermalValue = currentThermalValue()
    let batteryLevel = currentBatteryLevel()
    let memoryUsage = try currentMemoryUsagePercent()
    let timestamp = isoFormatter.string(from: Date())

    return [
      "device_id": deviceId,
      "thermal_value": thermalValue,
      "battery_level": batteryLevel,
      "memory_usage": memoryUsage,
      "timestamp": timestamp,
    ]
  }

  private func currentThermalValue() -> Int {
    if #available(iOS 11.0, *) {
      switch ProcessInfo.processInfo.thermalState {
      case .nominal:
        return 0
      case .fair:
        return 1
      case .serious:
        return 2
      case .critical:
        return 3
      @unknown default:
        return 3
      }
    }
    return 0
  }

  private func currentBatteryLevel() -> Int {
    UIDevice.current.isBatteryMonitoringEnabled = true
    let level = UIDevice.current.batteryLevel
    guard level >= 0 else {
      return 0
    }
    let percent = Int((level * 100.0).rounded())
    return clampInt(percent, min: 0, max: 100)
  }

  private func currentMemoryUsagePercent() throws -> Double {
    var info = mach_task_basic_info()
    var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size) / 4
    let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
      $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
        task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
      }
    }
    guard kerr == KERN_SUCCESS else {
      throw NSError(
        domain: "DeviceVitals",
        code: Int(kerr),
        userInfo: [NSLocalizedDescriptionKey: "Unable to read memory usage"]
      )
    }

    let total = Double(ProcessInfo.processInfo.physicalMemory)
    guard total > 0 else {
      return 0
    }

    let used = Double(info.resident_size)
    let percent = (used / total) * 100.0
    return clampDouble(percent, min: 0, max: 100)
  }

  private func clampInt(_ value: Int, min: Int, max: Int) -> Int {
    if value < min { return min }
    if value > max { return max }
    return value
  }

  private func clampDouble(_ value: Double, min: Double, max: Double) -> Double {
    if value < min { return min }
    if value > max { return max }
    return value
  }
}
