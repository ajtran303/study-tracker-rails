import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["front", "back"]

  flip() {
    this.frontTarget.classList.toggle("hidden")
    this.backTarget.classList.toggle("hidden")
  }
}
