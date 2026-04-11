import React, { useState, useEffect, useRef } from 'react'

const DURATIONS = [25 * 60, 10 * 60, 5 * 60]
const LABELS = ['Pomodoro (25)', 'Qisqa tanaffus (10)', 'Uzun tanaffus (5)']

export default function FocusPage({ t }) {
  const [durIdx, setDurIdx] = useState(0)
  const [remaining, setRemaining] = useState(DURATIONS[0])
  const [running, setRunning] = useState(false)
  const intervalRef = useRef(null)

  useEffect(() => {
    if (running) {
      intervalRef.current = setInterval(() => {
        setRemaining(r => {
          if (r <= 1) { setRunning(false); clearInterval(intervalRef.current); return 0 }
          return r - 1
        })
      }, 1000)
    } else {
      clearInterval(intervalRef.current)
    }
    return () => clearInterval(intervalRef.current)
  }, [running])

  const total = DURATIONS[durIdx]
  const fraction = remaining / total
  const R = 52, C = 2 * Math.PI * R
  const offset = C * (1 - fraction)
  const mins = String(Math.floor(remaining / 60)).padStart(2, '0')
  const secs = String(remaining % 60).padStart(2, '0')

  const selectDur = i => { setDurIdx(i); setRemaining(DURATIONS[i]); setRunning(false) }

  return (
    <div className="page-content">
      <div className="focus-card">
        <div className="alisa-glow" style={{ background: 'radial-gradient(ellipse at 50% 50%, var(--accent-glow), transparent 70%)' }} />
        <div className="focus-label">{t.focusTitle}</div>
        <div className="focus-sub">{t.focusSub}</div>
        <div className="focus-ring-wrap" onClick={() => setRunning(r => !r)}>
          <svg width="120" height="120" viewBox="0 0 120 120">
            <circle className="focus-ring-bg" cx="60" cy="60" r={R} />
            <circle className="focus-ring-fill" cx="60" cy="60" r={R}
              style={{ strokeDasharray: C, strokeDashoffset: offset, stroke: 'var(--accent)', transform: 'rotate(-90deg)', transformOrigin: '60px 60px' }} />
          </svg>
          <div className="focus-time">{mins}:{secs}</div>
        </div>
        <div className="focus-btns">
          <button className={`focus-btn ${running ? 'active' : ''}`} onClick={() => setRunning(r => !r)}>
            {running ? '⏸ Pause' : '▶ Start'}
          </button>
          <button className="focus-btn" onClick={() => { setRunning(false); setRemaining(DURATIONS[durIdx]) }}>⏹ Reset</button>
        </div>
      </div>
      <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap' }}>
        {LABELS.map((l, i) => (
          <button key={i} className={`flt ${durIdx === i ? 'active' : ''}`} onClick={() => selectDur(i)}>{l}</button>
        ))}
      </div>
    </div>
  )
}
