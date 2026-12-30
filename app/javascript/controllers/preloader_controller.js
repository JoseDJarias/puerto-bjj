import { Controller } from "@hotwired/stimulus"

const EASE_OUT = "cubic-bezier(0.23, 1, 0.32, 1)"

export default class extends Controller {
  static values = {
    storageKey: { type: String, default: "puerto_bjj_intro_seen" }
  }

  connect() {
    this.timers = []
    this.animations = []
    this.rafId = null
    this.handleBeforeCache = this.teardown.bind(this)
    document.addEventListener("turbo:before-cache", this.handleBeforeCache)

    if (this.alreadySeen()) {
      this.element.remove()
      return
    }

    this.markSeen()

    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
      this.element.remove()
      return
    }

    this.rafId = requestAnimationFrame(() => {
      this.rafId = null
      this.element.classList.add("is-active")
    })

    this.schedule(() => {
      this.element.classList.add("is-exiting")
      this.choreographHero()
    }, 540)

    this.schedule(() => {
      this.element.classList.remove("is-active", "is-exiting")
      this.element.remove()
    }, 920)
  }

  disconnect() {
    this.cleanup()
  }

  teardown() {
    this.cleanup()
    this.element.classList.remove("is-active", "is-exiting")
    this.element.remove()
  }

  cleanup() {
    if (this.rafId !== null) {
      cancelAnimationFrame(this.rafId)
      this.rafId = null
    }

    if (this.timers) {
      this.timers.forEach((timerId) => clearTimeout(timerId))
      this.timers = []
    }

    if (this.animations) {
      this.animations.forEach((anim) => {
        try {
          anim.cancel()
        } catch {
          // Ignore already finished animations.
        }
      })
      this.animations = []
    }

    if (this.handleBeforeCache) {
      document.removeEventListener("turbo:before-cache", this.handleBeforeCache)
      this.handleBeforeCache = null
    }
  }

  choreographHero() {
    this.animateStage("media", [ { transform: "scale(1.03)" }, { transform: "scale(1)" } ], 620, 0)
    this.animateStage("lead", [ { opacity: 0, transform: "translate3d(0, 16px, 0)" }, { opacity: 1, transform: "translate3d(0, 0, 0)" } ], 480, 0)
    this.animateStage("meta", [ { opacity: 0, transform: "translate3d(0, 16px, 0)" }, { opacity: 1, transform: "translate3d(0, 0, 0)" } ], 440, 70)
    this.animateStage("support", [ { opacity: 0, transform: "translate3d(0, 16px, 0)" }, { opacity: 1, transform: "translate3d(0, 0, 0)" } ], 420, 120)
    this.animateStage("cta", [ { opacity: 0, transform: "translate3d(0, 16px, 0)" }, { opacity: 1, transform: "translate3d(0, 0, 0)" } ], 400, 160)
  }

  animateStage(stageName, keyframes, duration, delay) {
    document.querySelectorAll(`[data-hero-stage="${stageName}"]`).forEach((el) => {
      if (typeof el.animate !== "function") return

      const anim = el.animate(keyframes, {
        duration,
        delay,
        easing: EASE_OUT,
        fill: "backwards"
      })
      this.animations.push(anim)
    })
  }

  schedule(callback, delayMs) {
    const timerId = setTimeout(callback, delayMs)
    this.timers.push(timerId)
  }

  alreadySeen() {
    try {
      return window.sessionStorage.getItem(this.storageKeyValue) === "1"
    } catch {
      return false
    }
  }

  markSeen() {
    try {
      window.sessionStorage.setItem(this.storageKeyValue, "1")
    } catch {
      // Ignore storage access errors in private browsing contexts.
    }
  }
}
