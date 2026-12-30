import { Controller } from "@hotwired/stimulus"

const SWIPE_THRESHOLD = 40

export default class extends Controller {
  static targets = ["slide", "thumb"]
  static values = {
    index: { type: Number, default: 0 },
    interval: { type: Number, default: 5000 },
    autoplay: { type: Boolean, default: true }
  }

  connect() {
    this.reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches
    this.canHover = window.matchMedia("(hover: hover) and (pointer: fine)").matches
    this.hovered = false
    this.touchX = null
    this.touchY = null

    this.handleTouchStart = this.touchStart.bind(this)
    this.handleTouchEnd = this.touchEnd.bind(this)
    this.handleVisibilityChange = this.onVisibilityChange.bind(this)

    this.element.addEventListener("touchstart", this.handleTouchStart, { passive: true })
    this.element.addEventListener("touchend", this.handleTouchEnd, { passive: true })
    document.addEventListener("visibilitychange", this.handleVisibilityChange)

    this.render()
    this.start()
  }

  disconnect() {
    this.stop()
    this.element.removeEventListener("touchstart", this.handleTouchStart)
    this.element.removeEventListener("touchend", this.handleTouchEnd)
    document.removeEventListener("visibilitychange", this.handleVisibilityChange)
  }

  next() {
    if (this.slideTargets.length === 0) return

    this.indexValue = (this.indexValue + 1) % this.slideTargets.length
    this.restart()
  }

  previous() {
    if (this.slideTargets.length === 0) return

    this.indexValue = (this.indexValue - 1 + this.slideTargets.length) % this.slideTargets.length
    this.restart()
  }

  go({ params: { index } }) {
    this.indexValue = Number(index)
    this.restart()
  }

  pauseOnHover() {
    if (!this.canHover) return

    this.hovered = true
    this.stop()
  }

  pauseOnFocus(event) {
    if (!event.target.matches(":focus-visible")) return

    this.stop()
  }

  start() {
    this.hovered = false
    if (!this.autoplayValue || this.reducedMotion || document.hidden || this.timer || this.slideTargets.length < 2) return

    this.timer = setInterval(() => this.next(), this.intervalValue)
  }

  stop() {
    clearInterval(this.timer)
    this.timer = null
  }

  restart() {
    if (this.hovered || !this.autoplayValue || this.reducedMotion || document.hidden || this.slideTargets.length < 2) return

    this.stop()
    this.start()
  }

  onVisibilityChange() {
    if (document.hidden) {
      this.stop()
    } else if (!this.hovered) {
      this.start()
    }
  }

  touchStart(event) {
    const touch = event.changedTouches[0]
    if (!touch) return

    this.touchX = touch.clientX
    this.touchY = touch.clientY
    this.stop()
  }

  touchEnd(event) {
    const touch = event.changedTouches[0]
    if (touch && this.touchX !== null && this.touchY !== null) {
      const deltaX = touch.clientX - this.touchX
      const deltaY = touch.clientY - this.touchY

      if (Math.abs(deltaX) > SWIPE_THRESHOLD && Math.abs(deltaX) > Math.abs(deltaY)) {
        if (deltaX < 0) {
          this.next()
        } else {
          this.previous()
        }
      }
    }

    this.touchX = null
    this.touchY = null
    this.start()
  }

  indexValueChanged() {
    if (this.hasSlideTarget) this.render()
  }

  render() {
    this.slideTargets.forEach((slide, i) => {
      const active = i === this.indexValue
      slide.classList.toggle("opacity-100", active)
      slide.classList.toggle("z-[1]", active)
      slide.classList.toggle("opacity-0", !active)
      slide.classList.toggle("z-0", !active)
      slide.classList.toggle("pointer-events-none", !active)
      slide.setAttribute("aria-hidden", String(!active))
    })

    this.thumbTargets.forEach((thumb) => {
      const active = Number(thumb.dataset.slideIndex) === this.indexValue
      thumb.classList.toggle("ring-white", active)
      thumb.classList.toggle("opacity-100", active)
      thumb.classList.toggle("ring-white/15", !active)
      thumb.classList.toggle("opacity-45", !active)
      thumb.setAttribute("aria-current", String(active))
    })
  }
}
