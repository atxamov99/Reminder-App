import React from 'react'
import { CATS, isOv } from './constants'

export default function DashboardPage({ notes, t }) {
  const total = notes.length
  const done = notes.filter(n => n.done).length
  const active = notes.filter(n => !n.done).length
  const overdue = notes.filter(n => n.reminder && isOv(n.reminder) && !n.done).length
  const catCounts = CATS.map(c => notes.filter(n => n.category === c.id).length)
  const maxCat = Math.max(...catCounts, 1)

  const weekDays = []
  for (let i = 6; i >= 0; i--) {
    const d = new Date(); d.setDate(d.getDate() - i)
    const cnt = notes.filter(n => { const nd = new Date(n.createdAt); return nd.toDateString() === d.toDateString() }).length
    weekDays.push({ label: d.toLocaleDateString('uz-UZ', { weekday: 'short' }), cnt })
  }
  const maxW = Math.max(...weekDays.map(x => x.cnt), 1)

  const actCells = Array.from({ length: 56 }, (_, i) => {
    const d = new Date(); d.setDate(d.getDate() - 55 + i)
    const cnt = notes.filter(n => { const nd = new Date(n.createdAt); return nd.toDateString() === d.toDateString() }).length
    return cnt === 0 ? '' : cnt === 1 ? 'l1' : cnt === 2 ? 'l2' : cnt <= 4 ? 'l3' : 'l4'
  })

  const total2 = catCounts.reduce((a, b) => a + b, 0) || 1
  let offset = 0
  const r = 40, circ = 2 * Math.PI * r
  const donutSegs = CATS.map((c, i) => {
    const pct = catCounts[i] / total2
    const dash = pct * circ
    const seg = (
      <circle key={c.id} cx="50" cy="50" r={r} fill="none" stroke={c.dot} strokeWidth="14"
        strokeDasharray={`${dash} ${circ - dash}`} strokeDashoffset={-offset * circ}
        transform="rotate(-90 50 50)" opacity="0.85" />
    )
    offset += pct
    return seg
  })

  return (
    <div className="page-content">
      <div className="stats-row">
        {[
          { n: total, lbl: t.dTotal, dot: 'var(--accent)' },
          { n: done, lbl: t.dDone, dot: 'var(--green)' },
          { n: active, lbl: t.dActive, dot: 'var(--blue)' },
          { n: overdue, lbl: t.dOverdue, dot: 'var(--red)' },
        ].map(({ n, lbl, dot }) => (
          <div key={lbl} className="stat-card">
            <div className="stat-dot" style={{ background: dot }} />
            <div className="stat-num">{n}</div>
            <div className="stat-lbl">{lbl}</div>
          </div>
        ))}
      </div>
      <div className="dash-grid">
        <div className="dash-card">
          <div className="dash-card-title">{t.dWeekly}</div>
          <div className="bar-chart">
            {weekDays.map((d, i) => (
              <div key={i} className="bar-item">
                <div className="bar" style={{ height: `${(d.cnt / maxW) * 70 + 4}px` }} />
                <span className="bar-lbl">{d.label}</span>
              </div>
            ))}
          </div>
        </div>
        <div className="dash-card">
          <div className="dash-card-title">{t.dCatDist}</div>
          <div className="donut-wrap">
            <svg viewBox="0 0 100 100" width="90" height="90" style={{ flexShrink: 0 }}>{donutSegs}</svg>
            <div className="donut-legend">
              {CATS.map((c, i) => (
                <div key={c.id} className="donut-leg-item">
                  <div className="donut-leg-dot" style={{ background: c.dot }} />
                  <span>{t.cats[i]}</span>
                  <span style={{ marginLeft: 'auto', fontWeight: 600, fontSize: '11px' }}>{catCounts[i]}</span>
                </div>
              ))}
            </div>
          </div>
        </div>
        <div className="dash-card" style={{ gridColumn: '1 / -1' }}>
          <div className="dash-card-title">{t.dActivity}</div>
          <div className="activity-grid">
            {actCells.map((lvl, i) => <div key={i} className={`act-cell ${lvl}`} />)}
          </div>
        </div>
      </div>
    </div>
  )
}
