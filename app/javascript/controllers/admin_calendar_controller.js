import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["monthView", "weekView", "monthBtn", "weekBtn", "periodTitle", "prevLabel", "nextLabel"]
  
  connect() {
    // Get current date from URL params or use today
    const urlParams = new URLSearchParams(window.location.search)
    const startDateParam = urlParams.get('start_date')
    const viewModeParam = urlParams.get('view_mode')
    
    if (startDateParam) {
      this.currentDate = new Date(startDateParam + 'T12:00:00')
    } else {
      this.currentDate = new Date()
    }
    
    this.viewMode = viewModeParam || 'month'
    this.updateView()
    this.updatePeriodTitle()
  }
  
  switchToMonth(event) {
    event.preventDefault()
    this.viewMode = 'month'
    this.updateView()
    this.navigateToDate(this.currentDate, 'month')
  }
  
  switchToWeek(event) {
    event.preventDefault()
    this.viewMode = 'week'
    this.updateView()
    this.navigateToDate(this.currentDate, 'week')
  }
  
  previousPeriod(event) {
    event.preventDefault()
    if (this.viewMode === 'month') {
      this.currentDate.setMonth(this.currentDate.getMonth() - 1)
    } else {
      this.currentDate.setDate(this.currentDate.getDate() - 7)
    }
    this.navigateToDate(this.currentDate, this.viewMode)
  }
  
  nextPeriod(event) {
    event.preventDefault()
    if (this.viewMode === 'month') {
      this.currentDate.setMonth(this.currentDate.getMonth() + 1)
    } else {
      this.currentDate.setDate(this.currentDate.getDate() + 7)
    }
    this.navigateToDate(this.currentDate, this.viewMode)
  }
  
  updateView() {
    // Update button styles
    if (this.hasMonthBtnTarget && this.hasWeekBtnTarget) {
      if (this.viewMode === 'month') {
        this.monthBtnTarget.classList.remove('bg-gray-200', 'text-gray-700', 'hover:bg-gray-300')
        this.monthBtnTarget.classList.add('bg-blue-500', 'text-white')
        this.weekBtnTarget.classList.remove('bg-blue-500', 'text-white')
        this.weekBtnTarget.classList.add('bg-gray-200', 'text-gray-700', 'hover:bg-gray-300')
      } else {
        this.weekBtnTarget.classList.remove('bg-gray-200', 'text-gray-700', 'hover:bg-gray-300')
        this.weekBtnTarget.classList.add('bg-blue-500', 'text-white')
        this.monthBtnTarget.classList.remove('bg-blue-500', 'text-white')
        this.monthBtnTarget.classList.add('bg-gray-200', 'text-gray-700', 'hover:bg-gray-300')
      }
    }
    
    // Update view visibility
    if (this.hasMonthViewTarget && this.hasWeekViewTarget) {
      if (this.viewMode === 'month') {
        this.monthViewTarget.classList.remove('hidden')
        this.weekViewTarget.classList.add('hidden')
      } else {
        this.monthViewTarget.classList.add('hidden')
        this.weekViewTarget.classList.remove('hidden')
      }
    }
    
    // Update labels
    if (this.hasPrevLabelTarget && this.hasNextLabelTarget) {
      if (this.viewMode === 'month') {
        this.prevLabelTarget.textContent = 'Previous Month'
        this.nextLabelTarget.textContent = 'Next Month'
      } else {
        this.prevLabelTarget.textContent = 'Previous Week'
        this.nextLabelTarget.textContent = 'Next Week'
      }
    }
  }
  
  navigateToDate(date, viewMode) {
    const year = date.getFullYear()
    const month = String(date.getMonth() + 1).padStart(2, '0')
    const day = String(date.getDate()).padStart(2, '0')
    const dateStr = `${year}-${month}-${day}`
    
    const url = new URL(window.location.href)
    url.searchParams.set('start_date', dateStr)
    url.searchParams.set('view_mode', viewMode)
    window.location.href = url.toString()
  }
  
  updatePeriodTitle() {
    if (!this.hasPeriodTitleTarget) return
    
    if (this.viewMode === 'month') {
      const monthYear = this.currentDate.toLocaleDateString('en-US', { month: 'long', year: 'numeric' })
      this.periodTitleTarget.textContent = monthYear
    } else {
      const weekStart = new Date(this.currentDate)
      const dayOfWeek = weekStart.getDay()
      const diff = weekStart.getDate() - dayOfWeek + (dayOfWeek === 0 ? -6 : 1)
      weekStart.setDate(diff)
      
      const weekEnd = new Date(weekStart)
      weekEnd.setDate(weekEnd.getDate() + 6)
      
      const options = { month: 'short', day: 'numeric', year: 'numeric' }
      const start = weekStart.toLocaleDateString('en-US', options)
      const end = weekEnd.toLocaleDateString('en-US', options)
      
      this.periodTitleTarget.textContent = `${start} - ${end}`
    }
  }
  
  selectDate(event) {
    event.preventDefault()
    const button = event.currentTarget
    const date = button.dataset.date
    const dateObj = new Date(date + 'T12:00:00')
    
    // Update selected state
    document.querySelectorAll('button[data-date]').forEach(btn => {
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
          <div class="border-l-4 ${statusColors[appt.status] || 'border-gray-400 bg-gray-50'} p-4 rounded-lg">
            <div class="flex items-center justify-between mb-3">
              <div class="text-2xl font-bold text-gray-900">${appt.time}</div>
              ${statusBadges[appt.status] || '<span class="px-2 py-1 bg-gray-200 text-gray-800 rounded-full text-xs font-semibold">❓ Unknown</span>'}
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
