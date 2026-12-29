import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["item", "button", "buttonText", "chevron"]
  static values = {
    open: { type: Boolean, default: false },
    openText: String,
    closeText: String
  }

  connect() {
    this.syncState()
  }

  toggle() {
    this.openValue = !this.openValue
    this.syncState()
  }

  syncState() {
    this.itemTargets.forEach((item) => {
      item.classList.toggle("hidden", !this.openValue)
    })

    if (this.hasButtonTarget) {
      this.buttonTarget.setAttribute("aria-expanded", String(this.openValue))
    }

    if (this.hasButtonTextTarget) {
      this.buttonTextTarget.textContent = this.openValue ? this.closeTextValue : this.openTextValue
    }

    if (this.hasChevronTarget) {
      this.chevronTarget.classList.toggle("rotate-180", this.openValue)
    }
  }
}
