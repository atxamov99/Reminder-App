import React, { useState, useRef } from 'react'
import { Icons } from './Icons'

export default function AlisaBar({ cfg, voices, speaking, setSpeaking, t }) {
  const [recording, setRecording] = useState(false)
  const recRef = useRef(null)

  const startMic = () => {
    const SR = window.SpeechRecognition || window.webkitSpeechRecognition
    if (!SR) return
    const r = new SR()
    r.lang = 'uz-UZ'
    r.interimResults = false
    r.onresult = e => {
      const text = e.results[0][0].transcript.trim()
      if (text) window.__alisaQuickAdd && window.__alisaQuickAdd(text)
      stopMic()
    }
    r.onerror = () => stopMic()
    r.onend = () => setRecording(false)
    r.start()
    recRef.current = r
    setRecording(true)
  }

  const stopMic = () => {
    if (recRef.current) recRef.current.stop()
    recRef.current = null
    setRecording(false)
  }

  const toggleMute = () => window.__alisaToggleMute && window.__alisaToggleMute()

  return (
    <div className={`alisa-bar ${speaking ? 'speaking' : ''}`}>
      <div className="alisa-glow" />
      <div className="alisa-av">🤖</div>
      <div className="alisa-info">
        <div className="alisa-name">{t.aName}</div>
        <div className="alisa-status">{speaking ? t.aSpeak : recording ? t.micStop : t.aIdle}</div>
      </div>
      <div className={`waves ${speaking ? 'speaking' : ''}`}>
        {[0,1,2,3,4].map(i => <div key={i} className="wb" />)}
      </div>
      <button className={`mic-btn ${recording ? 'recording' : ''}`} onClick={recording ? stopMic : startMic}>
        {Icons.mic} {recording ? t.micStop : t.micStart}
      </button>
      <button className={`mute-btn ${cfg.muted ? 'muted' : ''}`} onClick={toggleMute}>
        {cfg.muted ? Icons.voloff : Icons.vol}
      </button>
    </div>
  )
}
