import GLUT
import OpenGL
import SDL3
import simd

func simd2FromDegreeAndRadius(degree: Float, radius: Float) -> SIMD2<Float> {
  let deg2rad = Float.pi / 180.0
  let radian = degree * deg2rad
  return SIMD2<Float>(cos(radian) * radius, sin(radian) * radius)
}

func initGL(app: AppState) {
  let window = app.window.window

  var w: Int32 = 0
  var h: Int32 = 0
  SDL_GetWindowSize(window, &w, &h)

  // projection
  glMatrixMode(UInt32(GL_PROJECTION))
  glLoadIdentity()

  let fovy = 60.0
  let aspect = Double(w) / Double(h)
  let zNear = 0.1
  let zFar = 100.0
  gluPerspective(fovy, aspect, zNear, zFar)

  // model view
  glMatrixMode(UInt32(GL_MODELVIEW))
}

func dummy(_ ptr: UnsafeMutablePointer<Int>) {
  return
}

func update(app: AppState) {
  guard app.procon.update() else { return }

  if app.procon.procon.isButtonPressed(SDL_GAMEPAD_BUTTON_WEST) {
    app.procon.gpmotion.Reset()
  }

  // BUG: somehow the following code is necessary for the sensors working correctly
  var i = 0
  dummy(&i)

  // clear
  // light blue
  glClearColor(0.95, 0.99, 1.0, 1.0)
  glClear(UInt32(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT))

  glLoadIdentity()

  // camera
  let cameraPosition = (x: 0.0, y: 0.0, z: -7.0)
  let cameraCenter = (x: 0.0, y: 0.0, z: 0.0)
  let cameraUp = (x: 0.0, y: 1.0, z: 0.0)
  gluLookAt(
    cameraPosition.x, cameraPosition.y, cameraPosition.z,
    cameraCenter.x, cameraCenter.y, cameraCenter.z,
    cameraUp.x, cameraUp.y, cameraUp.z)

  glPushMatrix()

  // cube
  // rotation
  let rad2deg = 180.0 / Float.pi
  let quat = app.procon.getQuaternion()
  let angle = quat.angle * rad2deg
  let axis = quat.axis
  glRotatef(angle, axis.x, axis.y, axis.z)
  // print(angle)

  drawCube(width: 2.0, height: 3.0, depth: 1.0)

  glPopMatrix()

  let window = app.window.window
  SDL_GL_SwapWindow(window)
}

func drawCube(width w: Float, height h: Float, depth d: Float) {
  glBegin(UInt32(GL_QUADS))

  let x = w / 2.0
  let y = h / 2.0
  let z = d / 2.0
  let c: Float = 1.0
  let c2: Float = 0.6

  // top
  // cyan
  glColor3f(c2, c, c)
  glVertex3f(-x, y, -z)
  glVertex3f(-x, y, z)
  glVertex3f(x, y, z)
  glVertex3f(x, y, -z)

  // bottom
  // green
  glColor3f(c2, c, c2)
  glVertex3f(-x, -y, -z)
  glVertex3f(x, -y, -z)
  glVertex3f(x, -y, z)
  glVertex3f(-x, -y, z)

  // front
  // yellow
  glColor3f(c, c, c2)
  glVertex3f(-x, -y, z)
  glVertex3f(x, -y, z)
  glVertex3f(x, y, z)
  glVertex3f(-x, y, z)

  // back
  // blue
  glColor3f(c2, c2, c)
  glVertex3f(-x, -y, -z)
  glVertex3f(-x, y, -z)
  glVertex3f(x, y, -z)
  glVertex3f(x, -y, -z)

  // left
  // magenta
  glColor3f(c, c2, c)
  glVertex3f(-x, -y, -z)
  glVertex3f(-x, -y, z)
  glVertex3f(-x, y, z)
  glVertex3f(-x, y, -z)

  // right
  // red
  glColor3f(c, c2, c2)
  glVertex3f(x, -y, -z)
  glVertex3f(x, y, -z)
  glVertex3f(x, y, z)
  glVertex3f(x, -y, z)

  glEnd()
}

class AppState {
  var window: Window
  var input: InputState
  var procon: ProconState

  init(window: Window, input: InputState, procon: ProconState) {
    self.window = window
    self.input = input
    self.procon = procon
  }
}

@available(macOS 13.0, *)
func main() -> Int32 {

  guard SDL_Init(SDL_INIT_VIDEO | SDL_INIT_EVENTS | SDL_INIT_GAMEPAD) else {
    let error = String(cString: SDL_GetError())
    print("SDL_Init failed: \(error)")
    return 1
  }

  setFramesPerSecond(60)

  // OpenGL Window
  let flags = UInt64(0x2)
  let win = Window(title: "My SDL3 Window", width: 640, height: 480, flags: flags)

  let input = InputState()

  let procon = ProconState()

  let app = AppState(window: win, input: input, procon: procon)

  initGL(app: app)

  var event = SDL_Event()
  var quit = false

  while quit != true {
    input.clear()

    while SDL_PollEvent(&event) {
      switch event.type {
      case SDL_EVENT_QUIT.rawValue:
        quit = true
      default:
        break
      }

      input.handleEvent(&event)
    }

    update(app: app)

    waitNextFrame()
  }

  SDL_Quit()

  return 0
}

if #available(macOS 13.0, *) {
  _ = main()
}
