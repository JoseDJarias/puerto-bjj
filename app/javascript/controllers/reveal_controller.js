import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.observer = null
    this.handleBeforeCache = this.teardown.bind(this)
    document.addEventListener("turbo:before-cache", this.handleBeforeCache)

    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return
    if (CSS.supports("(animation-timeline: view()) and (animation-range: entry)")) return
    if (typeof IntersectionObserver !== "function") return

    const rect = this.element.getBoundingClientRect()
    if (rect.top < window.innerHeight * 0.92) return

    this.element.classList.add("pb-reveal-pending")
    this.observer = new IntersectionObserver(
      (entries) => {
        if (!entries.some((entry) => entry.isIntersecting)) return

        this.element.classList.add("pb-reveal-visible")
        this.element.classList.remove("pb-reveal-pending")
        this.disconnectObserver()
      },
      { threshold: 0.08, rootMargin: "0px 0px -32px 0px" }
    )
    this.observer.observe(this.element)
  }

  disconnect() {
    this.cleanup()
  }

  teardown() {
    this.cleanup()
    this.element.classList.remove("pb-reveal-pending")
  }

  cleanup() {
    this.disconnectObserver()
    if (this.handleBeforeCache) {
      document.removeEventListener("turbo:before-cache", this.handleBeforeCache)
      this.handleBeforeCache = null
    }
  }

  disconnectObserver() {
    if (this.observer) {
      this.observer.disconnect()
      this.observer = null
    }
  }
}
