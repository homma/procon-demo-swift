import gpmotion
import simd

class ProconState {
  var gpmotion = GamepadMotion()
  var procon = ProconManager()

  func scan() -> Bool {
    let found = procon.scan()

    if found {
      let stillness = GamepadMotionHelpers.CalibrationMode(1)
      let sensorFusion = GamepadMotionHelpers.CalibrationMode(2)
      let mode = stillness | sensorFusion
      gpmotion.SetCalibrationMode(mode)
      print("mode: \(gpmotion.GetCalibrationMode())")
    }

    return found
  }

  func update() -> Bool {
    if !procon.connected() {
      print("connecting to a Gamepad...")
      if !scan() {
        return false
      }
    }

    let updated = procon.update()

    let rad2deg = 180.0 / Float.pi

    if updated {
      // gpmotion.Reset()
      gpmotion.ProcessMotion(
        procon.gyro[0] * rad2deg, procon.gyro[1] * rad2deg, procon.gyro[2] * rad2deg,
        procon.accel[0], procon.accel[1], procon.accel[2],
        Float(procon.deltaTime) / 1000.0)
    }

    return updated
  }

  func getQuaternion() -> simd_quatf {
    var w: Float = 0.0
    var x: Float = 0.0
    var y: Float = 0.0
    var z: Float = 0.0

    gpmotion.GetOrientation(&w, &x, &y, &z)

    // print(simd_quatf(ix: x, iy: y, iz: z, r: w).angle)
    return simd_quatf(ix: x, iy: y, iz: z, r: w)
  }

}
