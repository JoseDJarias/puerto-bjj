import { Controller } from "@hotwired/stimulus"

const SCROLL_THRESHOLD = 32

export default class extends Controller {
  connect() {
    this.rafId = null
    this.handleScroll = this.onScroll.bind(this)
    window.addEventListener("scroll", this.handleScroll, { passive: true })
    this.update()
  }

  disconnect() {
    if (this.rafId !== null) {
      cancelAnimationFrame(this.rafId)
      this.rafId = null
    }

    if (this.handleScroll) {
      window.removeEventListener("scroll", this.handleScroll)
      this.handleScroll = null
    }
  }

  onScroll() {
    if (this.rafId !== null) return

    this.rafId = requestAnimationFrame(() => {
      this.rafId = null
      this.update()
    })
  }

  update() {
    this.element.dataset.scrolled = window.scrollY > SCROLL_THRESHOLD ? "true" : "false"
  }
}
