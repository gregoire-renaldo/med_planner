import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["slots"]

  connect() {
    // nothing on connect
  }

  fetch(e) {
    const date = e.target.value
    if (!date) { this.slotsTarget.innerHTML = '<p class="text-gray-500">Select a date to see availabilities.</p>'; return }

    // Get professional_id from hidden field
    const professionalIdField = document.querySelector('input[name="appointment[professional_id]"]')
    const professionalId = professionalIdField ? professionalIdField.value : ''
    
    const url = `/appointments/availabilities?date=${encodeURIComponent(date)}&professional_id=${encodeURIComponent(professionalId)}`
    
    fetch(url)
      .then(r => r.json())
      .then(data => this.renderSlots(data.slots))
      .catch(() => {
        this.slotsTarget.innerHTML = '<p class="text-red-500">Failed to load times.</p>'
      })
  }

  validate(e) {
    const timeInput = document.getElementById('appointment_time')
    if (!timeInput || !timeInput.value) {
      e.preventDefault()
      // small inline feedback
      this.slotsTarget.innerHTML = '<p class="text-red-500">Please select a time slot before requesting an appointment.</p>'
      return false
    }
    return true
  }

  renderSlots(slots) {
    if (!slots || slots.length === 0) {
      this.slotsTarget.innerHTML = '<p class="text-gray-500">No slots available for this date.</p>'
      return
    }

    this.slotsTarget.innerHTML = ''
    const wrap = document.createElement('div')
    wrap.className = 'flex flex-wrap gap-2'

    slots.forEach(slot => {
      const btn = document.createElement('button')
      btn.type = 'button'
      btn.className = 'px-3 py-1 rounded border text-sm bg-white hover:bg-blue-50'
      btn.textContent = slot
      btn.dataset.slot = slot
      btn.addEventListener('click', (ev) => this.selectSlot(ev))
      wrap.appendChild(btn)
    })

    this.slotsTarget.appendChild(wrap)
  }

  selectSlot(ev) {
    const slot = ev.currentTarget.dataset.slot
    // mark active
    this.clearSelected()

    ev.currentTarget.classList.add('bg-blue-600', 'text-white')

    // store hidden input
    const timeInput = document.getElementById('appointment_time')
    if (timeInput) {
      timeInput.value = slot
    }
  }

  clearSelected() {
    const buttons = this.slotsTarget.querySelectorAll('button[data-slot]')
    buttons.forEach(b => b.classList.remove('bg-blue-600', 'text-white'))
  }

  selectDate(e) {
    const date = e.currentTarget.dataset.date
    if (!date) return

    // find the date input and set value
    const dateInput = this.element.querySelector('input[type="date"]')
    if (dateInput) {
      dateInput.value = date
      // trigger fetch to populate slots
      dateInput.dispatchEvent(new Event('change'))
    }

    // highlight selected day
    const buttons = this.element.querySelectorAll('[data-date]')
    buttons.forEach(b => b.classList.remove('ring-2', 'ring-blue-400'))
    e.currentTarget.classList.add('ring-2', 'ring-blue-400')
  }
}
