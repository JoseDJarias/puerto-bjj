import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    if (this.element.dataset.loaded === "true") return

    this.fallbackTimer = null
    this.observer = null

    if ("IntersectionObserver" in window) {
      this.observer = new IntersectionObserver(
        (entries) => {
          if (!entries.some((entry) => entry.isIntersecting)) return

          this.disconnectObserver()
          this.armFallback()
        },
        { rootMargin: "300px 0px" }
      )
      this.observer.observe(this.element)
    } else {
      this.armFallback()
    }
  }

  ready() {
    this.cleanup()
    this.element.dataset.loaded = "true"
  }

  beforeCache() {
    this.cleanup()
  }

  disconnect() {
    this.cleanup()
  }

  armFallback() {
    this.clearFallback()
    this.fallbackTimer = window.setTimeout(() => this.ready(), 4000)
  }

  clearFallback() {
    if (this.fallbackTimer === null) return

    window.clearTimeout(this.fallbackTimer)
    this.fallbackTimer = null
  }

  disconnectObserver() {
    if (!this.observer) return

    this.observer.disconnect()
    this.observer = null
  }

  cleanup() {
    this.clearFallback()
    this.disconnectObserver()
  }
}
