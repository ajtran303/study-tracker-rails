import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["signIn", "register", "title"]

  toggle() {
    this.signInTarget.classList.toggle("hidden")
    this.registerTarget.classList.toggle("hidden")
    this.titleTarget.textContent = this.registerTarget.classList.contains("hidden") ? "Sign In" : "Create Account"
  }
}
