import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["display", "idle", "running", "courseSelect", "notes", "form",
                     "startedAt", "endedAt", "durationField", "courseIdField", "notesField"]

  connect() {
    const saved = localStorage.getItem("studyTimer")
    if (saved) {
      const state = JSON.parse(saved)
      this.startedAt = new Date(state.startedAt)
      this.courseId = state.courseId || ""
      this.showRunning()
      this.tick()
      this.interval = setInterval(() => this.tick(), 1000)
    }
  }

  disconnect() {
    if (this.interval) clearInterval(this.interval)
  }

  start() {
    this.startedAt = new Date()
    this.courseId = this.courseSelectTarget.value
    localStorage.setItem("studyTimer", JSON.stringify({
      startedAt: this.startedAt.toISOString(),
      courseId: this.courseId
    }))
    this.showRunning()
    this.interval = setInterval(() => this.tick(), 1000)
  }

  stop() {
    if (this.interval) clearInterval(this.interval)
    const endedAt = new Date()
    const durationMs = endedAt - this.startedAt
    const durationMinutes = Math.round(durationMs / 60000)

    this.startedAtTarget.value = this.startedAt.toISOString()
    this.endedAtTarget.value = endedAt.toISOString()
    this.durationFieldTarget.value = Math.max(durationMinutes, 1)
    this.courseIdFieldTarget.value = this.courseId
    this.notesFieldTarget.value = this.notesTarget.value

    localStorage.removeItem("studyTimer")
  }

  tick() {
    const elapsed = Math.floor((Date.now() - this.startedAt.getTime()) / 1000)
    const h = String(Math.floor(elapsed / 3600)).padStart(2, "0")
    const m = String(Math.floor((elapsed % 3600) / 60)).padStart(2, "0")
    const s = String(elapsed % 60).padStart(2, "0")
    this.displayTarget.textContent = `${h}:${m}:${s}`
  }

  showRunning() {
    this.idleTarget.classList.add("hidden")
    this.runningTarget.classList.remove("hidden")
  }
}
