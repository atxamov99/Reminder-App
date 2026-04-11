import React from 'react'
import { Icons } from './Icons'

export default function Toast({ msg, onClose }) {
  if (!msg) return null
  return (
    <div className="toast">
      {Icons.check}
      {msg}
      <button className="tcls" onClick={onClose}>{Icons.x}</button>
    </div>
  )
}
