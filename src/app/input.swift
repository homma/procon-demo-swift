import SDL3

struct MouseState {
  var x: Int32 = 0
  var y: Int32 = 0
  var pressed: UInt8 = 0
  var down: Bool = false
  var up: Bool = false
  var handled: Bool = false
}

struct KeyboardState {
  var keyPressed: [UInt32: Bool] = [:]
  var keyMod: UInt16 = UInt16(SDL_KMOD_NONE)  // 0
  var handled: Bool = false
}

class InputState {
  private(set) var mouse: MouseState = MouseState()
  private(set) var keyboard: KeyboardState = KeyboardState()

  func handleEvent(_ event: UnsafePointer<SDL_Event>) {
    // SDL_Event
    // https://wiki.libsdl.org/SDL3/SDL_EventType
    // https://wiki.libsdl.org/SDL3/SDL_Event

    // SDL_MouseButtonFlags
    // https://wiki.libsdl.org/SDL3/SDL_MouseButtonFlags

    // SDL_Keycode
    // https://wiki.libsdl.org/SDL3/SDL_Keycode

    let e = event.pointee

    switch e.type {
    case SDL_EVENT_MOUSE_MOTION.rawValue:
      mouse.x = Int32(e.motion.x)
      mouse.y = Int32(e.motion.y)
    case SDL_EVENT_MOUSE_BUTTON_DOWN.rawValue:
      // add mouse button flag
      mouse.pressed |= e.button.button
      mouse.down = true
    case SDL_EVENT_MOUSE_BUTTON_UP.rawValue:
      // remove mouse button flag
      mouse.pressed &= ~(e.button.button)
      mouse.up = true
    case SDL_EVENT_KEY_DOWN.rawValue:
      // keep pressed key
      keyboard.keyPressed[e.key.key] = true
      keyboard.keyMod = e.key.mod
    case SDL_EVENT_KEY_UP.rawValue:
      // remove released key
      keyboard.keyPressed[e.key.key] = false
    default:
      break
    }

  }

  // use SDL_MouseButtonFlags
  // https://wiki.libsdl.org/SDL3/SDL_MouseButtonFlags
  func isMouseButtonPressed(button: UInt8) -> Bool {
    return (mouse.pressed & button) != 0
  }

  func isKeyPressed(keyCode: UInt32) -> Bool {
    return keyboard.keyPressed[keyCode] ?? false
  }

  func mouseHandled() {
    mouse.handled = true
  }

  func keyboardHandled() {
    keyboard.handled = true
  }

  func clear() {

    // clear mouse status
    mouse.pressed = 0
    mouse.down = false
    mouse.up = false
    mouse.handled = false

    // clear keyboard status
    keyboard.keyMod = UInt16(SDL_KMOD_NONE)
    keyboard.handled = false
  }

}
