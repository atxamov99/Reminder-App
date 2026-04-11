import React, { useState, useEffect, useCallback, useRef, useMemo } from 'react'
import { Icons } from './Icons'
import { T, CATS, FID, lsj, ssj, isOv } from './constants'
import AlisaBar from './AlisaBar'
import NoteCard from './NoteCard'
import NoteModal from './NoteModal'
import ConfirmModal from './ConfirmModal'
import SettingsPanel from './SettingsPanel'
import FocusPage from './FocusPage'
import DashboardPage from './DashboardPage'
import CalendarPage from './CalendarPage'
import BottomNav from './BottomNav'
import Toast from './Toast'

const PAGES_CONFIG_IDS = ['home', 'notes', 'calendar', 'dashboard', 'focus']

export default function App() {
  const t = T.uz
  const [notes, setNotes] = useState(() => lsj('bil_v7') || [])
  const [page, setPage] = useState('home')
  const [filter, setFilter] = useState('all')
  const [search, setSearch] = useState('')
  const [modal, setModal] = useState(null)
  const [delId, setDelId] = useState(null)
  const [sett, setSett] = useState(false)
  const [toast, setToast] = useState(null)
  const [speaking, setSpeaking] = useState(false)
  const [sbCollapsed, setSbCollapsed] = useState(false)
  const [voices, setVoices] = useState([])
  const [showAiSuggest, setShowAiSuggest] = useState(true)
  const [quickInput, setQuickInput] = useState('')
  const [cfg, setCfg] = useState(() => {
    const saved = lsj('alisa_cfg2') || {}
    return { pitch: 1.1, rate: 0.95, vol: 1.0, muted: false, vi: -1, theme: 'dark', ...saved }
  })
  const toastRef = useRef(null)

  useEffect(() => {
    document.body.setAttribute('data-theme', cfg.theme === 'dark' ? '' : cfg.theme)
  }, [cfg.theme])

  useEffect(() => {
    const loadV = () => setVoices(window.speechSynthesis ? speechSynthesis.getVoices() : [])
    loadV()
    if (window.speechSynthesis) speechSynthesis.onvoiceschanged = loadV
  }, [])

  useEffect(() => { ssj('bil_v7', notes) }, [notes])

  const doSpeak = useCallback((text) => {
    if (!window.speechSynthesis || cfg.muted) return
    speechSynthesis.cancel()
    const u = new SpeechSynthesisUtterance(text)
    u.lang = 'uz-UZ'
    u.pitch = cfg.pitch; u.rate = cfg.rate; u.volume = cfg.vol
    if (cfg.vi >= 0 && voices[cfg.vi]) u.voice = voices[cfg.vi]
    u.onstart = () => setSpeaking(true)
    u.onend = u.onerror = () => setSpeaking(false)
    speechSynthesis.speak(u)
  }, [cfg, voices])

  // Reminder checker
  useEffect(() => {
    const noted = new Set()
    const check = () => {
      const now = new Date()
      notes.forEach(n => {
        if (!n.reminder || noted.has(n.id) || n.done) return
        const diff = Math.abs(new Date(n.reminder) - now)
        if (diff < 30000) {
          noted.add(n.id)
          doSpeak(t.aRemind(n.title))
          if (cfg.notif && Notification?.permission === 'granted') {
            new Notification(t.aName, { body: t.aRemind(n.title) })
          }
          if (n.repeat && n.repeat !== 'none') {
            const d = new Date(n.reminder)
            if (n.repeat === 'daily') d.setDate(d.getDate() + 1)
            else if (n.repeat === 'weekly') d.setDate(d.getDate() + 7)
            else if (n.repeat === 'monthly') d.setMonth(d.getMonth() + 1)
            setNotes(ns => ns.map(x => x.id === n.id ? { ...x, reminder: d.toISOString().slice(0, 16) } : x))
            noted.delete(n.id)
          }
        }
      })
    }
    const interval = setInterval(check, 10000)
    return () => clearInterval(interval)
  }, [notes, cfg, doSpeak])

  useEffect(() => {
    const timer = setTimeout(() => doSpeak(t.aWelcome), 1000)
    return () => clearTimeout(timer)
  }, [])

  window.__alisaQuickAdd = title => { openModal({ prefill: title }) }
  window.__alisaToggleMute = () => {
    const next = { ...cfg, muted: !cfg.muted }
    setCfg(next)
    ssj('alisa_cfg2', next)
  }

  const showToast = (msg) => {
    setToast(msg)
    if (toastRef.current) clearTimeout(toastRef.current)
    toastRef.current = setTimeout(() => setToast(null), 2500)
  }

  const openModal = (note) => setModal(note || 'add')

  const handleSave = (data) => {
    const isEdit = modal && modal !== 'add' && modal.id
    if (isEdit) {
      setNotes(ns => ns.map(n => n.id === modal.id ? { ...n, ...data } : n))
      showToast(t.saved)
    } else {
      const prefill = modal && modal.prefill ? modal.prefill : ''
      const newNote = { id: Date.now(), createdAt: Date.now(), done: false, pinned: false, ...data, title: data.title || prefill }
      setNotes(ns => [newNote, ...ns])
      showToast(t.added)
    }
    setModal(null)
  }

  const toggleDone = id => { setNotes(ns => ns.map(n => n.id === id ? { ...n, done: !n.done } : n)); showToast(t.markedDone) }
  const togglePin = id => { setNotes(ns => ns.map(n => n.id === id ? { ...n, pinned: !n.pinned } : n)); showToast(t.pinned) }
  const confirmDel = id => setDelId(id)
  const doDel = () => { setNotes(ns => ns.filter(n => n.id !== delId)); setDelId(null); showToast(t.deleted) }

  const filteredNotes = useMemo(() => {
    const q = search.toLowerCase()
    return notes
      .filter(n => {
        const ok = n.title.toLowerCase().includes(q) || (n.body || '').toLowerCase().includes(q) || (n.tags || []).some(g => g.toLowerCase().includes(q))
        if (!ok) return false
        if (filter === 'all') return true
        if (filter === 'active') return !n.done
        if (filter === 'done') return n.done
        if (filter === 'reminder') return !!n.reminder && !n.done
        if (filter === 'pinned') return n.pinned && !n.done
        if (filter === 'priority') return n.priority === 'high'
        return true
      })
      .sort((a, b) => (b.pinned ? 1 : 0) - (a.pinned ? 1 : 0) || (b.createdAt - a.createdAt))
  }, [notes, filter, search])

  const overdue = notes.filter(n => n.reminder && isOv(n.reminder) && !n.done).length
  const streak = Math.min(notes.filter(n => n.done).length, 7)

  const PAGES_CONFIG = [
    { id: 'home', label: t.pages[0], icon: Icons.home },
    { id: 'notes', label: t.pages[1], icon: Icons.bell },
    { id: 'calendar', label: t.pages[2], icon: Icons.cal },
    { id: 'dashboard', label: t.pages[3], icon: Icons.chart },
    { id: 'focus', label: t.pages[4], icon: Icons.focus },
  ]

  const PAGE_TITLES = { home: t.pages[0], notes: t.pages[1], calendar: t.pages[2], dashboard: t.pages[3], focus: t.pages[4] }

  const handleQuickAdd = () => {
    if (!quickInput.trim()) return
    const newNote = { id: Date.now(), createdAt: Date.now(), done: false, pinned: false, title: quickInput.trim(), body: '', category: 'umumiy', tags: [], priority: 'med', repeat: 'none', reminder: '' }
    setNotes(ns => [newNote, ...ns])
    setQuickInput('')
    showToast(t.added)
  }

  const modalNote = modal && modal !== 'add' && modal.id ? modal : null

  return (
    <>
      <div className="bg-noise" />
      <div className="shell">
        {/* SIDEBAR */}
        <aside className={`sidebar ${sbCollapsed ? 'collapsed' : ''}`}>
          <div className="sb-logo">
            <div className="sb-logo-icon">🤖</div>
            <span className="sb-logo-text">Alisa Pro</span>
          </div>
          <nav className="sb-nav">
            <div className="sb-section">Navigation</div>
            {PAGES_CONFIG.map(p => (
              <button key={p.id} className={`sb-item ${page === p.id ? 'active' : ''}`} onClick={() => setPage(p.id)}>
                {p.icon}
                <span className="sb-item-label">{p.label}</span>
                {p.id === 'notes' && overdue > 0 && <span className="sb-badge">{overdue}</span>}
              </button>
            ))}
            <div style={{ flex: 1 }} />
            <div className="sb-section">Quick</div>
            <button className="sb-item" onClick={() => openModal('add')}>
              {Icons.plus} <span className="sb-item-label">{t.addBtn}</span>
            </button>
            <button className={`sb-item ${sett ? 'active' : ''}`} onClick={() => setSett(true)}>
              {Icons.cog} <span className="sb-item-label">{t.sTitle}</span>
            </button>
          </nav>
          <div className="sb-bottom">
            <button className="sb-toggle" onClick={() => setSbCollapsed(c => !c)}>
              {sbCollapsed ? Icons.chevR : Icons.chevL}
            </button>
          </div>
        </aside>

        {/* MAIN */}
        <div className="main">
          {/* TOPBAR */}
          <div className="topbar">
            <div className="topbar-title">{PAGE_TITLES[page]}</div>
            <div className="topbar-actions">
              <div className="lang-toggle">
                <button className="lang-btn" style={{ background: 'var(--accent)', color: '#fff' }}>UZ</button>
              </div>
              <button className={`tb-icon ${sett ? 'on' : ''}`} onClick={() => setSett(true)}>{Icons.cog}</button>
              <button className="tb-btn primary" onClick={() => openModal('add')}>
                {Icons.plus} <span className="btn-text">{t.addBtn}</span>
              </button>
            </div>
          </div>

          {/* PAGES */}
          {page === 'home' && (
            <div className="page-content">
              {showAiSuggest && overdue > 0 && (
                <div className="ai-suggest">
                  <div className="ai-icon">🤖</div>
                  <div className="ai-content">
                    <h4>{t.aiSuggest}</h4>
                    <p>{t.aiMsg}</p>
                    <div className="ai-actions">
                      <button className="ai-btn" onClick={() => { setPage('notes'); setFilter('reminder'); setShowAiSuggest(false) }}>{t.aiAction}</button>
                      <button className="ai-dismiss" onClick={() => setShowAiSuggest(false)}>{t.aiDismiss}</button>
                    </div>
                  </div>
                </div>
              )}

              {streak > 0 && (
                <div className="streak-card">
                  <div className="streak-flame">🔥</div>
                  <div>
                    <div className="streak-num">{streak}</div>
                  </div>
                  <div className="streak-info">
                    <h3>{t.streakTitle}</h3>
                    <p>{streak} {t.streakSub}</p>
                  </div>
                </div>
              )}

              <AlisaBar cfg={cfg} voices={voices} speaking={speaking} setSpeaking={setSpeaking} t={t} />

              <div className="quick-add">
                {Icons.plus}
                <input className="quick-inp" placeholder={t.quickAdd} value={quickInput}
                  onChange={e => setQuickInput(e.target.value)}
                  onKeyDown={e => e.key === 'Enter' && handleQuickAdd()} />
                <button className="quick-submit" onClick={handleQuickAdd}>{Icons.plus} {t.addBtn}</button>
              </div>

              <div className="stats-row">
                {[
                  { n: notes.length, lbl: t.dTotal, dot: 'var(--accent)' },
                  { n: notes.filter(n => n.done).length, lbl: t.dDone, dot: 'var(--green)' },
                  { n: notes.filter(n => !n.done).length, lbl: t.dActive, dot: 'var(--blue)' },
                  { n: overdue, lbl: t.dOverdue, dot: 'var(--red)' },
                ].map(({ n, lbl, dot }) => (
                  <div key={lbl} className="stat-card">
                    <div className="stat-dot" style={{ background: dot }} />
                    <div className="stat-num">{n}</div>
                    <div className="stat-lbl">{lbl}</div>
                  </div>
                ))}
              </div>

              {notes.filter(n => !n.done).length > 0 ? (
                <div className="notes-grid">
                  {notes.filter(n => !n.done).slice(0, 4).map((n, i) => (
                    <NoteCard key={n.id} note={n} t={t} index={i}
                      onToggleDone={toggleDone} onTogglePin={togglePin}
                      onDelete={confirmDel} onEdit={openModal}
                      onSpeak={n => doSpeak(`${n.title}. ${n.body || ''}`)} />
                  ))}
                </div>
              ) : (
                <div className="empty">
                  <div className="empty-icon">{Icons.bell}</div>
                  <h3>Hammasi bajarildi!</h3>
                  <p>{t.empty}</p>
                  <button className="empty-link" onClick={() => openModal('add')}>{Icons.plus} {t.emptyAdd}</button>
                </div>
              )}
            </div>
          )}

          {page === 'notes' && (
            <div className="page-content">
              <div className="search-wrap">
                {Icons.search}
                <input className="search-inp" type="text" placeholder={t.searchPh} value={search} onChange={e => setSearch(e.target.value)} />
              </div>
              <div className="filter-row">
                {t.filters.map((f, i) => (
                  <button key={FID[i]} className={`flt ${filter === FID[i] ? 'active' : ''}`} onClick={() => setFilter(FID[i])}>{f}</button>
                ))}
              </div>
              {filteredNotes.length === 0 ? (
                <div className="empty">
                  <div className="empty-icon">{Icons.search}</div>
                  <h3>{search ? t.emptyS : t.empty}</h3>
                  {!search && <button className="empty-link" onClick={() => openModal('add')}>{Icons.plus} {t.emptyAdd}</button>}
                </div>
              ) : (
                <div className="notes-grid">
                  {filteredNotes.map((n, i) => (
                    <NoteCard key={n.id} note={n} t={t} index={i}
                      onToggleDone={toggleDone} onTogglePin={togglePin}
                      onDelete={confirmDel} onEdit={openModal}
                      onSpeak={n => doSpeak(`${n.title}. ${n.body || ''}`)} />
                  ))}
                </div>
              )}
            </div>
          )}

          {page === 'calendar' && <CalendarPage notes={notes} onAddNote={openModal} t={t} />}
          {page === 'dashboard' && <DashboardPage notes={notes} t={t} />}
          {page === 'focus' && <FocusPage t={t} />}
        </div>
      </div>

      {/* OVERLAYS */}
      {modal !== null && (
        <NoteModal
          note={modalNote}
          onSave={handleSave}
          onCancel={() => setModal(null)}
          t={t}
        />
      )}
      {delId !== null && (
        <ConfirmModal onConfirm={doDel} onCancel={() => setDelId(null)} t={t} />
      )}
      {sett && (
        <SettingsPanel
          cfg={cfg}
          setCfg={v => { setCfg(v); ssj('alisa_cfg2', v) }}
          voices={voices}
          onClose={() => setSett(false)}
          onSpeak={doSpeak}
          t={t}
        />
      )}
      <Toast msg={toast} onClose={() => setToast(null)} />
      <BottomNav page={page} setPage={setPage} overdue={overdue} onAdd={() => openModal('add')} />
    </>
  )
}
