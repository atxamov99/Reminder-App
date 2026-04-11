import React from 'react'
import { Icons } from './Icons'

export default function ConfirmModal({ onConfirm, onCancel, t }) {
  return (
    <div className="overlay" onClick={e => e.target === e.currentTarget && onCancel()}>
      <div className="confirm-box">
        <div className="confirm-icon" style={{ background: 'var(--red-bg)' }}>
          <svg viewBox="0 0 24 24" fill="none" stroke="var(--red)" strokeWidth="2" width="22" height="22">
            <polyline points="3 6 5 6 21 6"/>
            <path d="M19 6l-1 14H6L5 6"/>
            <path d="M10 11v6M14 11v6"/>
            <path d="M9 6V4h6v2"/>
          </svg>
        </div>
        <h3>{t.confT}</h3>
        <p>{t.confP}</p>
        <div className="confirm-btns">
          <button className="cbtn-no" onClick={onCancel}>{t.no}</button>
          <button className="cbtn-yes" onClick={onConfirm}>{t.yes}</button>
        </div>
      </div>
    </div>
  )
}
