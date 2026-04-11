import React from 'react'
import { Icons } from './Icons'
import { CATS, PRIORITIES, isOv, fmtD, fmtDT } from './constants'

export default function NoteCard({ note, t, onToggleDone, onTogglePin, onDelete, onEdit, onSpeak, index }) {
  const odd = isOv(note.reminder)
  const tags = (note.tags || []).slice(0, 3)
  const catObj = CATS.find(c => c.id === note.category) || CATS[0]
  const catLabel = t.cats[CATS.findIndex(c => c.id === note.category)] || t.cats[0]
  const doneCount = note.subtasks ? note.subtasks.filter(s => s.done).length : 0
  const totalSub = note.subtasks ? note.subtasks.length : 0
  const progress = totalSub > 0 ? (doneCount / totalSub) * 100 : 0

  return (
    <div
      className={`note-card ${note.done ? 'done' : ''} ${note.pinned ? 'pinned' : ''}`}
      style={{ animationDelay: `${index * 30}ms` }}
    >
      <div className="note-top">
        <div className="note-badges">
          <span className="bdg bdg-cat">
            <span className="cdot" style={{ background: catObj.dot }} />
            {catLabel}
          </span>
          {note.priority && note.priority !== 'low' && (
            <span className={`bdg bdg-priority priority-${note.priority}`}>
              {note.priority === 'high' ? '🔴' : '🟡'} {t.priority[PRIORITIES.indexOf(note.priority)]}
            </span>
          )}
          {note.pinned && <span className="bdg bdg-pin">{Icons.pin} Pin</span>}
          {note.done && <span className="bdg bdg-done">{Icons.check} Done</span>}
          {note.reminder && !note.done && (
            <span className={`bdg ${odd ? 'bdg-ov' : 'bdg-rem'}`}>{Icons.bell} {fmtDT(note.reminder)}</span>
          )}
          {note.repeat && note.repeat !== 'none' && <span className="bdg bdg-rep">{Icons.repeat}</span>}
        </div>
        <div className="note-actions">
          <button className={`na-btn ${note.done ? 'done-active' : ''}`} onClick={() => onToggleDone(note.id)}>{Icons.done}</button>
          <button className={`na-btn ${note.pinned ? 'pin-active' : ''}`} onClick={() => onTogglePin(note.id)}>{Icons.pin}</button>
          <button className="na-btn" onClick={() => onSpeak(note)}>{Icons.vol}</button>
          <button className="na-btn" onClick={() => onEdit(note)}>{Icons.pencil}</button>
          <button className="na-btn del" onClick={() => onDelete(note.id)}>{Icons.trash}</button>
        </div>
      </div>
      <div className="note-title">{note.title}</div>
      {note.body && <div className="note-body">{note.body}</div>}
      {tags.length > 0 && (
        <div className="note-tags">
          {tags.map(g => <span key={g} className="tag-pill">#{g}</span>)}
        </div>
      )}
      {totalSub > 0 && (
        <div>
          <div className="progress-bar"><div className="progress-fill" style={{ width: `${progress}%` }} /></div>
          <div style={{ fontSize: '10px', color: 'var(--text3)', marginTop: '4px' }}>{doneCount}/{totalSub} subtask</div>
        </div>
      )}
      <div className="note-foot">{Icons.clock} {fmtD(note.createdAt)}</div>
    </div>
  )
}
