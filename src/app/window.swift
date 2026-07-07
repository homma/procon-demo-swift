import OpenGL
import SDL3

typealias SDL_Window = OpaquePointer
typealias SDL_Renderer = OpaquePointer

class Window {
  var window: SDL_Window?
  var glContext: SDL_GLContext?

  let clearColor = SDL_Color(r: 245, g: 245, b: 248, a: 255)

  // 0x2: OpenGL Window
  init(title: String, width: Int, height: Int, flags: UInt64 = 0x2) {
    guard let win = SDL_CreateWindow(title, Int32(width), Int32(height), flags) else {
      let error = String(cString: SDL_GetError())
      print("SDL_CreateWindow failed: \(error)")
      return
    }
    self.window = win

    // create OpenGL context
    guard let ctx = SDL_GL_CreateContext(window) else {
      let error = String(cString: SDL_GetError())
      print("SDL_GL_CreateContext failed: \(error)")

      return
    }
    self.glContext = ctx

    glEnable(UInt32(GL_DEPTH_TEST))

    return
  }

  deinit {
    clean()
  }

  func clean() {
    if let glContext = glContext {
      SDL_GL_DestroyContext(glContext)
    }
    if let window = window {
      SDL_DestroyWindow(window)
    }
  }
}
