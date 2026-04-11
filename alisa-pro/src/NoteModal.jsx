import React, { useState } from 'react'
import { Icons } from './Icons'
import { CATS, REPEAT_IDS, PRIORITIES } from './constants'

export default function NoteModal({ note, onSave, onCancel, t }) {
  const [title, setTitle] = useState(note ? note.title : '')
  const [body, setBody] = useState(note ? (note.body || '') : '')
  const [cat, setCat] = useState(note ? note.category : 'umumiy')
  const [reminder, setReminder] = useState(note ? (note.reminder || '') : '')
  const [repeat, setRepeat] = useState(note ? (note.repeat || 'none') : 'none')
  const [tags, setTags] = useState(note ? (note.tags || []) : [])
  const [tagInput, setTagInput] = useState('')
  const [priority, setPriority] = useState(note ? (note.priority || 'med') : 'med')
  const [err, setErr] = useState('')

  const handleTagKey = e => {
    if ((e.key === 'Enter' || e.key === ',') && tagInput.trim()) {
      e.preventDefault()
      const v = tagInput.trim().replace(/^#/, '')
      if (v && !tags.includes(v)) setTags([...tags, v])
      setTagInput('')
    }
  }
  const removeTag = tag => setTags(tags.filter(t => t !== tag))

  const handleSave = () => {
    if (!title.trim()) { setErr(t.errT); return }
    onSave({ title: title.trim(), body: body.trim(), category: cat, reminder, repeat, tags, priority })
  }

  return (
    <div className="overlay" onClick={e => e.target === e.currentTarget && onCancel()}>
      <div className="modal">
        <div className="modal-head">
          <h2>{note ? t.mEdit : t.mAdd}</h2>
          <button className="cls-btn" onClick={onCancel}>{Icons.x}</button>
        </div>
        <div className="modal-body">
          <div className="field">
            <label>{Icons.bell} {t.lTitle}</label>
            <input className="finp" value={title} onChange={e => { setTitle(e.target.value); setErr('') }}
              placeholder={t.phTitle} autoFocus />
            {err && <div className="ferr">{err}</div>}
          </div>
          <div className="field">
            <label>{Icons.pencil} {t.lBody}</label>
            <textarea className="finp" value={body} onChange={e => setBody(e.target.value)} placeholder={t.phBody} />
          </div>
          <div className="field">
            <label>{t.lPriority}</label>
            <div className="priority-row">
              {PRIORITIES.map((p, i) => (
                <button key={p} className={`pri-btn ${p} ${priority === p ? 'active' : ''}`} onClick={() => setPriority(p)}>
                  {p === 'high' ? '🔴' : p === 'med' ? '🟡' : '🟢'} {t.priority[i]}
                </button>
              ))}
            </div>
          </div>
          <div className="field">
            <label>{t.lCat}</label>
            <div className="cat-row">
              {CATS.map((c, i) => (
                <button key={c.id} className={`cat-btn ${cat === c.id ? 'active' : ''}`} onClick={() => setCat(c.id)}>
                  <span className="cdot" style={{ background: c.dot }} /> {t.cats[i]}
                </button>
              ))}
            </div>
          </div>
          <div className="field">
            <label>{Icons.clock} {t.lRem}</label>
            <input className="finp" type="datetime-local" value={reminder} onChange={e => setReminder(e.target.value)} />
          </div>
          <div className="field">
            <label>{Icons.repeat} {t.lRepeat}</label>
            <div className="repeat-row">
              {REPEAT_IDS.map((r, i) => (
                <button key={r} className={`rep-btn ${repeat === r ? 'active' : ''}`} onClick={() => setRepeat(r)}>
                  {t.repeat[i]}
                </button>
              ))}
            </div>
          </div>
          <div className="field">
            <label>{Icons.tag} {t.lTags}</label>
            <div className="tags-input-wrap" onClick={e => e.currentTarget.querySelector('input').focus()}>
              {tags.map(tag => (
                <span key={tag} className="tag-chip">
                  #{tag}
                  <button onClick={() => removeTag(tag)}>{Icons.x}</button>
                </span>
              ))}
              <input className="tags-real-input" value={tagInput} onChange={e => setTagInput(e.target.value)}
                onKeyDown={handleTagKey} placeholder={tags.length ? '' : t.phTags} />
            </div>
          </div>
        </div>
        <div className="modal-foot">
          <button className="btn-cancel" onClick={onCancel}>{t.cancel}</button>
          <button className="btn-save" onClick={handleSave}>{t.save}</button>
        </div>
      </div>
    </div>
  )
}
