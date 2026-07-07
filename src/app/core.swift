import SDL3

struct FramesConfig {
  nonisolated(unsafe) static var lastTime: UInt64 = 0
  nonisolated(unsafe) static var framesPerSecond: Float = 60.0
}

func setFramesPerSecond(_ fps: Float) {
  FramesConfig.framesPerSecond = fps
}

func waitNextFrame() {
  // 1000 ms / fps
  let duration = 1000.0 / FramesConfig.framesPerSecond

  let currentTime = SDL_GetTicks()
  let elapsedTime = Float(currentTime - FramesConfig.lastTime)

  if elapsedTime > duration {
    FramesConfig.lastTime = currentTime
    return
  }

  let waitTime = UInt32(duration - elapsedTime)
  SDL_Delay(waitTime)
  FramesConfig.lastTime = currentTime + UInt64(waitTime)
}
