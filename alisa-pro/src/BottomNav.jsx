import React from 'react'
import { Icons } from './Icons'
import { T } from './constants'

export default function BottomNav({ page, setPage, overdue, onAdd }) {
  const t = T.uz
  const left = [
    { id: 'home', label: t.pages[0], icon: Icons.home },
    { id: 'notes', label: t.pages[1], icon: Icons.bell, badge: overdue },
  ]
  const right = [
    { id: 'calendar', label: t.pages[2], icon: Icons.cal },
    { id: 'focus', label: t.pages[4], icon: Icons.focus },
  ]
  return (
    <nav className="bottom-nav">
      {left.map(p => (
        <button key={p.id} className={`bn-item ${page === p.id ? 'active' : ''}`} onClick={() => setPage(p.id)}>
          {p.badge > 0 && <span className="bn-badge">{p.badge}</span>}
          {p.icon}
          <span>{p.label}</span>
        </button>
      ))}
      <button className="bn-add" onClick={onAdd}>
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" width="20" height="20">
          <line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/>
        </svg>
      </button>
      {right.map(p => (
        <button key={p.id} className={`bn-item ${page === p.id ? 'active' : ''}`} onClick={() => setPage(p.id)}>
          {p.icon}
          <span>{p.label}</span>
        </button>
      ))}
      <button className={`bn-item ${page === 'dashboard' ? 'active' : ''}`} onClick={() => setPage('dashboard')}>
        {Icons.chart}
        <span>{t.pages[3]}</span>
      </button>
    </nav>
  )
}
