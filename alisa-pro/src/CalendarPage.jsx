import React, { useState } from 'react'
import { Icons } from './Icons'
import { isOv, fmtDT } from './constants'

export default function CalendarPage({ notes, onAddNote, t }) {
  const [calDate, setCalDate] = useState(new Date())
  const [selectedDay, setSelectedDay] = useState(null)

  const y = calDate.getFullYear(), m = calDate.getMonth()
  const first = new Date(y, m, 1).getDay()
  const offset = first === 0 ? 6 : first - 1
  const days = new Date(y, m + 1, 0).getDate()
  const today = new Date()

  const cells = []
  for (let i = 0; i < offset; i++) {
    const d = new Date(y, m, 1 - offset + i)
    cells.push({ d, current: false, date: d.getDate() })
  }
  for (let d = 1; d <= days; d++) {
    cells.push({ d: new Date(y, m, d), current: true, date: d })
  }

  const getDayNotes = (d) => notes.filter(n => {
    if (!n.reminder) return false
    const nd = new Date(n.reminder)
    return nd.getFullYear() === d.getFullYear() && nd.getMonth() === d.getMonth() && nd.getDate() === d.getDate()
  })

  const selectedNotes = selectedDay ? getDayNotes(selectedDay) : []

  return (
    <div className="page-content">
      <div className="cal-header">
        <div className="cal-nav">
          <button className="cal-nav-btn" onClick={() => setCalDate(new Date(y, m - 1, 1))}>{Icons.chevL}</button>
          <span className="cal-month">{t.calMonths[m]} {y}</span>
          <button className="cal-nav-btn" onClick={() => setCalDate(new Date(y, m + 1, 1))}>{Icons.chevR}</button>
        </div>
        <button className="tb-btn" onClick={() => setCalDate(new Date())}>Bugun</button>
      </div>
      <div className="cal-grid">
        {t.calDays.map(d => <div key={d} className="cal-day-name">{d}</div>)}
        {cells.map(({ d, current, date }, i) => {
          const isToday = current && d.toDateString() === today.toDateString()
          const dayNotes = current ? getDayNotes(d) : []
          const hasOv = dayNotes.some(n => isOv(n.reminder) && !n.done)
          const hasN = dayNotes.length > 0
          return (
            <div key={i}
              className={`cal-day ${!current ? 'other-month' : ''} ${isToday ? 'today' : ''} ${hasOv ? 'has-overdue' : hasN ? 'has-notes' : ''}`}
              onClick={() => current && setSelectedDay(d === selectedDay ? null : d)}>
              {date}
            </div>
          )
        })}
      </div>
      {selectedNotes.length > 0 && (
        <div style={{ marginTop: '20px' }}>
          <div className="notes-grid">
            {selectedNotes.map((n, i) => (
              <div key={n.id} className="note-card" style={{ animationDelay: `${i * 30}ms` }}>
                <div className="note-title">{n.title}</div>
                {n.body && <div className="note-body">{n.body}</div>}
                <div className="note-foot">{Icons.bell} {fmtDT(n.reminder)}</div>
              </div>
            ))}
          </div>
        </div>
      )}
    </div>
  )
}
