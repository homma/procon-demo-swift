import SDL3

typealias SDL_Gamepad = OpaquePointer

class ProconManager {
  var gamepad: SDL_Gamepad? = nil

  let numData: Int32 = 3
  var accel: [Float] = [0.0, 0.0, 0.0]
  var gyro: [Float] = [0.0, 0.0, 0.0]

  var lastUpdated: UInt64 = 0
  var deltaTime: UInt64 = 0

  deinit {
    self.close()
  }

  func close() {

    if let gamepad = gamepad {
      SDL_CloseGamepad(gamepad)
    }

  }

  func scan() -> Bool {
    var found = false

    if !SDL_HasGamepad() {
      print("SDL_HasGamepad: Gamepad not found.")
      return false
    }

    var size: Int32 = 0
    guard let gamepads = SDL_GetGamepads(&size) else {
      print("SDL_GetGamepads: Gamepad not found.")
      return false
    }

    let buffer = UnsafeBufferPointer(start: gamepads, count: Int(size))
    for i in buffer {
      if i == 0 {
        break
      }

      if self.isProcon(i) {
        // close if already opened then reopen
        self.close()
        self.gamepad = SDL_OpenGamepad(i)
        self.enableSensors()
        _ = self.update()
        found = true
        break
      }

    }

    SDL_free(gamepads)

    return found
  }

  func enableSensors() {
    guard let gamepad = gamepad else {
      print("Gamepad not configured.")
      return
    }

    let sensors = [SDL_SENSOR_ACCEL, SDL_SENSOR_GYRO]

    for i in sensors {
      if SDL_GamepadHasSensor(gamepad, i) {
        SDL_SetGamepadSensorEnabled(gamepad, i, true)
      }
    }

  }

  func connected() -> Bool {
    guard let gamepad = gamepad else {
      print("Gamepad not configured.")
      return false
    }

    return SDL_GamepadConnected(gamepad)
  }

  func update() -> Bool {
    guard let gamepad = gamepad else {
      print("Gamepad not configured.")
      return false
    }

    // SDL_UpdateGamepads()

    let accelUpdated = SDL_GetGamepadSensorData(
      gamepad, SDL_SENSOR_ACCEL, &accel, self.numData)
    let gyroUpdated = SDL_GetGamepadSensorData(gamepad, SDL_SENSOR_GYRO, &gyro, self.numData)

    let updated = accelUpdated && gyroUpdated
    if updated {
      let now = SDL_GetTicks()
      self.deltaTime = now - self.lastUpdated
      self.lastUpdated = now
    }

    return updated
  }

  // SDL_GetGamepadButton
  // https://wiki.libsdl.org/SDL3/SDL_GetGamepadButton
  func isButtonPressed(_ button: SDL_GamepadButton) -> Bool {
    guard let gamepad = gamepad else {
      return false
    }

    return SDL_GetGamepadButton(gamepad, button)
  }

  // SDL_GamepadAxis
  // https://wiki.libsdl.org/SDL3/SDL_GetGamepadAxis
  func isZButtonPressed(_ axis: SDL_GamepadAxis) -> Bool {
    guard let gamepad = gamepad else {
      return false
    }

    let pressed = 32767
    return SDL_GetGamepadAxis(gamepad, axis) == pressed
  }

  func getAxis(_ axis: SDL_GamepadAxis) -> Int16 {
    guard let gamepad = gamepad else {
      return 0
    }

    return SDL_GetGamepadAxis(gamepad, axis)
  }

  func isProcon(_ instanceID: SDL_JoystickID) -> Bool {
    let gamepadType = SDL_GetGamepadTypeForID(instanceID)

    return gamepadType == SDL_GAMEPAD_TYPE_NINTENDO_SWITCH_PRO
  }

}
