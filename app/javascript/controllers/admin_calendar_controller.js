import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  selectDate(event) {
    event.preventDefault()
    const button = event.currentTarget
    const date = button.dataset.date
    const dateObj = new Date(date)
    
    // Update selected state
    this.element.querySelectorAll('button').forEach(btn => {
      if (btn === button) {
        btn.classList.add('ring-4', 'ring-blue-400')
      } else {
        btn.classList.remove('ring-4', 'ring-blue-400')
      }
    })
    
    // Get appointments for this date
    const appointments = window.appointmentsData[date] || []
    
    // Show details section
    const detailsSection = document.getElementById('selected-date-details')
    const titleElement = document.getElementById('selected-date-title')
    const contentElement = document.getElementById('selected-date-content')
    
    // Format date nicely
    const options = { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' }
    titleElement.textContent = dateObj.toLocaleDateString('en-US', options)
    
    if (appointments.length === 0) {
      contentElement.innerHTML = `
        <div class="text-center py-8 text-gray-500">
          <svg class="w-16 h-16 mx-auto mb-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"></path>
          </svg>
          <p class="text-lg font-medium">No appointments scheduled</p>
          <p class="text-sm">This day is available</p>
        </div>
      `
    } else {
      // Sort appointments by time
      appointments.sort((a, b) => a.time.localeCompare(b.time))
      
      contentElement.innerHTML = appointments.map(appt => {
        const statusColors = {
          pending: 'border-yellow-400 bg-yellow-50',
          confirmed: appt.liberal ? 'border-blue-400 bg-blue-50' : 'border-green-400 bg-green-50',
          canceled: 'border-red-400 bg-red-50 opacity-60'
        }
        
        const statusBadges = {
          pending: '<span class="px-2 py-1 bg-yellow-200 text-yellow-800 rounded-full text-xs font-semibold">⏳ Pending</span>',
          confirmed: appt.category === 'liberal' 
            ? '<span class="px-2 py-1 bg-blue-200 text-blue-800 rounded-full text-xs font-semibold">✅ Confirmed (Liberal)</span>'
            : '<span class="px-2 py-1 bg-green-200 text-green-800 rounded-full text-xs font-semibold">✅ Confirmed (Sécu)</span>',
          canceled: '<span class="px-2 py-1 bg-red-200 text-red-800 rounded-full text-xs font-semibold">❌ Canceled</span>'
        }
        
        let actions = ''
        if (appt.status === 'pending') {
          actions = `
            <div class="mt-4 flex gap-2">
              <form action="${appt.confirm_path}" method="post" class="flex-1">
                <input type="hidden" name="_method" value="patch">
                <input type="hidden" name="authenticity_token" value="${this.getAuthToken()}">
                <button type="submit" class="w-full bg-green-500 text-white py-2 px-4 rounded-lg hover:bg-green-600 font-semibold">
                  ✓ Confirm
                </button>
              </form>
              <form action="${appt.cancel_path}" method="post" class="flex-1">
                <input type="hidden" name="_method" value="patch">
                <input type="hidden" name="authenticity_token" value="${this.getAuthToken()}">
                <button type="submit" class="w-full bg-red-500 text-white py-2 px-4 rounded-lg hover:bg-red-600 font-semibold">
                  ✗ Cancel
                </button>
              </form>
            </div>
          `
        } else if (appt.status === 'confirmed' && appt.liberal && appt.invoice_path) {
          actions = `
            <div class="mt-4">
              <form action="${appt.invoice_path}" method="post">
                <input type="hidden" name="authenticity_token" value="${this.getAuthToken()}">
                <button type="submit" class="w-full bg-blue-500 text-white py-2 px-4 rounded-lg hover:bg-blue-600 font-semibold">
                  💰 Generate Invoice
                </button>
              </form>
            </div>
          `
        }
        
        return `
          <div class="border-l-4 ${statusColors[appt.status]} p-4 rounded-lg">
            <div class="flex items-center justify-between mb-3">
              <div class="text-2xl font-bold text-gray-900">${appt.time}</div>
              ${statusBadges[appt.status]}
            </div>
            <div class="space-y-2">
              <div>
                <span class="text-sm font-medium text-gray-600">Patient:</span>
                <span class="text-base font-bold text-gray-900">${appt.patient_name} ${appt.patient_last_name || ''}</span>
              </div>
              <div>
                <span class="text-sm font-medium text-gray-600">Type:</span>
                <span class="text-base text-gray-800">${appt.appointment_type || 'N/A'}</span>
              </div>
              ${appt.notes ? `
                <div>
                  <span class="text-sm font-medium text-gray-600">Notes:</span>
                  <p class="text-sm text-gray-700 mt-1">${appt.notes}</p>
                </div>
              ` : ''}
            </div>
            ${actions}
          </div>
        `
      }).join('')
    }
    
    detailsSection.classList.remove('hidden')
    detailsSection.scrollIntoView({ behavior: 'smooth', block: 'nearest' })
  }
  
  getAuthToken() {
    const meta = document.querySelector('meta[name="csrf-token"]')
    return meta ? meta.content : ''
  }
}
